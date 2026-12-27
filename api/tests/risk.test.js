const { randomUUID } = require('node:crypto');
const request = require('supertest');
const { createApp } = require('../src/app');
const cases = require('../../clinical-rules/test-cases.json');
const { version: rulesVersion } = require('../../clinical-rules/clinical-rules.json');
const { describeDb, resetDatabase, createFixtures, tokenFor, closePool, query } = require('./db');

const app = createApp();
const AT = '2026-12-20T05:00:00.000Z';
const record = (table, data) => ({ table, id: randomUUID(), createdOnDevice: AT, data });

// A registered woman with one visit, as the app pushes them.
function patient(code, name = 'Synthetic Woman', householdId = null) {
  const household = record('households', { village: 'Dhok Syedan' });
  const woman = record('women', { householdId: householdId ?? household.id, patientCode: code, name, husbandName: 'Synthetic Husband', age: 26 });
  const pregnancy = record('pregnancies', { womanId: woman.id, registeredOn: '2026-12-01', pregnancyMonthAtRegistration: 6 });
  const visit = record('visits', { pregnancyId: pregnancy.id, visitedAt: AT, systolicBpMmhg: 118, diastolicBpMmhg: 76, temperatureC: 37, pulseBpm: 84 });
  return { household, woman, pregnancy, visit, all: [...(householdId ? [] : [household]), woman, pregnancy, visit] };
}

function assessment({ visit, pregnancy }, data = {}) {
  return record('risk_assessments', {
    visitId: visit.id, pregnancyId: pregnancy.id, modelLevel: 'high',
    modelProbabilities: { low: 0.125, mid: 0.25, high: 0.625 }, modelVersion: 'test-1', inputSet: 'five_feature',
    ruleResult: 'none', triggeredRules: [], rulesVersion, finalLevel: 'red', isEmergency: false,
    explanationKey: 'high.systolic_bp_high', ...data,
  });
}

// What the phone sends when the model could not run.
const RULES_ONLY = { modelLevel: null, modelProbabilities: null, modelVersion: null, inputSet: null, explanationKey: null };

function flag(risk, data = {}) {
  return record('risk_flags', {
    riskAssessmentId: risk.id, visitId: risk.data.visitId, pregnancyId: risk.data.pregnancyId,
    flagType: 'obstetric', flagKey: 'previous_c_section', rulesVersion, ...data,
  });
}

describeDb('Module 4: risk results through sync', () => {
  let ids;
  let lhwA;
  let her;

  const push = (records, token = lhwA, deviceId = ids.deviceA) =>
    request(app).post('/api/v1/sync/push').set('Authorization', `Bearer ${token}`).send({ deviceId, records });
  const outcomes = (res) => res.body.results.map((r) => r.reason || r.status);
  const get = (token, path) => request(app).get(`/api/v1${path}`).set('Authorization', `Bearer ${token}`);

  beforeEach(async () => {
    await resetDatabase();
    ids = await createFixtures();
    lhwA = tokenFor(ids.lhwA, 'lhw', ids.deviceA);
    her = patient('LHW-A-0001');
    await push(her.all);
  });

  afterAll(closePool);

  it('stores a result with its input set, model version and rules version, audits it and pulls it back unchanged', async () => {
    const risk = assessment(her, { ruleResult: 'yellow', triggeredRules: ['raised_bp'] });
    const swelling = flag(risk, { flagType: 'swelling', flagKey: 'swelling' });

    expect(outcomes(await push([risk, swelling]))).toEqual(['created', 'created']);

    const { rows: [row] } = await query('SELECT * FROM risk_assessments WHERE id = $1', [risk.id]);
    expect(row).toMatchObject({
      area_id: ids.areaA, created_by: ids.lhwA, model_version: 'test-1', input_set: 'five_feature', rules_version: rulesVersion,
      triggered_rules: ['raised_bp'], final_level: 'red', is_emergency: false,
    });
    const { body } = await get(lhwA, '/sync/pull');
    expect(body.records.find((r) => r.id === risk.id).data).toEqual(risk.data);
    expect(body.records.find((r) => r.id === swelling.id).data).toEqual({ ...swelling.data, healthDocumentId: null });
    const { rows: audit } = await query("SELECT entity_type FROM audit_log WHERE action = 'create' AND entity_id = ANY($1)", [[risk.id, swelling.id]]);
    expect(audit.map((r) => r.entity_type).sort()).toEqual(['risk_assessments', 'risk_flags']);
  });

  it('accepts a resend of the same result without a new row or a conflict', async () => {
    const risk = assessment(her);
    await push([risk]);

    expect(outcomes(await push([risk]))).toEqual(['unchanged']);
    expect((await query('SELECT count(*)::int AS n FROM sync_conflicts')).rows[0].n).toBe(0);
  });

  it('stores a rules-only result when the model could not run', async () => {
    const risk = assessment(her, { ...RULES_ONLY, finalLevel: 'green' });

    expect(outcomes(await push([risk]))).toEqual(['created']);
    const { rows: [row] } = await query('SELECT model_level, model_version, input_set, model_probabilities FROM risk_assessments');
    expect(row).toEqual({ model_level: null, model_version: null, input_set: null, model_probabilities: null });
  });

  it.each(cases.final_levels)('takes the higher of model $model and rules $rule_result: $level', async (c) => {
    const data = {
      modelLevel: c.model, ruleResult: c.rule_result, finalLevel: c.level, isEmergency: c.rule_result === 'emergency',
      triggeredRules: c.rule_result === 'none' ? [] : [c.rule_result === 'emergency' ? 'vaginal_bleeding' : 'raised_bp'],
    };
    expect(outcomes(await push([assessment(her, data)]))).toEqual(['created']);
  });

  it.each([
    ['a final level below the rules', { modelLevel: 'low', ruleResult: 'emergency', triggeredRules: ['convulsions'], isEmergency: true, finalLevel: 'green' }],
    ['a final level below the model', { finalLevel: 'yellow' }],
    ['an Emergency from the model alone', { isEmergency: true }],
    ['a rule result without its rule', { ruleResult: 'yellow' }],
    ['a model result without its version', { modelVersion: null }],
    ['probabilities without a model result', { ...RULES_ONLY, modelProbabilities: { low: 1, mid: 0, high: 0 }, finalLevel: 'green' }],
    ['an unknown input set', { inputSet: 'seven_feature' }],
    ['a probability above 1', { modelProbabilities: { low: 0, mid: 0, high: 1.2 } }],
    ['a result without its rules version', { rulesVersion: null }],
  ])('rejects %s with 400', async (_, change) => {
    expect((await push([assessment(her, change)])).status).toBe(400);
  });

  it('refuses a result without its visit, in another area, or for another pregnancy', async () => {
    const other = patient('LHW-A-0002', 'Another Synthetic Woman');
    await push(other.all);
    const lhwB = tokenFor(ids.lhwB, 'lhw', ids.deviceB);

    expect(outcomes(await push([assessment(her, { visitId: randomUUID() })]))).toEqual(['MISSING_PARENT']);
    expect(outcomes(await push([assessment(her, { pregnancyId: other.pregnancy.id })]))).toEqual(['INVALID_VALUE']);
    expect(outcomes(await push([assessment(her)], lhwB, ids.deviceB))).toEqual(['OUT_OF_AREA']);
  });

  it('keeps one result per visit and one flag of each kind per result', async () => {
    const risk = assessment(her);
    expect(outcomes(await push([risk, assessment(her)]))).toEqual(['created', 'DUPLICATE_RECORD']);
    expect(outcomes(await push([flag(risk), flag(risk)]))).toEqual(['created', 'DUPLICATE_RECORD']);
  });

  it('shows a Red from the model alone to the supervisor after sync, without an emergency alert', async () => {
    const risk = assessment(her);
    await push([risk]);

    const { body } = await get(tokenFor(ids.supervisorA, 'supervisor'), '/alerts');

    expect(body.alerts).toEqual([expect.objectContaining({ id: risk.id, type: 'model_red' })]);
    expect((await query('SELECT count(*)::int AS n FROM emergency_alerts')).rows[0].n).toBe(0);
  });

  it('moves the results and flags with the visits when a supervisor merges a duplicate woman', async () => {
    const twin = patient('LHW-A-0002', 'Synthetic Woman', her.household.id);
    const risk = assessment(twin);
    const res = await push([...twin.all, risk, flag(risk)]);
    const conflictId = res.body.results.find((r) => r.possibleDuplicate).possibleDuplicate;

    const resolved = await request(app).post(`/api/v1/conflicts/${conflictId}/resolve`)
      .set('Authorization', `Bearer ${tokenFor(ids.supervisorA, 'supervisor')}`).send({ resolution: 'same_person' });

    expect(resolved.status).toBe(200);
    const { rows } = await query(
      'SELECT r.pregnancy_id AS risk, f.pregnancy_id AS flag, v.pregnancy_id AS visit FROM risk_assessments r JOIN risk_flags f ON f.risk_assessment_id = r.id JOIN visits v ON v.id = r.visit_id',
    );
    expect(rows).toEqual([{ risk: her.pregnancy.id, flag: her.pregnancy.id, visit: her.pregnancy.id }]);
  });
});

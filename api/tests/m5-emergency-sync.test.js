const { randomUUID } = require('node:crypto');
const request = require('supertest');
const { createApp } = require('../src/app');
const { processAlertPush } = require('../src/services/alerts-push.service');
const { version: rulesVersion } = require('../../clinical-rules/clinical-rules.json');
const { describeDb, resetDatabase, createFixtures, tokenFor, closePool, query } = require('./db');

const app = createApp();
const AT = '2026-12-20T05:00:00.000Z';
const later = (seconds) => new Date(Date.parse(AT) + seconds * 1000).toISOString();
const record = (table, data) => ({ table, id: randomUUID(), createdOnDevice: AT, data });

// An Emergency visit as the app pushes it, parents first.
function emergency(code) {
  const household = record('households', { village: 'Dhok Syedan' });
  const woman = record('women', { householdId: household.id, patientCode: code, name: 'Synthetic Woman', age: 26 });
  const pregnancy = record('pregnancies', { womanId: woman.id, registeredOn: '2026-12-01', pregnancyMonthAtRegistration: 6 });
  const visit = record('visits', { pregnancyId: pregnancy.id, visitedAt: AT, systolicBpMmhg: 170, diastolicBpMmhg: 112, temperatureC: 37, pulseBpm: 84 });
  const ids = { visitId: visit.id, pregnancyId: pregnancy.id };
  const risk = record('risk_assessments', {
    ...ids, modelLevel: null, modelProbabilities: null, modelVersion: null, inputSet: null, ruleResult: 'emergency',
    triggeredRules: ['severe_hypertension'], rulesVersion, finalLevel: 'red', isEmergency: true, explanationKey: null,
  });
  const alert = record('emergency_alerts', { ...ids, riskAssessmentId: risk.id, visitRecordedAt: AT, raisedAt: AT });
  return { pregnancy, visit, risk, alert, all: [household, woman, pregnancy, visit, risk, alert] };
}

describeDb('Module 5: referrals and emergency alerts from the phone', () => {
  let ids;
  let lhw;
  let supervisor;
  let her;

  const push = (records, token = lhw, deviceId = ids.deviceA) =>
    request(app).post('/api/v1/sync/push').set('Authorization', `Bearer ${token}`).send({ deviceId, records });
  const api = (method, path, token = lhw) => request(app)[method](`/api/v1${path}`).set('Authorization', `Bearer ${token}`);
  const outcomes = (res) => res.body.results.map((r) => r.reason || r.status);

  beforeEach(async () => {
    await resetDatabase();
    ids = await createFixtures();
    lhw = tokenFor(ids.lhwA, 'lhw', ids.deviceA);
    supervisor = tokenFor(ids.supervisorA, 'supervisor');
    her = emergency('LHW-A-0001');
    expect(outcomes(await push(her.all))).toEqual(Array(6).fill('created'));
  });

  afterAll(closePool);

  it('keeps a synced alert as history until the Internet option raises it, then pushes it to the supervisor once', async () => {
    await query('INSERT INTO alert_push_subscriptions (user_id, token) VALUES ($1, $2)', [ids.supervisorA, 'browser-a']);
    const sent = [];
    const send = async (token, payload) => { sent.push(payload.title); };
    await processAlertPush({ send });
    expect(sent).toEqual([]);
    expect((await api('get', `/alerts/${her.alert.id}/status`)).body).toEqual({
      alertId: her.alert.id, receivedAt: null, acknowledgement: null,
    });

    const [first, again] = [await api('post', `/alerts/${her.alert.id}/raise`), await api('post', `/alerts/${her.alert.id}/raise`)];
    expect(first.status).toBe(200);
    expect(first.body.receivedAt).toEqual(expect.any(String));
    expect(again.body).toEqual(first.body);
    await processAlertPush({ send });
    expect(sent).toContain('Emergency alert');
    const { rows } = await query(
      "SELECT details FROM audit_log WHERE entity_id = $1 AND action = 'alert' AND details->>'event' = 'received'", [her.alert.id],
    );
    expect(rows).toEqual([{ details: { event: 'received', channel: 'internet' } }]);
  });

  it('lets only the LHW of the area raise or check an alert, from her activated phone', async () => {
    const other = tokenFor(ids.lhwB, 'lhw', ids.deviceB);
    const path = `/alerts/${her.alert.id}`;
    for (const call of [['post', `${path}/raise`], ['get', `${path}/status`]]) {
      expect((await api(...call, other)).status).toBe(404);
      expect((await api(...call, supervisor)).status).toBe(403);
      expect((await api(...call, tokenFor(ids.lhwA, 'lhw', ids.deviceB))).status).toBe(403);
      expect((await api(call[0], call[1].replace(her.alert.id, 'not-an-id'))).status).toBe(400);
    }
    expect((await api('post', `/alerts/${randomUUID()}/raise`)).body.error.code).toBe('NOT_FOUND');
  });

  it('gives the phone the supervisor\'s acknowledgement by status check and by pull', async () => {
    await api('post', `/alerts/${her.alert.id}/raise`);
    expect((await api('post', `/alerts/${her.alert.id}/acknowledge`, supervisor)).status).toBe(200);
    const { body } = await api('get', `/alerts/${her.alert.id}/status`);
    expect(body.acknowledgement).toMatchObject({ method: 'dashboard', acknowledgedAt: expect.any(String) });
    const pulled = (await api('get', '/sync/pull?since=0&limit=100')).body.records
      .find((r) => r.table === 'alert_acknowledgements');
    expect(pulled).toMatchObject({
      id: body.acknowledgement.id, data: { alertId: her.alert.id, method: 'dashboard', acknowledgedAt: body.acknowledgement.acknowledgedAt },
    });
  });

  it('stores the full history: attempts, supervisor reached and the close reason, even after the server changed the alert', async () => {
    await api('post', `/alerts/${her.alert.id}/raise`); // version 2 on the server
    await api('post', `/alerts/${her.alert.id}/acknowledge`, supervisor); // version 3
    const attempt = (data) => record('alert_attempts', {
      alertId: her.alert.id, channel: 'sms', recipient: 'supervisor', status: 'sent', confirmation: 'automatic', attemptedAt: later(20), ...data,
    });
    const sms = attempt();
    const call = attempt({ channel: 'call', recipient: 'secondary', confirmation: null, attemptedAt: later(960) });
    const reached = record('alert_acknowledgements', { alertId: her.alert.id, method: 'supervisor_reached', acknowledgedAt: later(1000) });
    // The phone still works on version 1, and the pregnancy it knows cannot replace the server's.
    const closed = {
      ...her.alert, baseVersion: 1,
      data: { ...her.alert.data, escalationSeconds: 20, escalationPromptedAt: later(900), closedAt: later(1100), closeReason: 'referral_done' },
    };
    const res = await push([closed, sms, call, reached]);
    expect(outcomes(res)).toEqual(['updated', 'created', 'created', 'created']);
    const { rows: [row] } = await query('SELECT * FROM emergency_alerts WHERE id = $1', [her.alert.id]);
    expect(row).toMatchObject({ owner: 'server', status: 'acknowledged', close_reason: 'referral_done', escalation_seconds: 20 });

    const delivered = { ...sms, baseVersion: 1, data: { ...sms.data, status: 'delivered' } };
    expect(outcomes(await push([delivered]))).toEqual(['updated']);

    const { body } = await api('get', '/alerts', supervisor);
    expect(body.alerts.find(({ id }) => id === her.alert.id)).toMatchObject({
      closeReason: 'referral_done', closedAt: later(1100), escalationSeconds: 20, escalatedAt: later(900),
      triggeringSigns: ['severe_hypertension'],
      attempts: [
        { channel: 'sms', recipient: 'supervisor', status: 'delivered', confirmation: 'automatic' },
        { channel: 'call', recipient: 'secondary', status: 'sent', confirmation: null },
      ],
    });
    const { rows: audits } = await query(
      "SELECT details FROM audit_log WHERE entity_id = $1 AND action = 'alert' ORDER BY id", [sms.id],
    );
    expect(audits.map(({ details }) => [details.channel, details.status])).toEqual([['sms', 'sent'], ['sms', 'delivered']]);
  });

  it('refuses records that do not hold together', async () => {
    const alertId = her.alert.id;
    const attempt = { alertId, channel: 'sms', recipient: 'supervisor', status: 'failed', attemptedAt: AT };
    for (const bad of [
      record('emergency_alerts', { ...her.alert.data, closedAt: AT }),
      record('alert_attempts', { ...attempt, confirmation: 'manual' }),
      record('alert_attempts', { ...attempt, channel: 'internet', recipient: 'secondary' }),
      record('alert_acknowledgements', { alertId, method: 'dashboard', acknowledgedAt: AT }),
      record('referrals', { ...her.alert.data, riskFactors: [], referredAt: AT, attended: true, outcome: 'admitted' }),
    ]) {
      expect((await push([bad])).status).toBe(400);
    }
    expect(outcomes(await push([record('alert_attempts', { ...attempt, alertId: randomUUID() })]))).toEqual(['MISSING_PARENT']);
    const elsewhere = tokenFor(ids.lhwB, 'lhw', ids.deviceB);
    expect(outcomes(await push([record('alert_attempts', attempt)], elsewhere, ids.deviceB))).toEqual(['OUT_OF_AREA']);
  });

  it('records a referral, then its outcome, and shows both on the dashboard', async () => {
    const { rows: [hospital] } = await query(
      `INSERT INTO hospitals (district_id, created_by, name, facility_type)
       SELECT t.district_id, $2, 'Synthetic DHQ', 'DHQ' FROM areas a
       JOIN union_councils u ON u.id = a.union_council_id JOIN tehsils t ON t.id = u.tehsil_id WHERE a.id = $1 RETURNING id`,
      [ids.areaA, ids.admin],
    );
    const { visitId, pregnancyId, riskAssessmentId } = her.alert.data;
    const referral = record('referrals', {
      visitId, pregnancyId, riskAssessmentId, hospitalId: hospital.id, riskFactors: ['severe_hypertension'], referredAt: AT,
    });
    expect(outcomes(await push([referral]))).toEqual(['created']);
    const dashboard = async () => (await api('get', '/dashboard/maternal', supervisor)).body;
    expect((await dashboard()).recentReferrals).toEqual([expect.objectContaining({
      patientCode: 'LHW-A-0001', facility: 'Synthetic DHQ', attended: null, outcome: null,
    })]);

    const outcome = {
      ...referral, baseVersion: 1,
      data: { ...referral.data, attended: true, outcome: 'admitted', outcomeNote: 'Synthetic note', outcomeRecordedAt: later(86400) },
    };
    expect(outcomes(await push([outcome]))).toEqual(['updated']);
    const after = await dashboard();
    expect(after.referrals).toMatchObject({ total: 1, completed: 1 });
    expect(after.recentReferrals[0]).toMatchObject({ attended: true, outcome: 'admitted', outcomeNote: 'Synthetic note' });
    const { rows } = await query("SELECT count(*)::int AS n FROM audit_log WHERE entity_id = $1 AND action = 'referral'", [referral.id]);
    expect(rows[0].n).toBe(2);
    expect((await push([{ ...outcome, baseVersion: 2, data: { ...outcome.data, attended: false } }])).status).toBe(400);
  });
});

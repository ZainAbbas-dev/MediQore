const { execFile } = require('node:child_process');
const { randomUUID } = require('node:crypto');
const fs = require('node:fs/promises');
const os = require('node:os');
const path = require('node:path');
const { promisify } = require('node:util');
const request = require('supertest');
const config = require('../src/config');
const { createApp } = require('../src/app');
const { progressReportHtml } = require('../src/services/progress-report.html');
const rules = require('../../clinical-rules/clinical-rules.json');
const { describeDb, resetDatabase, createFixtures, tokenFor, closePool, query } = require('./db');

// Jest cannot load the browser library, so the page itself is returned here; the
// PDF of the same page is printed in a separate process below.
jest.mock('../src/services/reports-render.service', () => ({
  ...jest.requireActual('../src/services/reports-render.service'),
  renderPdf: async (html) => Buffer.from(html('http://127.0.0.1/report.ttf')),
}));

const app = createApp();
const AT = '2026-12-20T05:00:00.000Z';
const STILLBIRTH_FROM = rules.pregnancy_outcomes.stillbirth_min_gestational_weeks;
const JPEG = Buffer.concat([Buffer.from([0xff, 0xd8, 0xff, 0xe0]), Buffer.alloc(200, 1)]);
const record = (table, data) => ({ table, id: randomUUID(), createdOnDevice: AT, data });

function patient(code) {
  const household = record('households', { village: 'Dhok Syedan' });
  const woman = record('women', { householdId: household.id, patientCode: code, name: `Woman ${code}`, husbandName: `Husband ${code}`, age: 26 });
  const pregnancy = record('pregnancies', { womanId: woman.id, registeredOn: '2026-12-01', pregnancyMonthAtRegistration: 6 });
  const visit = record('visits', { pregnancyId: pregnancy.id, visitedAt: AT, systolicBpMmhg: 118, diastolicBpMmhg: 76, temperatureC: 37, pulseBpm: 84 });
  return { household, woman, pregnancy, visit, all: [household, woman, pregnancy, visit] };
}

const report = ({ woman, pregnancy }, values = {}, data = {}) => {
  const extracted = { measuredOn: '2026-12-18', haemoglobinGDl: 9.2, ...values };
  return record('health_documents', {
    womanId: woman.id, pregnancyId: pregnancy.id, capturedAt: AT, verifiedAt: AT, extractedValues: extracted,
    confidence: { haemoglobinGDl: 'high' }, verifiedHbGDl: extracted.haemoglobinGDl, hbMeasuredOn: '2026-12-18', ...data,
  });
};
const outcome = ({ pregnancy }, data = {}) => record('pregnancy_outcomes', {
  pregnancyId: pregnancy.id, outcomeType: 'live_birth', outcomeOn: '2026-12-19', place: 'health_facility',
  gestationalAgeWeeks: 39, needsReview: false, rulesVersion: rules.version, ...data,
});

describeDb('Module 6: pregnancy journey through sync', () => {
  let ids;
  let lhwA;
  let her;
  let folder;

  const push = (records, token = lhwA, deviceId = ids.deviceA) =>
    request(app).post('/api/v1/sync/push').set('Authorization', `Bearer ${token}`).send({ deviceId, records });
  const outcomes = (res) => res.body.results.map((r) => r.reason || r.status);
  const get = (token, url) => request(app).get(`/api/v1${url}`).set('Authorization', `Bearer ${token}`);
  const upload = (id, { token = lhwA, bytes = JPEG, type = 'image/jpeg' } = {}) =>
    request(app).put(`/api/v1/sync/documents/${id}/image`).set('Authorization', `Bearer ${token}`).set('Content-Type', type).send(bytes);

  beforeEach(async () => {
    folder = await fs.mkdtemp(path.join(os.tmpdir(), 'mediqore-documents-'));
    config.documentsDir = path.join(folder, 'images');
    await resetDatabase();
    ids = await createFixtures();
    lhwA = tokenFor(ids.lhwA, 'lhw', ids.deviceA);
    her = patient('LHW-A-0001');
    await push(her.all);
  });

  afterEach(() => fs.rm(folder, { recursive: true, force: true }));
  afterAll(closePool);

  it('stores the ANC contacts, TT doses and supplement checks, audits them and pulls them back unchanged (FE-1)', async () => {
    const pregnancyId = her.pregnancy.id;
    const records = [
      record('anc_schedule', { pregnancyId, visitNumber: 4, dueOn: '2026-12-20', completedVisitId: her.visit.id }),
      record('anc_schedule', { pregnancyId, visitNumber: 5, dueOn: '2027-01-17', completedVisitId: null }),
      record('tt_doses', { pregnancyId, doseNumber: 1, dueOn: '2026-12-01', givenOn: '2026-12-01' }),
      record('supplement_logs', { pregnancyId, supplement: 'iron', logDate: '2026-12-20', taken: false }),
    ];
    expect(outcomes(await push(records))).toEqual(['created', 'created', 'created', 'created']);

    const { body } = await get(lhwA, '/sync/pull?since=0');
    for (const sent of records) expect(body.records.find(({ id }) => id === sent.id).data).toEqual(sent.data);
    const { rows: [{ count }] } = await query(
      `SELECT count(*)::int FROM audit_log WHERE action = 'create' AND entity_id = ANY($1)`, [records.map(({ id }) => id)],
    );
    expect(count).toBe(4);
  });

  it("refuses a contact completed by another woman's visit, and an empty dose", async () => {
    const other = patient('LHW-A-0002');
    await push(other.all);
    expect(outcomes(await push([
      record('anc_schedule', { pregnancyId: her.pregnancy.id, visitNumber: 4, dueOn: '2026-12-20', completedVisitId: other.visit.id }),
    ]))).toEqual(['INVALID_VALUE']);
    expect(outcomes(await push([
      record('anc_schedule', { pregnancyId: her.pregnancy.id, visitNumber: 4, dueOn: '2026-12-20', completedVisitId: randomUUID() }),
    ]))).toEqual(['MISSING_PARENT']);
    expect((await push([record('tt_doses', { pregnancyId: her.pregnancy.id, doseNumber: 1 })])).status).toBe(400);
  });

  it('stores the verified report values with the anaemia flag they gave, without a risk result (FE-2)', async () => {
    const document = report(her);
    const flag = record('risk_flags', {
      healthDocumentId: document.id, pregnancyId: her.pregnancy.id, flagType: 'anaemia', flagKey: 'anaemia_hb_moderate', rulesVersion: rules.version,
    });
    expect(outcomes(await push([document, flag]))).toEqual(['created', 'created']);
    const { rows: [row] } = await query('SELECT * FROM health_documents WHERE id = $1', [document.id]);
    expect(row).toMatchObject({ verified_hb_g_dl: '9.2', hb_measured_on: '2026-12-18', confidence: { haemoglobinGDl: 'high' }, image_path: null });
    expect(row.verified_at).not.toBeNull();
  });

  it.each([
    ['no value at all', { haemoglobinGDl: null }, { confidence: {}, verifiedHbGDl: null, hbMeasuredOn: null }],
    ['an unverified report', {}, { verifiedAt: null }],
    ['a value without how it was entered', {}, { confidence: {} }],
    ['an impossible haemoglobin', { haemoglobinGDl: 92 }, {}],
    ['half a blood pressure', { systolicBpMmhg: 120 }, { confidence: { haemoglobinGDl: 'high', systolicBpMmhg: 'typed' } }],
    ['a different verified haemoglobin', {}, { verifiedHbGDl: 11 }],
  ])('refuses a report with %s', async (_, values, data) => {
    expect((await push([report(her, values, data)])).status).toBe(400);
  });

  it('a flag belongs to a risk result or to a report, never to both or neither', async () => {
    const flag = (data) => record('risk_flags', {
      pregnancyId: her.pregnancy.id, flagType: 'anaemia', flagKey: 'anaemia_hb_mild', rulesVersion: rules.version, ...data,
    });
    expect((await push([flag({})])).status).toBe(400);
    expect((await push([flag({ healthDocumentId: randomUUID(), riskAssessmentId: randomUUID(), visitId: her.visit.id })])).status).toBe(400);
    expect((await push([flag({ healthDocumentId: randomUUID(), flagType: 'swelling' })])).status).toBe(400);
  });

  it('stores the report image once, outside the database, and audits it (FE-2)', async () => {
    const document = report(her);
    expect((await upload(document.id)).status).toBe(404); // the data row goes first
    await push([document]);

    expect((await upload(document.id)).status).toBe(204);
    expect((await upload(document.id, { bytes: Buffer.concat([JPEG, JPEG]) })).status).toBe(204); // a repeat changes nothing
    expect(await fs.readdir(config.documentsDir)).toEqual([`${document.id}.jpg`]);
    expect(await fs.readFile(path.join(config.documentsDir, `${document.id}.jpg`))).toEqual(JPEG);
    const { rows: [row] } = await query('SELECT image_path FROM health_documents WHERE id = $1', [document.id]);
    expect(row.image_path).toBe(`${document.id}.jpg`);
    const { rows } = await query(`SELECT details FROM audit_log WHERE action = 'edit' AND entity_id = $1`, [document.id]);
    expect(rows).toEqual([{ details: { imageBytes: JPEG.length } }]);
  });

  it('never stores a report value it does not know, such as a name read by OCR', async () => {
    const document = report(her, { patientName: 'x' });
    await push([document]);
    const { rows: [row] } = await query('SELECT extracted_values FROM health_documents WHERE id = $1', [document.id]);
    expect(row.extracted_values).not.toHaveProperty('patientName');
  });

  it('refuses an image that is not a JPEG, is too large, or belongs to another area', async () => {
    const document = report(her);
    await push([document]);
    expect((await upload(document.id, { bytes: Buffer.from('<html></html>') })).status).toBe(415);
    expect((await upload(document.id, { type: 'image/png' })).status).toBe(415);
    expect((await upload(document.id, { bytes: Buffer.concat([JPEG, Buffer.alloc(3 * 1024 * 1024)]) })).status).toBe(413);
    expect((await upload(document.id, { token: tokenFor(ids.lhwB, 'lhw', ids.deviceB) })).status).toBe(404);
    expect((await upload(document.id, { token: tokenFor(ids.supervisorA, 'supervisor') })).status).toBe(403);
    expect((await upload('not-a-uuid')).status).toBe(400);
  });

  it('closes the pregnancy with its outcome and links the baby (FE-4)', async () => {
    const birth = outcome(her);
    const closed = { ...her.pregnancy, operationId: randomUUID(), baseVersion: 1, data: { ...her.pregnancy.data, status: 'closed', closedOn: '2026-12-19' } };
    const baby = record('children', {
      householdId: her.household.id, name: 'Baby of Woman', dateOfBirth: '2026-12-19', caregiverName: 'Woman',
      sex: 'female', source: 'outcome', pregnancyOutcomeId: birth.id, birthWeightKg: 3.1,
    });
    expect(outcomes(await push([closed, birth, baby]))).toEqual(['updated', 'created', 'created']);
    expect(outcomes(await push([outcome(her)]))).toEqual(['DUPLICATE_RECORD']);
  });

  it('checks the outcome against the Clinical Rules Table', async () => {
    const status = async (data) => (await push([outcome(her, data)])).status;
    expect(await status({ outcomeType: 'stillbirth', gestationalAgeWeeks: STILLBIRTH_FROM - 1 })).toBe(400);
    expect(await status({ outcomeType: 'miscarriage', gestationalAgeWeeks: STILLBIRTH_FROM })).toBe(400);
    expect(await status({ outcomeType: 'stillbirth', gestationalAgeWeeks: null })).toBe(400);
    expect(await status({ outcomeType: 'maternal_death', needsReview: false })).toBe(400);
    expect(await status({ needsReview: true })).toBe(400);
    expect(await status({ outcomeType: 'moved_out' })).toBe(400);
    expect(await status({ place: null })).toBe(400);
    expect(await status({ outcomeType: 'stillbirth', gestationalAgeWeeks: STILLBIRTH_FROM })).toBe(200);
  });

  it('shows the supervisor the ANC state, haemoglobin and a maternal death that needs review', async () => {
    const pregnancyId = her.pregnancy.id;
    await push([
      record('anc_schedule', { pregnancyId, visitNumber: 1, dueOn: '2026-01-01', completedVisitId: null }),
      record('anc_schedule', { pregnancyId, visitNumber: 2, dueOn: '2026-12-20', completedVisitId: her.visit.id }),
      report(her),
      outcome(her, { outcomeType: 'maternal_death', needsReview: true }),
    ]);
    const { body } = await get(tokenFor(ids.supervisorA, 'supervisor'), '/women');
    expect(body.women[0].pregnancy).toMatchObject({
      anc: { completed: 1, missed: 1 },
      haemoglobin: { valueGDl: 9.2, measuredOn: '2026-12-18', anaemia: 'moderate' },
      outcome: { type: 'maternal_death', on: '2026-12-19', place: 'health_facility', needsReview: true },
    });
    // The dashboard counts her, and the list can show only the deaths to review.
    const read = async (path) => (await request(app).get(`/api/v1${path}`)
      .set('Authorization', `Bearer ${tokenFor(ids.supervisorA, 'supervisor')}`).expect(200)).body;
    expect((await read('/dashboard/summary')).maternalDeathsToReview).toBe(1);
    const review = await read('/women?needsReview=true');
    expect(review.total).toBe(1);
    expect(review.women[0].pregnancy.outcome.type).toBe('maternal_death');
  });

  it('gives the progress report only to the LHW of the area (FE-3)', async () => {
    const url = `/sync/pregnancies/${her.pregnancy.id}/progress-report`;
    expect((await get(tokenFor(ids.lhwB, 'lhw', ids.deviceB), url)).status).toBe(404);
    expect((await get(tokenFor(ids.supervisorA, 'supervisor'), url)).status).toBe(403);
    expect((await request(app).get(`/api/v1${url}`)).status).toBe(401);
  });

  const readBody = (stream, done) => {
    const parts = [];
    stream.on('data', (part) => parts.push(part)).on('end', () => done(null, Buffer.concat(parts)));
  };

  it('builds the bilingual progress report from the synced records and audits it (FE-3)', async () => {
    const pregnancyId = her.pregnancy.id;
    // Entered later with an earlier phone clock: the server's order counts (LI-7).
    const later = record('visits', { ...her.visit.data, visitedAt: '2026-12-10T05:00:00.000Z', systolicBpMmhg: 131, diastolicBpMmhg: 84 });
    const last = record('visits', { ...her.visit.data, visitedAt: '2026-12-22T05:00:00.000Z', systolicBpMmhg: 144, diastolicBpMmhg: 91 });
    await push([
      later, last, report(her),
      record('anc_schedule', { pregnancyId, visitNumber: 3, dueOn: '2026-01-01', completedVisitId: null }),
      record('anc_schedule', { pregnancyId, visitNumber: 4, dueOn: '2026-12-20', completedVisitId: her.visit.id }),
      record('supplement_logs', { pregnancyId, supplement: 'iron', logDate: '2026-12-20', taken: true }),
    ]);
    const res = await get(lhwA, `/sync/pregnancies/${pregnancyId}/progress-report`).buffer().parse(readBody);
    expect(res.status).toBe(200);
    expect(res.headers['content-type']).toBe('application/pdf');
    expect(res.headers['content-disposition']).toContain('mediqore-progress-LHW-A-0001-');
    const page = res.body.toString();
    expect(page).toContain('Woman LHW-A-0001');
    expect(page).toContain('صحت کا خلاصہ');
    expect(page).toContain('Rising over the last three visits and at or near the threshold:</b> Blood pressure.');
    expect(page.indexOf('131/84')).toBeGreaterThan(page.indexOf('118/76'));
    expect(page).toContain('9.2 g/dL');
    expect(page).toMatch(/ANC visits .*?50%/);
    // Iron 100 and ANC 50, without the folic acid nobody has checked yet: (0.3 × 100 + 0.4 × 50) / 0.7.
    expect(page).toMatch(/Treatment compliance .*?71%/);

    const { rows } = await query(`SELECT entity_id, details FROM audit_log WHERE action = 'report_download'`);
    expect(rows).toEqual([{ entity_id: pregnancyId, details: { report: 'progress', rulesVersion: rules.version } }]);
  });

  (process.env.CHROME_PATH ? it : it.skip)('prints the progress report with the Urdu font (FE-3)', async () => {
    const data = {
      today: '2026-12-27', rulesVersion: rules.version, rulesPending: true,
      woman: { name: '<b>Synthetic</b>', patientCode: 'LHW-A-0001', age: 26, husbandName: null, village: null, areaName: 'Area A' },
      pregnancy: { estimatedDeliveryDate: '2027-02-28', status: 'active', weeks: 31, outcome: null },
      visits: [], trends: {}, anc: [], doses: [], documents: [], notes: [], haemoglobin: undefined,
      compliance: { iron: null, folic_acid: null, anc_attendance: null, treatment: null },
    };
    expect(progressReportHtml(data, 'x')).toContain('&lt;b&gt;Synthetic');
    const { stdout } = await promisify(execFile)(process.execPath, ['-e',
      `const { progressReportHtml } = require('./src/services/progress-report.html');
       require('./src/services/reports-render.service').renderPdf((font) => progressReportHtml(JSON.parse(process.argv[1]), font))
         .then((file) => process.stdout.write(file))`, JSON.stringify(data)], { encoding: 'buffer' });
    expect(stdout.subarray(0, 5).toString()).toBe('%PDF-');
    expect(stdout.toString('latin1')).toMatch(/Nastaleeq/i);
  }, 20000);
});

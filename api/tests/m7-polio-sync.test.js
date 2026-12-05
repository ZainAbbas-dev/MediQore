const { randomUUID } = require('node:crypto');
const request = require('supertest');
const { createApp } = require('../src/app');
const { describeDb, resetDatabase, createFixtures, tokenFor, closePool, query, insertActivatedDevice } = require('./db');

const API = '/api/v1';
const START = '2026-05-01';
const VISITED = '2026-05-02';
const REVISITED = '2026-05-03';
const END = '2026-05-05';
const app = createApp();

function record(table, data, options = {}) {
  return { table, data, id: randomUUID(), operationId: randomUUID(), createdOnDevice: `${VISITED}T12:00:00Z`, ...options };
}

describeDb('Module 7 polio campaign sync', () => {
  let f;
  let round;
  let lhw;
  let supervisor;

  const household = (village = 'Synthetic Village') => record('households', { householdNumber: 'H-2', village });
  const child = (householdId, name = 'Synthetic Child', options = {}) =>
    record('children', { householdId, name, dateOfBirth: '2024-01-03', sex: 'female', ...options });
  const visit = (householdId, outcomes, options = {}) =>
    record('campaign_household_status', { campaignId: round.id, householdId, visitedOn: VISITED, outcomes, ...options });

  async function campaign(area = f.areaA, startsOn = START, endsOn = END) {
    const { rows: [value] } = await query(
      `INSERT INTO campaigns (area_id, created_by, name, starts_on, ends_on)
       VALUES ($1, $2, 'Spring round', $3, $4) RETURNING id, round_id`, [area, f.admin, startsOn, endsOn],
    );
    return value;
  }

  const get = (path, auth = lhw, params = {}) => request(app).get(`${API}${path}`).set('Authorization', `Bearer ${auth}`).query(params);
  const push = (records, auth = lhw, device = f.deviceA) => request(app).post(`${API}/sync/push`)
    .set('Authorization', `Bearer ${auth}`).send({ deviceId: device, records });

  beforeEach(async () => {
    await resetDatabase();
    f = await createFixtures();
    lhw = tokenFor(f.lhwA, 'lhw', f.deviceA);
    supervisor = tokenFor(f.supervisorA, 'supervisor');
    round = await campaign();
  });
  afterAll(closePool);

  test('syncs a new household, children and mixed outcomes atomically; separates routine OPV and schedules child follow-up', async () => {
    const h = household();
    const dose = child(h.id, 'Vaccinated child');
    const refused = child(h.id, 'Refused child');
    const absent = child(h.id, 'Unavailable child');
    const entry = visit(h.id, [
      { childId: dose.id, status: 'vaccinated' },
      { childId: refused.id, status: 'refused', reason: 'misinformation' },
      { childId: absent.id, status: 'not_available' },
    ]);
    const created = await push([h, dose, refused, absent, entry]).expect(200);
    expect(created.body.results.map(({ status }) => status)).toEqual(Array(5).fill('created'));
    await query(
      `INSERT INTO immunisations (area_id, created_by, child_id, antigen, given_on, dose_number, schedule_version)
       VALUES ($1, $2, $3, 'OPV', '2024-01-05', 0, 'pk-epi-2022.1')`, [f.areaA, f.lhwA, refused.id],
    );
    const { body: pulled } = await get('/sync/pull').expect(200);
    expect(pulled.records).toContainEqual(expect.objectContaining({
      table: 'campaign_household_status', id: entry.id, version: 1,
      data: expect.objectContaining({
        status: 'partially_covered', childrenUnder5: 3, childrenVaccinated: 1, vaccineType: 'OPV',
        outcomes: expect.arrayContaining([expect.objectContaining({ childId: refused.id, reason: 'misinformation', revisitOn: REVISITED })]),
      }),
    }));
    expect(pulled.records).toContainEqual(expect.objectContaining({ table: 'children', id: absent.id }));
    expect(pulled.records).toContainEqual(expect.objectContaining({
      table: 'campaign_child_doses', data: expect.objectContaining({ childId: dose.id, givenOn: VISITED, vaccineType: 'OPV' }),
    }));
    expect(pulled.records).toContainEqual(expect.objectContaining({
      table: 'immunisations', data: expect.objectContaining({ childId: refused.id, antigen: 'OPV', doseNumber: 0 }),
    }));
    const { body: queue } = await get('/child-analytics/polio/follow-up', supervisor, { endDate: VISITED, roundId: round.round_id }).expect(200);
    expect(queue.total).toBe(2);
    expect(queue.children).toEqual(expect.arrayContaining([
      expect.objectContaining({ childId: refused.id, childName: 'Refused child', status: 'refused', reason: 'misinformation', revisitOn: REVISITED, noOpv: false }),
      expect.objectContaining({ childId: absent.id, childName: 'Unavailable child', status: 'not_available', reason: null, noOpv: true }),
    ]));
    const page = await get('/child-analytics/polio/follow-up', supervisor, { endDate: VISITED, limit: 1, page: 2 }).expect(200);
    expect(page.body).toMatchObject({ total: 2, page: 2, limit: 1 });
    expect(page.body.children).toHaveLength(1);
    const deniedArea = await get('/child-analytics/polio/follow-up', supervisor, { areaId: f.areaB, endDate: VISITED }).expect(200);
    expect(deniedArea.body.children).toEqual([]);
    await get('/child-analytics/polio/follow-up').expect(403);

    const { body: coverage } = await get('/child-analytics/coverage', supervisor, { endDate: VISITED }).expect(200);
    expect(coverage.noOpv).toBe(1);
  });

  test('rejects wrong area, wrong household, ineligible child and invalid date without recording a partial household', async () => {
    const h = household();
    const other = household('Second home');
    const c = child(h.id);
    const otherChild = child(other.id);
    const five = child(h.id, 'Fifth birthday', { dateOfBirth: '2021-05-02' });
    const deceased = child(h.id, 'Deceased child', { status: 'deceased', deceasedOn: VISITED });
    await push([h, other, c, otherChild, five, deceased]).expect(200);
    const foreignRound = await campaign(f.areaB);
    const futureRound = await campaign(f.areaA, '2099-04-01', '2099-04-10');
    const mark = (who) => ({ childId: who.id, status: 'vaccinated' });
    const results = await push([
      visit(h.id, [mark(c), mark(otherChild)]),
      visit(h.id, [mark(five)]),
      visit(h.id, [mark(deceased)]),
      visit(h.id, [mark(c)], { campaignId: foreignRound.id }),
      visit(h.id, [mark(c)], { visitedOn: '2026-04-30' }),
      visit(h.id, [mark(c)], { campaignId: futureRound.id, visitedOn: '2099-04-02' }),
      visit(h.id, [mark({ id: randomUUID() })]),
    ]).expect(200);
    expect(results.body.results.map(({ reason }) => reason)).toEqual([
      'WRONG_HOUSEHOLD', 'NOT_ELIGIBLE_CHILD', 'NOT_ELIGIBLE_CHILD', 'OUT_OF_AREA', 'INVALID_CAMPAIGN_DATE', 'INVALID_CAMPAIGN_DATE', 'MISSING_PARENT',
    ]);
    await push([visit(h.id, [{ childId: c.id, status: 'refused' }])]).expect(400);
    await push([visit(h.id, [{ childId: c.id, status: 'not_available', reason: 'past_reaction' }])]).expect(400);
    await push([visit(h.id, [mark(c), mark(c)])]).expect(400);
    await push([record('immunisations', { childId: c.id, antigen: 'OPV', doseNumber: 0, givenOn: '2024-01-03', scheduleVersion: 'test' })]).expect(400);
    const { rows: [counts] } = await query(`SELECT (SELECT count(*)::int FROM campaign_household_status) AS visits,
      (SELECT count(*)::int FROM campaign_child_doses) AS doses, (SELECT count(*)::int FROM revisits) AS revisits`);
    expect(counts).toEqual({ visits: 0, doses: 0, revisits: 0 });
  });

  test('retains append-only revisit history and clears follow-up after a later vaccination without duplicate doses', async () => {
    const h = household();
    const c = child(h.id);
    const next = visit(h.id, [{ childId: c.id, status: 'vaccinated' }], { visitedOn: REVISITED });
    await push([h, c, next]).expect(200);
    // The earlier visit was made offline and arrived after the successful revisit.
    const late = visit(h.id, [{ childId: c.id, status: 'refused', reason: 'past_reaction' }]);
    await push([late]).expect(200);
    const repeat = await push([next]).expect(200);
    expect(repeat.body.results[0].status).toBe('created'); // Stored operation receipt.
    const legacyRetry = await push([{ ...next, operationId: undefined }]).expect(200);
    expect(legacyRetry.body.results[0].status).toBe('unchanged');
    const altered = await push([{ ...next, operationId: randomUUID(), baseVersion: 1, data: late.data }]).expect(200);
    expect(altered.body.results[0]).toMatchObject({ status: 'rejected', reason: 'IMMUTABLE_CAMPAIGN_VISIT' });
    const second = visit(h.id, next.data.outcomes, { visitedOn: END });
    const duplicate = await push([second]).expect(200);
    expect(duplicate.body.results[0].status).toBe('created');
    const { rows: [counts] } = await query(`SELECT (SELECT count(*)::int FROM campaign_household_status) AS visits,
      (SELECT count(*)::int FROM campaign_child_doses) AS doses,
      (SELECT count(*)::int FROM revisits WHERE completed_at IS NOT NULL) AS completed`);
    expect(counts).toEqual({ visits: 3, doses: 1, completed: 1 });
    const before = await get('/child-analytics/polio/follow-up', supervisor, { endDate: VISITED }).expect(200);
    const after = await get('/child-analytics/polio/follow-up', supervisor, { endDate: REVISITED }).expect(200);
    expect(before.body.children.map(({ childId }) => childId)).toEqual([c.id]);
    expect(after.body.total).toBe(0);
  });

  test('derives no eligible, refused and unavailable statuses; last-day revisit remains within the round', async () => {
    const empty = household('Empty house');
    const unavailable = household('Unavailable house');
    const refused = household('Refusal house');
    const c1 = child(unavailable.id);
    const c2 = child(refused.id);
    const c3 = child(refused.id);
    await push([empty, unavailable, refused, c1, c2, c3]).expect(200);
    const outcomes = [
      visit(empty.id, [], { visitedOn: END }),
      visit(unavailable.id, [{ childId: c1.id, status: 'not_available' }], { visitedOn: END }),
      visit(refused.id, [{ childId: c2.id, status: 'refused', reason: 'religious_concern' }, { childId: c3.id, status: 'not_available' }], { visitedOn: END }),
    ];
    await push(outcomes).expect(200);
    const { body } = await get('/child-analytics/polio', supervisor, { endDate: END }).expect(200);
    expect(body.summary).toMatchObject({ noEligibleHouseholds: 1, notAvailableHouseholds: 1, refusalHouseholds: 1, refusals: 1 });
    const queue = await get('/child-analytics/polio/follow-up', supervisor, { endDate: END }).expect(200);
    expect(queue.body.children.map(({ revisitOn }) => revisitOn)).toEqual([END, END, END]);
    await expect(get('/child-analytics/polio/follow-up', supervisor).then((res) => res.body.total)).resolves.toBe(0);
  });

  test('syncs a manual refusal reason and keeps older devices able to read the visit', async () => {
    const home = household();
    const person = child(home.id);
    await push([home, person]).expect(200);
    const refused = { childId: person.id, status: 'refused', reason: 'other' };
    await push([visit(home.id, [refused])]).expect(400);
    await push([visit(home.id, [{ ...refused, reasonText: '   ' }])]).expect(400);
    await push([visit(home.id, [{ ...refused, reason: 'misinformation', reasonText: 'Extra' }])]).expect(400);

    const saved = visit(home.id, [{ ...refused, reasonText: '  Family requests another visit  ' }]);
    expect((await push([saved]).expect(200)).body.results[0].status).toBe('created');
    expect((await push([{ ...saved, operationId: undefined }]).expect(200)).body.results[0].status).toBe('unchanged');
    const pull = await get('/sync/pull').expect(200);
    const outcome = pull.body.records.find(({ id }) => id === saved.id).data.outcomes[0];
    expect(outcome).toMatchObject({ status: 'refused', reason: null, reasonText: 'Family requests another visit' });
    const queue = await get('/child-analytics/polio/follow-up', supervisor, { endDate: VISITED }).expect(200);
    expect(queue.body.children[0]).toMatchObject({ reason: 'other', reasonText: 'Family requests another visit' });
  });

  test('concurrent retries across two activated devices retain one visit and one dose', async () => {
    const h = household();
    const c = child(h.id);
    await push([h, c]).expect(200);
    const otherDevice = await insertActivatedDevice(f.lhwA);
    const otherToken = tokenFor(f.lhwA, 'lhw', otherDevice);
    const entry = visit(h.id, [{ childId: c.id, status: 'vaccinated' }]);
    const responses = await Promise.all([
      push([entry]).expect(200), push([entry], otherToken, otherDevice).expect(200),
    ]);
    expect(responses.map((res) => res.body.results[0].status).sort()).toEqual(['created', 'unchanged']);
    const { rows: [counts] } = await query(`SELECT (SELECT count(*)::int FROM campaign_household_status) AS visits,
      (SELECT count(*)::int FROM campaign_child_doses) AS doses`);
    expect(counts).toEqual({ visits: 1, doses: 1 });
  });

  test('keeps known campaign progress and pending children when an offline phone has an incomplete roster', async () => {
    const h = household();
    const vaccinated = child(h.id, 'First phone vaccination');
    const pending = child(h.id, 'First phone refusal');
    const encountered = child(h.id, 'Second phone vaccination');
    const unseen = child(h.id, 'No visit outcome');
    const firstVisit = visit(h.id, [
      { childId: vaccinated.id, status: 'vaccinated' },
      { childId: pending.id, status: 'refused', reason: 'religious_concern' },
    ]);
    await push([h, vaccinated, pending, unseen, firstVisit]).expect(200);
    const otherDevice = await insertActivatedDevice(f.lhwA);
    const otherToken = tokenFor(f.lhwA, 'lhw', otherDevice);
    const secondVisit = visit(h.id, [{ childId: encountered.id, status: 'vaccinated' }], { visitedOn: REVISITED });
    const nextDay = await push([encountered, secondVisit], otherToken, otherDevice).expect(200);
    expect(nextDay.body.results.map(({ status }) => status)).toEqual(['created', 'created']);

    const params = { endDate: REVISITED, roundId: round.round_id };
    const { body } = await get('/child-analytics/polio', supervisor, params).expect(200);
    expect(body.summary).toMatchObject({ householdsVisited: 1, childrenEligible: 3, childrenVaccinated: 2, partialHouseholds: 1, refusals: 1 });
    expect(body.households[0]).toMatchObject({ status: 'partially_covered', nextRevisitOn: REVISITED });
    const { body: queue } = await get('/child-analytics/polio/follow-up', supervisor, params).expect(200);
    expect(queue.children.map(({ childId }) => childId)).toEqual([pending.id]);
    const { body: noOpv } = await get('/child-analytics/children', supervisor, { endDate: REVISITED, followUp: 'no-opv' }).expect(200);
    expect(noOpv.children.map(({ id }) => id)).toEqual([unseen.id, pending.id]);
  });
});

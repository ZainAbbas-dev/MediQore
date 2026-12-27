// Checks the synthetic data generator (P0-8, LI-10). The database tests run
// against DATABASE_URL after the migrations and roll back their data.
const { describe, test, before, after } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { Client } = require('pg');
const { generateSynthetic, buildSynthetic } = require('../seeds/synthetic/generate');
const { readOptions } = require('../seeds/synthetic/index');
const { DISTRICTS } = require('../seeds/synthetic/names');

const envFile = path.join(__dirname, '..', '.env');
if (fs.existsSync(envFile)) process.loadEnvFile(envFile);

const NOW = '2026-09-01T12:00:00Z';
const SMALL = { prefix: 'test', districts: 2, tehsilsPerDistrict: 1, ucsPerTehsil: 1, areasPerUc: 2, householdsPerLhw: 20, now: NOW };
const DAY = 24 * 60 * 60 * 1000;

const tablesOf = (built) => Object.fromEntries(built.tables);

describe('synthetic data (in memory)', () => {
  const data = tablesOf(buildSynthetic({ ...SMALL, seed: 3 }, 'hash'));

  test('the same seed gives the same rows, another seed different ones', () => {
    assert.deepEqual(buildSynthetic({ ...SMALL, seed: 3 }, 'hash'), buildSynthetic({ ...SMALL, seed: 3 }, 'hash'));
    const other = tablesOf(buildSynthetic({ ...SMALL, seed: 4 }, 'hash'));
    assert.notEqual(other.households[0].id, data.households[0].id);
  });

  test('builds the requested geography, accounts and households', () => {
    assert.equal(data.districts.length, 2);
    assert.equal(data.areas.length, 4);
    assert.equal(data.lhw_profiles.length, 4); // one LHW per area
    assert.equal(data.supervisor_areas.length, 4); // each area has its tehsil's supervisor
    assert.equal(data.users.filter((u) => u.role === 'admin').length, 1);
    assert.equal(data.households.length, 4 * 20);
    assert.ok(data.women.length > 0 && data.visits.length >= data.women.length);
    assert.ok(data.users.every((u) => u.username.startsWith('test.')));
  });

  test('builds representative supervisor portal records within each area', () => {
    assert.ok(data.risk_assessments.some((risk) => risk.final_level === 'red'));
    assert.ok(data.risk_flags.length > 0);
    assert.ok(data.emergency_alerts.every((alert) => alert.owner === 'phone'));
    assert.equal(data.alert_attempts.length, data.emergency_alerts.length * 3);
    assert.equal(data.referrals.length, data.emergency_alerts.length);
    assert.ok(data.referrals.every((referral) => data.hospitals.some(({ id }) => id === referral.hospital_id)));
    assert.equal(data.children.filter((child) => child.source !== 'outcome').length, data.areas.length * 2);
    assert.equal(data.immunisations.length, data.areas.length);
    assert.equal(new Set(data.campaigns.map((campaign) => campaign.round_id)).size, 1);
    assert.ok(data.campaign_household_status.some((visit) => visit.status === 'refusal'));
    assert.ok(data.nutrition_screenings.some((screening) => screening.malnutrition_class === 'sam'));
  });

  test('the pregnancy journey follows the Clinical Rules Table (M6 FE-1, FE-2, FE-4)', () => {
    const all = tablesOf(buildSynthetic({ seed: 1, now: NOW }, 'hash'));
    const pregnancies = new Map(all.pregnancies.map((pregnancy) => [pregnancy.id, pregnancy]));
    const visits = new Map(all.visits.map((visit) => [visit.id, visit]));
    const today = NOW.slice(0, 10);
    for (const contact of all.anc_schedule) {
      assert.ok(contact.due_on >= pregnancies.get(contact.pregnancy_id).registered_on);
      if (contact.completed_visit_id) assert.equal(visits.get(contact.completed_visit_id).pregnancy_id, contact.pregnancy_id);
    }
    const open = all.anc_schedule.filter((contact) => pregnancies.get(contact.pregnancy_id).status === 'active');
    assert.ok(open.some((contact) => contact.completed_visit_id));
    assert.ok(open.some((contact) => !contact.completed_visit_id && contact.due_on < today), 'a missed contact');
    assert.ok(all.tt_doses.length && all.supplement_logs.length && all.health_documents.length);
    assert.ok(all.risk_flags.some((flag) => flag.flag_key.startsWith('anaemia_hb_')));

    const types = all.pregnancy_outcomes.map((outcome) => outcome.outcome_type);
    assert.ok(types.includes('live_birth') && types.includes('miscarriage') && types.includes('moved_out'));
    for (const outcome of all.pregnancy_outcomes) {
      const babies = all.children.filter((child) => child.pregnancy_outcome_id === outcome.id);
      assert.equal(babies.length > 0, outcome.outcome_type === 'live_birth');
      assert.ok(babies.every((baby) => baby.date_of_birth === outcome.outcome_on));
      assert.equal(pregnancies.get(outcome.pregnancy_id).status, 'closed');
      assert.equal(outcome.needs_review, outcome.outcome_type === 'maternal_death');
    }
  });

  test('every record is made by its LHW, in the LHW area, as a UUID v4', () => {
    const lhwArea = new Map(data.lhw_profiles.map((p) => [p.user_id, p.area_id]));
    const uuidV4 = /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/;
    for (const table of ['households', 'women', 'pregnancies', 'obstetric_history', 'visits']) {
      for (const row of data[table]) {
        assert.match(row.id, uuidV4);
        assert.equal(lhwArea.get(row.created_by), row.area_id, `${table} ${row.id}`);
      }
    }
  });

  test('every supervisor has a made-up phone number for the app\'s emergency call (M1 FE-2)', () => {
    const supervisors = data.users.filter((u) => u.role === 'supervisor');
    assert.ok(supervisors.length > 0);
    for (const s of supervisors) assert.match(s.phone, /^0000-\d{7}$/);
    assert.ok(data.users.filter((u) => u.role !== 'supervisor').every((u) => u.phone === null));
  });

  test('a DHQ hospital per district and a THQ per tehsil, near their district, made by the admin (M10 FE-3)', () => {
    const admin = data.users.find((u) => u.role === 'admin');
    assert.deepEqual(data.hospitals.map((h) => h.facility_type).sort(), ['DHQ', 'DHQ', 'THQ', 'THQ']);
    const centres = DISTRICTS.slice(0, 2);
    for (const h of data.hospitals) {
      assert.equal(h.created_by, admin.id);
      assert.match(h.phone, /^0000-\d{7}$/);
      assert.ok(data.districts.some((d) => d.id === h.district_id));
      assert.ok(centres.some((d) => Math.abs(h.latitude - d.lat) < 0.4 && Math.abs(h.longitude - d.lng) < 0.4), h.name);
    }
  });

  test('patient IDs are [LHW code]-[activation number]-[sequence], and unique (M2 FE-1)', () => {
    const codes = new Map(data.lhw_profiles.map((p) => [p.user_id, p.lhw_code]));
    for (const woman of data.women) {
      assert.match(woman.patient_code, new RegExp(`^${codes.get(woman.created_by)}-\\d{2}-\\d{4}$`));
      assert.match(woman.contact_number, /^0000-\d{7}$/); // never a real phone number
    }
    assert.equal(new Set(data.women.map((w) => w.patient_code)).size, data.women.length);
  });

  test('households sit near their district', () => {
    const centres = DISTRICTS.slice(0, 2);
    for (const h of data.households) {
      assert.ok(centres.some((d) => Math.abs(h.latitude - d.lat) < 0.35 && Math.abs(h.longitude - d.lng) < 0.35),
        `${h.household_number} at ${h.latitude}, ${h.longitude}`);
    }
  });

  test('dates follow each other and never pass "now"', () => {
    const now = new Date(NOW);
    const households = new Map(data.households.map((h) => [h.id, h]));
    const women = new Map(data.women.map((w) => [w.id, w]));
    const pregnancies = new Map(data.pregnancies.map((p) => [p.id, p]));
    for (const w of data.women) {
      assert.ok(w.created_on_device > households.get(w.household_id).created_on_device);
    }
    for (const p of data.pregnancies) {
      const monthsSince = Math.floor((now - women.get(p.woman_id).created_on_device) / (30 * DAY));
      assert.ok(p.pregnancy_month_at_registration + monthsSince <= 9, 'still pregnant today');
    }
    for (const p of data.pregnancies) {
      const weeksNow = 40 - (new Date(`${p.estimated_delivery_date}T00:00:00Z`) - now) / (7 * DAY);
      assert.ok(weeksNow > 0 && weeksNow < 42, `estimated delivery date ${p.estimated_delivery_date} fits a pregnancy`);
      assert.equal(p.lmp_date !== null, p.edd_basis === 'lmp');
      assert.equal(p.reported_edd !== null, p.edd_basis === 'edd');
    }
    for (const v of data.visits) {
      assert.ok(v.visited_at >= pregnancies.get(v.pregnancy_id).created_on_device);
      assert.ok(v.visited_at <= now);
    }
  });

  test('vitals are stored in the schema units and plausible ranges', () => {
    for (const v of data.visits) {
      assert.ok(v.systolic_bp_mmhg >= 85 && v.systolic_bp_mmhg <= 200);
      assert.ok(v.diastolic_bp_mmhg >= 50 && v.diastolic_bp_mmhg < v.systolic_bp_mmhg);
      assert.ok(v.temperature_c >= 36 && v.temperature_c <= 40); // °C, not °F
      assert.ok(v.pulse_bpm >= 60 && v.pulse_bpm <= 130);
      assert.ok(v.weight_kg >= 40 && v.weight_kg <= 120);
      const mmol = v.blood_sugar_unit === 'mg_dl' ? v.blood_sugar_value / 18 : v.blood_sugar_value;
      assert.ok(v.blood_sugar_value === null || (mmol >= 3.4 && mmol <= 15.1)); // stored in its own unit
    }
    assert.ok(data.visits.some((v) => v.blood_sugar_value === null), 'blood sugar is optional');
    assert.ok(data.visits.some((v) => v.blood_sugar_unit === 'mg_dl' && Number.isInteger(v.blood_sugar_value)), 'mg/dL kept as recorded');
  });

  test('a blood sugar reading carries its unit, date and source; the danger-sign checklist is answered (M3 FE-1)', () => {
    const checklist = ['convulsions', 'severe_headache', 'blurred_vision', 'severe_abdominal_pain', 'fast_breathing', 'fever_with_weakness'];
    for (const v of data.visits) {
      if (v.blood_sugar_value === null) {
        assert.equal(v.blood_sugar_unit, null);
        assert.equal(v.blood_sugar_measured_on, null);
        assert.equal(v.blood_sugar_source, null);
      } else {
        assert.ok(['mmol_l', 'mg_dl'].includes(v.blood_sugar_unit));
        assert.equal(v.blood_sugar_measured_on, v.visited_at.toISOString().slice(0, 10));
        assert.ok(['glucometer', 'lab_report'].includes(v.blood_sugar_source));
      }
      for (const sign of checklist) assert.equal(typeof v[sign], 'boolean', `${sign} is a yes/no answer`);
      assert.ok(v.fever || !v.fever_with_weakness, 'fever with weakness needs fever');
    }
  });

  test('a few possible duplicates wait for Conflict Review, both records stored (M3 FE-2)', () => {
    const big = tablesOf(buildSynthetic({ ...SMALL, seed: 3, householdsPerLhw: 60 }, 'hash'));
    assert.ok(big.sync_conflicts.length > 0);
    const women = new Map(big.women.map((w) => [w.id, w]));
    for (const c of big.sync_conflicts) {
      const existing = women.get(c.existing_record_id);
      const incoming = women.get(c.incoming_record_id);
      assert.equal(c.status, 'pending');
      assert.equal(c.reason, 'possible_duplicate');
      assert.ok(existing && incoming, 'both women are stored');
      assert.equal(incoming.name, existing.name);
      assert.equal(incoming.husband_name, existing.husband_name);
      assert.equal(incoming.household_id, existing.household_id);
      assert.notEqual(incoming.patient_code, existing.patient_code);
      assert.equal(c.area_id, existing.area_id);
    }
  });
});

describe('seed:synthetic options', () => {
  test('reads the counts and flags', () => {
    const { overrides, reset, allowRemote } = readOptions(['--seed', '9', '--districts', '3', '--households', '5', '--reset']);
    assert.equal(overrides.seed, 9);
    assert.equal(overrides.districts, 3);
    assert.equal(overrides.householdsPerLhw, 5);
    assert.equal(reset, true);
    assert.equal(allowRemote, false);
  });

  test('rejects bad values', () => {
    assert.throws(() => readOptions(['--districts', '9']), /--districts/);
    assert.throws(() => readOptions(['--households', 'many']), /--households/);
    assert.throws(() => readOptions(['--prefix', 'Bad Prefix']), /--prefix/);
  });
});

describe('synthetic data (in PostgreSQL)', () => {
  let client;

  before(async () => {
    assert.ok(process.env.DATABASE_URL, 'Set DATABASE_URL (see db/.env.example) and run npm run migrate:up first');
    client = new Client({ connectionString: process.env.DATABASE_URL });
    await client.connect();
  });

  after(async () => {
    await client?.end();
  });

  test('reuses the existing admin when a second set of synthetic accounts is loaded', async () => {
    await client.query('BEGIN');
    try {
      const first = await generateSynthetic(client, { ...SMALL, prefix: 'first', seed: 101 });
      const second = await generateSynthetic(client, { ...SMALL, prefix: 'second', seed: 102 });
      assert.equal(second.accounts.admin, first.accounts.admin);
      assert.equal(second.reusedAdmin, true);
      const { rows } = await client.query("SELECT username FROM users WHERE role = 'admin' AND username IN ('first.admin', 'second.admin')");
      assert.deepEqual(rows, [{ username: 'first.admin' }]);
    } finally {
      await client.query('ROLLBACK');
    }
  });

  test('the polio demo migration only adds one active round and three children to the seeded LHW area', async () => {
    const migration = fs.readFileSync(path.join(__dirname, '../migrations/1792300000001_seed_sadia_polio_demo.sql'), 'utf8')
      .split('-- Down Migration')[0];
    const demoRounds = () => client.query(
      `SELECT a.name AS area, c.starts_on = (now() AT TIME ZONE 'Asia/Karachi')::date AS starts_today,
              c.ends_on - c.starts_on AS date_span
       FROM campaigns c JOIN areas a ON a.id = c.area_id
       WHERE c.name = 'Synthetic OPV Demo - Area 0101-1' AND c.deleted_at IS NULL`,
    );

    await client.query('BEGIN');
    try {
      await client.query(migration);
      assert.equal((await demoRounds()).rowCount, 0);

      await generateSynthetic(client, { ...SMALL, prefix: 'syn' });
      await client.query(migration);
      await client.query(migration);
      assert.deepEqual((await demoRounds()).rows, [{ area: 'Area 0101-1', starts_today: true, date_span: 13 }]);

      const { rows } = await client.query(
        `SELECT c.name, c.date_of_birth < current_date AS already_born, a.name AS area
         FROM children c JOIN households h ON h.id = c.household_id AND h.area_id = c.area_id
         JOIN areas a ON a.id = h.area_id
         WHERE h.household_number = 'SYN-POLIO-DEMO' ORDER BY c.name`,
      );
      assert.deepEqual(rows, ['Demo Ali', 'Demo Amina', 'Demo Maryam']
        .map((name) => ({ name, already_born: true, area: 'Area 0101-1' })));
    } finally {
      await client.query('ROLLBACK');
    }
  });

  test('loads into the schema, and the server numbers every synced row', async () => {
    await client.query('BEGIN');
    try {
      const { counts, accounts } = await generateSynthetic(client, { ...SMALL, prefix: 'pgtest', seed: 11 });
      assert.equal(accounts.lhws.length, 4);

      for (const table of [
        'households', 'women', 'pregnancies', 'obstetric_history', 'visits', 'hospitals',
        'anc_schedule', 'tt_doses', 'supplement_logs', 'health_documents', 'pregnancy_outcomes',
        'risk_assessments', 'risk_flags', 'emergency_alerts', 'alert_attempts', 'referrals', 'children', 'immunisations', 'nutrition_screenings', 'campaigns',
        'campaign_household_status', 'campaign_child_doses',
      ]) {
        const { rows: [row] } = await client.query(
          `SELECT count(*)::int AS n, count(server_seq)::int AS numbered, count(synced_at)::int AS synced
           FROM ${table} WHERE created_by IN (SELECT id FROM users WHERE username LIKE 'pgtest.%')`,
        );
        assert.deepEqual(row, { n: counts[table], numbered: counts[table], synced: counts[table] }, table);
      }

      // A supervisor sees households only through the assigned areas.
      const { rows: [scoped] } = await client.query(
        `SELECT count(*)::int AS n FROM households h
         JOIN supervisor_areas sa ON sa.area_id = h.area_id AND sa.deleted_at IS NULL
         JOIN users u ON u.id = sa.supervisor_id
         WHERE u.username = $1`, ['pgtest.sup.01']);
      assert.equal(scoped.n, 2 * SMALL.householdsPerLhw);
    } finally {
      await client.query('ROLLBACK');
    }
  });
});

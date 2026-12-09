const { test } = require('node:test');
const assert = require('node:assert/strict');
const { Client } = require('pg');
const { demoConnectionString, seedPolioDemo } = require('../seeds/polio-demo');
const { generateSynthetic } = require('../seeds/synthetic/generate');

test('the polio demo requires an explicit local test or demo database', () => {
  const local = 'postgres://worker@127.0.0.1:5432/mediqore_demo';
  assert.equal(demoConnectionString(local), local);
  for (const url of [
    undefined, 'postgres://worker@db.example.org/mediqore_demo',
    'postgres://worker@127.0.0.1/mediqore',
    `${local}?host=db.example.org`,
  ]) {
    assert.throws(() => demoConnectionString(url), /loopback PostgreSQL/);
  }
});

test('four LHWs get separate active assignments, varied historical outcomes and pending households', async () => {
  const client = new Client({ connectionString: process.env.DATABASE_URL });
  await client.connect();
  try {
    await client.query('BEGIN');
    await assert.rejects(seedPolioDemo(client), /four synthetic LHWs/);
    await generateSynthetic(client, {
      prefix: 'syn', districts: 1, tehsilsPerDistrict: 1, ucsPerTehsil: 2, areasPerUc: 2, householdsPerLhw: 2,
    });
    const verify = () => client.query(
      `SELECT u.username, c.id, c.round_id, v.status,
              v.children_vaccinated, jsonb_array_length(v.outcomes)::int AS answers,
              count(DISTINCT pending.id)::int AS pending,
              count(DISTINCT r.id)::int AS revisits,
              count(DISTINCT dose.id)::int AS doses,
              max(f.reason) AS refusal,
              max(f.reason_text) AS reason_text
       FROM campaigns c
       JOIN lhw_profiles p ON p.area_id = c.area_id
       JOIN users u ON u.id = p.user_id
       JOIN campaign_household_status v ON v.campaign_id = c.id AND v.area_id = c.area_id AND v.created_by = u.id
       JOIN households pending ON pending.area_id = c.area_id AND pending.id <> v.household_id
         AND pending.household_number LIKE 'SYN-OPV-%-B'
       JOIN children child ON child.household_id = pending.id AND child.area_id = c.area_id
         AND child.date_of_birth BETWEEN c.starts_on - interval '4 years' AND c.starts_on
       LEFT JOIN revisits r ON r.campaign_household_status_id = v.id AND r.area_id = c.area_id
         AND r.scheduled_on BETWEEN c.starts_on AND c.ends_on AND r.completed_at IS NULL
       LEFT JOIN refusals f ON f.campaign_household_status_id = v.id AND f.child_id = r.child_id AND f.area_id = c.area_id
       LEFT JOIN campaign_child_doses dose ON dose.campaign_household_status_id = v.id AND dose.area_id = c.area_id
       WHERE c.name = 'Synthetic OPV Field Demo' AND (now() AT TIME ZONE 'Asia/Karachi')::date BETWEEN c.starts_on AND c.ends_on
       GROUP BY u.username, c.id, v.id ORDER BY u.username`,
    );
    const workers = await seedPolioDemo(client);
    const { rows } = await verify();
    assert.deepEqual(rows.map((row) => row.username), workers);
    assert.equal(new Set(rows.map((row) => row.round_id)).size, 1);
    assert.deepEqual(rows.map((row) => [
      row.status, row.children_vaccinated, row.answers, row.pending, row.revisits, row.doses, row.refusal,
    ]), [
      ['partially_covered', 1, 2, 1, 1, 1, 'misinformation'],
      ['not_available', 0, 1, 1, 1, 0, null],
      ['all_vaccinated', 1, 1, 1, 0, 1, null],
      ['refusal', 0, 1, 1, 1, 0, 'other'],
    ]);
    assert.match(rows.at(-1).reason_text, /^Synthetic example/);
    await seedPolioDemo(client);
    assert.deepEqual((await verify()).rows, rows);
  } finally {
    await client.query('ROLLBACK');
    await client.end();
  }
});

// Repeatable Module 7 scenarios for a disposable database with synthetic accounts.
const { createHash } = require('node:crypto');
const { Client } = require('pg');

const scenarios = [
  ['vaccinated', 'refused'],
  ['not_available'],
  ['vaccinated'],
  ['refused'],
];

const usernames = scenarios.map((_, index) => `syn.lhw.00${index + 1}`);

function demoConnectionString(value) {
  const url = new URL(value || 'about:blank');
  if (!['postgres:', 'postgresql:'].includes(url.protocol)
      || !['localhost', '127.0.0.1', '[::1]'].includes(url.hostname)
      || !/^\/[a-z][a-z0-9_]*_(test|demo)$/.test(url.pathname)
      || url.search || url.hash) {
    throw new Error('Set DATABASE_URL explicitly to a loopback PostgreSQL database ending in _test or _demo.');
  }
  return url.href;
}

function demoId(...parts) {
  const id = createHash('sha256').update(JSON.stringify(['mediqore-polio-demo', ...parts])).digest('hex');
  return `${id.slice(0, 8)}-${id.slice(8, 12)}-4${id.slice(13, 16)}-8${id.slice(17, 20)}-${id.slice(20, 32)}`;
}

async function seedHousehold(client, { id, area_id: areaId }, homeId, label, children) {
  await client.query(
    `INSERT INTO households (id, area_id, created_by, household_number, village, latitude, longitude)
     SELECT $1, $2, $3, $4, 'Synthetic Polio Demo', nearby.latitude, nearby.longitude
     FROM (SELECT 1) seed
     LEFT JOIN LATERAL (
       SELECT latitude, longitude FROM households
       WHERE area_id = $2 AND created_by = $3 AND latitude IS NOT NULL AND deleted_at IS NULL
       ORDER BY id LIMIT 1
     ) nearby ON true
     ON CONFLICT (id) DO NOTHING`,
    [homeId, areaId, id, label],
  );
  for (const [index, child] of children.entries()) {
    await client.query(
      `INSERT INTO children (id, area_id, created_by, household_id, name, sex, date_of_birth)
       VALUES ($1, $2, $3, $4, $5, $6, $7::date - $8::int)
       ON CONFLICT (id) DO NOTHING`,
      [child.childId, areaId, id, homeId, child.name, child.sex, child.week, 365 + index * 365],
    );
  }
}

async function seedVisit(client, { id, area_id: areaId }, { homeId, campaignId, week, outcomes, status }) {
  const visitId = demoId(campaignId, homeId, 'visit');
  const { rowCount } = await client.query(
    `INSERT INTO campaign_household_status
        (id, area_id, created_by, campaign_id, household_id, visited_on, children_under_5, children_vaccinated, status, outcomes)
     VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10) ON CONFLICT (id) DO NOTHING`,
    [visitId, areaId, id, campaignId, homeId, week, outcomes.length,
      outcomes.filter((outcome) => outcome.status === 'vaccinated').length, status, JSON.stringify(outcomes)],
  );
  if (!rowCount) return;

  await client.query(
    `INSERT INTO campaign_child_doses (area_id, created_by, campaign_id, campaign_household_status_id, child_id, given_on)
     SELECT $1, $2, $3, $4, "childId", $5
     FROM jsonb_to_recordset($6) AS o("childId" uuid, status text) WHERE status = 'vaccinated'`,
    [areaId, id, campaignId, visitId, week, JSON.stringify(outcomes)],
  );
  await client.query(
    `INSERT INTO refusals (area_id, created_by, campaign_household_status_id, child_id, reason, reason_text)
     SELECT $1, $2, $3, "childId", reason, "reasonText"
     FROM jsonb_to_recordset($4) AS o("childId" uuid, reason text, "reasonText" text) WHERE reason IS NOT NULL`,
    [areaId, id, visitId, JSON.stringify(outcomes)],
  );
  await client.query(
    `INSERT INTO revisits (area_id, created_by, campaign_household_status_id, child_id, scheduled_on)
     SELECT $1, $2, $3, "childId", "revisitOn"
     FROM jsonb_to_recordset($4) AS o("childId" uuid, "revisitOn" date) WHERE "revisitOn" IS NOT NULL`,
    [areaId, id, visitId, JSON.stringify(outcomes)],
  );
}

// The caller owns the transaction. An existing demo visit is immutable so
// rerunning the command never undoes a worker's follow-up.
async function seedPolioDemo(client) {
  await client.query("SELECT pg_advisory_xact_lock(hashtext('mediqore.polio_demo_seed'))");
  const { rows: workers } = await client.query(
    `SELECT worker.id, worker.username, worker_profile.area_id, admin.id AS admin_id,
            date_trunc('week', now() AT TIME ZONE 'Asia/Karachi')::date::text AS week,
            (date_trunc('week', now() AT TIME ZONE 'Asia/Karachi')::date + 1)::text AS revisit_on
     FROM users worker
     JOIN lhw_profiles worker_profile ON worker_profile.user_id = worker.id AND worker_profile.deleted_at IS NULL
     JOIN areas a ON a.id = worker_profile.area_id AND a.deleted_at IS NULL
     JOIN union_councils uc ON uc.id = a.union_council_id AND uc.deleted_at IS NULL
     JOIN tehsils t ON t.id = uc.tehsil_id AND t.deleted_at IS NULL
     JOIN districts d ON d.id = t.district_id AND d.deleted_at IS NULL
     CROSS JOIN users admin
     WHERE worker.username = ANY($1::text[]) AND worker.role = 'lhw'
       AND worker.deleted_at IS NULL AND worker.is_active
       AND worker_profile.lhw_code LIKE 'SYN-%' AND d.name LIKE '% [syn]'
       AND admin.username IN ('syn.admin', 'admin.demo') AND admin.role = 'admin' AND admin.deleted_at IS NULL AND admin.is_active
     ORDER BY worker.username`,
    [usernames],
  );
  if (workers.length !== usernames.length || new Set(workers.map(({ area_id }) => area_id)).size !== usernames.length) {
    throw new Error('Load the four synthetic LHWs in separate synthetic areas and their synthetic admin first.');
  }

  for (const [index, worker] of workers.entries()) {
    const { username, week, area_id: areaId, admin_id: adminId, revisit_on: revisitOn } = worker;
    const roundId = demoId(week, 'round');
    const campaignId = demoId(roundId, areaId);
    await client.query(
      `INSERT INTO campaigns (id, round_id, area_id, created_by, name, starts_on, ends_on)
       VALUES ($1, $2, $3, $4, 'Synthetic OPV Field Demo', $5, $5::date + 6)
       ON CONFLICT (id) DO NOTHING`,
      [campaignId, roundId, areaId, adminId, week],
    );

    const homeId = demoId(areaId, 'visited');
    const newHomeId = demoId(areaId, 'pending');
    const children = scenarios[index].map((_, childIndex) => ({
      childId: demoId(homeId, childIndex), week,
      name: ['Demo Amina', 'Demo Hamza'][childIndex], sex: childIndex === 0 ? 'female' : 'male',
    }));
    await seedHousehold(client, worker, homeId, `SYN-OPV-${username.slice(-3)}-A`, children);
    await seedHousehold(client, worker, newHomeId, `SYN-OPV-${username.slice(-3)}-B`, [
      { childId: demoId(newHomeId, 0), name: 'Demo Maryam', sex: 'female', week },
    ]);

    const outcomes = scenarios[index].map((status, childIndex) => ({
      childId: children[childIndex].childId,
      status,
      revisitOn: status === 'vaccinated' ? null : revisitOn,
      ...(status === 'refused' && (index === 3
        ? { reason: 'other', reasonText: 'Synthetic example: caregiver requested a further discussion.' }
        : { reason: 'misinformation' })),
    }));
    await seedVisit(client, worker, {
      homeId, campaignId, week, outcomes, status: ['partially_covered', 'not_available', 'all_vaccinated', 'refusal'][index],
    });
  }
  return usernames;
}

async function main() {
  const client = new Client({ connectionString: demoConnectionString(process.env.DATABASE_URL) });
  await client.connect();
  try {
    await client.query('BEGIN');
    const workers = await seedPolioDemo(client);
    await client.query('COMMIT');
    console.log(`Synthetic OPV scenarios ready for ${workers.join(', ')}.`);
  } catch (error) {
    await client.query('ROLLBACK');
    throw error;
  } finally {
    await client.end();
  }
}

if (require.main === module) {
  main().catch((error) => {
    console.error(error.message);
    process.exitCode = 1;
  });
}

module.exports = { demoConnectionString, seedPolioDemo };

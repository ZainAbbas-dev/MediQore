// LI-10: synthetic data generator (P0-8). Builds made-up districts, Union
// Councils, areas, accounts, households with GPS, pregnant women, visits, a
// few possible duplicates waiting for Conflict Review (M3 FE-2) and hospitals (M10 FE-3), so
// all development, testing and demos run without real patient data.
//
// generateSynthetic(client, options) inserts everything through `client`; the
// caller owns the transaction. Each module of the app adds its own step below
// (definition of done: "synthetic data for the module added to the seed script").
const bcrypt = require('bcryptjs');
const { createRandom } = require('./random');
const geography = require('./steps/geography');
const accounts = require('./steps/accounts');
const households = require('./steps/households');
const maternal = require('./steps/maternal');
const conflicts = require('./steps/conflicts');
const facilities = require('./steps/facilities');
const supervision = require('./steps/supervision');
const pregnancyCare = require('./steps/pregnancy-care');
const { findSeedAdmin } = require('../admin-account');

const DEFAULTS = {
  seed: 1,
  prefix: 'syn', // marks every generated name and username, e.g. syn.lhw.001
  districts: 2,
  tehsilsPerDistrict: 2,
  ucsPerTehsil: 2,
  areasPerUc: 2,
  householdsPerLhw: 25,
  password: 'demo-password',
  now: undefined, // defaults to the current time
};

// Inserts row objects in chunks, one parameterised statement per chunk.
async function insertRows(client, table, rows) {
  if (!rows.length) return;
  // A row may leave out a column another row has: it then gets the column's default.
  const columns = [...new Set(rows.flatMap(Object.keys))];
  const chunkSize = Math.floor(60000 / columns.length);
  for (let start = 0; start < rows.length; start += chunkSize) {
    const chunk = rows.slice(start, start + chunkSize);
    const params = [];
    const tuples = chunk.map((row) => {
      return `(${columns.map((column) => (row[column] === undefined ? 'DEFAULT' : `$${params.push(row[column])}`)).join(', ')})`;
    });
    await client.query(`INSERT INTO ${table} (${columns.join(', ')}) VALUES ${tuples.join(', ')}`, params);
  }
}

// Builds every row in memory, without touching the database. The same seed,
// `now` and password hash always give exactly the same rows.
function buildSynthetic(overrides, passwordHash, existingAdmin) {
  const options = { ...DEFAULTS, ...overrides };
  const ctx = {
    options,
    random: createRandom(options.seed),
    now: options.now ? new Date(options.now) : new Date(),
    passwordHash,
  };

  const geo = geography.build(ctx);
  const people = accounts.build(ctx, geo);
  if (existingAdmin) {
    people.users.find((user) => user.role === 'admin').id = existingAdmin.id;
    people.summary.admin = existingAdmin.username;
  }
  const homes = households.build(ctx, people.lhws);
  const pregnant = maternal.build(ctx, homes);
  const held = conflicts.build(ctx, pregnant);
  const care = facilities.build(ctx, geo, people);
  const supervisionTables = supervision.build(ctx, geo, people, homes, pregnant, care);
  const supervised = Object.fromEntries(supervisionTables);
  // Module 6 leaves the files with a risk result open: their alerts and referrals stay on an active pregnancy.
  const journey = pregnancyCare.build(ctx, pregnant, new Set(supervised.risk_assessments.map((risk) => risk.pregnancy_id)));
  supervised.children.push(...journey.children);
  supervised.risk_flags.push(...journey.flags);

  // In insert order: parents before children.
  const tables = [
    ['districts', geo.districts],
    ['tehsils', geo.tehsils],
    ['union_councils', geo.unionCouncils],
    ['areas', geo.areas],
    ['users', existingAdmin ? people.users.filter((user) => user.role !== 'admin') : people.users],
    ['lhw_profiles', people.lhwProfiles],
    ['supervisor_areas', people.supervisorAreas],
    ['households', homes.rows],
    ['women', [...pregnant.women, ...held.women]],
    ['pregnancies', [...pregnant.pregnancies, ...held.pregnancies]],
    ['obstetric_history', [...pregnant.obstetricHistory, ...held.obstetricHistory]],
    ['visits', pregnant.visits],
    ['sync_conflicts', held.conflicts],
    ['hospitals', care.hospitals],
    ['anc_schedule', journey.anc],
    ['tt_doses', journey.tt],
    ['supplement_logs', journey.supplements],
    ['health_documents', journey.documents],
    ['pregnancy_outcomes', journey.outcomes],
    ...supervisionTables,
  ];
  return { tables, accounts: people.summary };
}

async function generateSynthetic(client, overrides = {}) {
  const password = overrides.password || DEFAULTS.password;
  const existingAdmin = await findSeedAdmin(client);
  const { tables, accounts: summary } = buildSynthetic(overrides, await bcrypt.hash(password, 10), existingAdmin);
  for (const [table, rows] of tables) {
    await insertRows(client, table, rows);
  }
  return {
    counts: Object.fromEntries(tables.map(([table, rows]) => [table, rows.length])),
    accounts: summary,
    reusedAdmin: Boolean(existingAdmin),
  };
}

module.exports = { generateSynthetic, buildSynthetic, DEFAULTS };

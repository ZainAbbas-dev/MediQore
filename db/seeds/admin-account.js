// Both seed commands reuse the active admin. Serialize first-time provisioning
// so running the two seed commands together cannot create two accounts.
async function findSeedAdmin(client) {
  await client.query("SELECT pg_advisory_xact_lock(hashtext('mediqore.admin_roster'))");
  const { rows: [admin] } = await client.query(
    `SELECT id, username, is_active FROM users
     WHERE role = 'admin' AND deleted_at IS NULL
     ORDER BY is_active DESC, created_at, id LIMIT 1`,
  );
  if (admin && !admin.is_active) {
    throw new Error('Restore the existing admin account before loading demo data');
  }
  return admin;
}

module.exports = { findSeedAdmin };

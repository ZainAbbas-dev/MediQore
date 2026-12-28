const db = require('../db/pool');
const { supervisorAreaIds } = require('./scope.service');

// Households visible to a portal user: a supervisor sees only their assigned
// areas, an admin sees all. Used by the dashboard map and table (M10 FE-1),
// which filter them by district, tehsil, Union Council, LHW and time period. The time
// period counts days back from when the server received the household, never
// from the phone's clock (LI-7). Households with a Red case come first, so the
// high-risk layer never misses one when an area has more households than `limit`.
async function listForPortal(user, { limit, districtId, tehsilId, unionCouncilId, lhwId, days }) {
  const params = [limit];
  const where = ['h.deleted_at IS NULL'];
  const add = (value, condition) => {
    params.push(value);
    where.push(condition.replace('?', `$${params.length}`));
  };
  if (user.role === 'supervisor') add(await supervisorAreaIds(db, user.id), 'h.area_id = ANY(?)');
  if (districtId) add(districtId, 't.district_id = ?');
  if (tehsilId) add(tehsilId, 'uc.tehsil_id = ?');
  if (unionCouncilId) add(unionCouncilId, 'a.union_council_id = ?');
  if (lhwId) add(lhwId, 'h.created_by = ?');
  let since = '';
  if (days) {
    params.push(days);
    since = `now() - make_interval(days => $${params.length})`;
    where.push(`(h.synced_at >= ${since} OR risk.risk_level IS NOT NULL)`);
  }

  const { rows } = await db.query(
    `SELECT h.id, h.household_number, h.village, h.address, h.latitude, h.longitude,
            h.area_id, a.name AS area_name, uc.name AS union_council_name, lp.lhw_code,
            h.server_seq, h.synced_at, h.created_on_device, risk.risk_level,
            count(*) OVER ()::int AS total, count(h.latitude) OVER ()::int AS located
     FROM households h
     JOIN areas a ON a.id = h.area_id
     JOIN union_councils uc ON uc.id = a.union_council_id
     JOIN tehsils t ON t.id = uc.tehsil_id
     LEFT JOIN lhw_profiles lp ON lp.user_id = h.created_by
     LEFT JOIN LATERAL (
       SELECT CASE max(CASE r.final_level WHEN 'red' THEN 3 WHEN 'yellow' THEN 2 WHEN 'green' THEN 1 END)
                WHEN 3 THEN 'red' WHEN 2 THEN 'yellow' WHEN 1 THEN 'green' END AS risk_level
       FROM women w JOIN pregnancies p ON p.woman_id = w.id AND p.area_id = h.area_id
       JOIN LATERAL (
         SELECT ra.final_level FROM risk_assessments ra
         JOIN visits v ON v.id = ra.visit_id AND v.area_id = h.area_id AND v.deleted_at IS NULL
         WHERE ra.pregnancy_id = p.id AND ra.area_id = h.area_id AND ra.deleted_at IS NULL
           AND v.visited_at <= now() ${since ? `AND v.visited_at >= ${since}` : ''}
         ORDER BY v.visited_at DESC, ra.server_seq DESC LIMIT 1
       ) r ON true
       WHERE w.household_id = h.id AND w.area_id = h.area_id AND w.deleted_at IS NULL
         AND p.deleted_at IS NULL AND p.status = 'active'
     ) risk ON true
     WHERE ${where.join(' AND ')}
     ORDER BY (risk.risk_level IS NOT DISTINCT FROM 'red') DESC, h.server_seq DESC
     LIMIT $1`,
    params,
  );

  const households = rows.map((row) => ({
    id: row.id,
    householdNumber: row.household_number,
    village: row.village,
    address: row.address,
    latitude: row.latitude === null ? null : Number(row.latitude),
    longitude: row.longitude === null ? null : Number(row.longitude),
    riskLevel: row.risk_level,
    areaId: row.area_id,
    areaName: row.area_name,
    unionCouncilName: row.union_council_name,
    registeredBy: row.lhw_code,
    serverSeq: Number(row.server_seq),
    syncedAt: row.synced_at,
    createdOnDevice: row.created_on_device,
  }));
  return { households, total: rows[0]?.total ?? 0, located: rows[0]?.located ?? 0 };
}

module.exports = { listForPortal };

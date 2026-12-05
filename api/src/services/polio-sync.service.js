const { writeAudit } = require('./audit.service');

function sameVisit(existing, data) {
  return existing.outcomes !== null && existing.campaign_id === data.campaignId
    && existing.household_id === data.householdId && existing.visited_on === data.visitedOn
    && JSON.stringify(existing.outcomes.map(({ childId, status, reason, reasonText }) => ({ childId, status, reason, reasonText })))
      === JSON.stringify(data.outcomes);
}

function householdStatus(outcomes, vaccinated) {
  if (!outcomes.length) return 'no_eligible_child';
  if (vaccinated === outcomes.length) return 'all_vaccinated';
  if (vaccinated) return 'partially_covered';
  return outcomes.some(({ status }) => status === 'refused') ? 'refusal' : 'not_available';
}

async function visitProblem(client, data, areaId) {
  const { rows: [scope] } = await client.query(
    `SELECT c.area_id AS campaign_area, h.area_id AS household_area,
            $3::date BETWEEN c.starts_on AND least(c.ends_on, (now() AT TIME ZONE 'Asia/Karachi')::date) AS valid_date,
            least($3::date + 1, c.ends_on) AS revisit_on
     FROM campaigns c CROSS JOIN households h
     WHERE c.id = $1 AND h.id = $2 AND c.deleted_at IS NULL AND h.deleted_at IS NULL`,
    [data.campaignId, data.householdId, data.visitedOn],
  );
  if (!scope) return { reason: 'MISSING_PARENT' };
  if (scope.campaign_area !== areaId || scope.household_area !== areaId) return { reason: 'OUT_OF_AREA' };
  if (!scope.valid_date) return { reason: 'INVALID_CAMPAIGN_DATE' };

  const { rows: [ages] } = await client.query(
    `SELECT count(c.id)::int AS found,
            bool_and(c.area_id = $2) AS same_area,
            bool_and(c.household_id = $3) AS same_household,
            bool_and(c.date_of_birth <= $4::date AND $4::date < c.date_of_birth + interval '5 years'
                     AND (c.deceased_on IS NULL OR c.deceased_on > $4::date)) AS eligible
     FROM children c WHERE c.id = ANY($1::uuid[]) AND c.deleted_at IS NULL`,
    [data.outcomes.map(({ childId }) => childId), areaId, data.householdId, data.visitedOn],
  );
  if (ages.found !== data.outcomes.length) return { reason: 'MISSING_PARENT' };
  if (ages.same_area === false) return { reason: 'OUT_OF_AREA' };
  if (ages.same_household === false) return { reason: 'WRONG_HOUSEHOLD' };
  if (ages.eligible === false) return { reason: 'NOT_ELIGIBLE_CHILD' };
  return { revisitOn: scope.revisit_on };
}

async function auditRows(client, ctx, rows, action, entityType, visitId) {
  for (const row of rows) {
    await writeAudit(client, {
      userId: ctx.userId, deviceId: ctx.deviceId, action, entityType, entityId: row.id,
      details: { campaignHouseholdStatusId: visitId, serverSeq: Number(row.server_seq) },
    });
  }
}

async function recordDoses(client, ctx, { areaId, campaignId, id, visitedOn, vaccinated }) {
  if (!vaccinated.length) return;
  // A repeat mark is retained in the visit history. Keep one dose for the
  // round, including the earliest recorded date if an older visit syncs late.
  const { rows: earlierDates } = await client.query(
    `UPDATE campaign_child_doses SET given_on = $1, campaign_household_status_id = $2
     WHERE area_id = $3 AND campaign_id = $4 AND child_id = ANY($5::uuid[])
       AND deleted_at IS NULL AND given_on > $1 RETURNING id, server_seq`,
    [visitedOn, id, areaId, campaignId, vaccinated],
  );
  const { rows: newDoses } = await client.query(
    `INSERT INTO campaign_child_doses (area_id, created_by, campaign_id, campaign_household_status_id, child_id, given_on, created_on_device)
     SELECT $1, $2, $3, $4, child_id, $5, $6 FROM unnest($7::uuid[]) AS child_id
     ON CONFLICT (campaign_id, child_id) WHERE deleted_at IS NULL DO NOTHING RETURNING id, server_seq`,
    [areaId, ctx.userId, campaignId, id, visitedOn, ctx.createdOnDevice, vaccinated],
  );
  await auditRows(client, ctx, earlierDates, 'edit', 'campaign_child_doses', id);
  await auditRows(client, ctx, newDoses, 'create', 'campaign_child_doses', id);
}

async function recordRefusals(client, ctx, { areaId, id, outcomes }) {
  const { rows } = await client.query(
    `INSERT INTO refusals (area_id, created_by, campaign_household_status_id, child_id, reason, reason_text, created_on_device)
     SELECT $1, $2, $3, "childId", reason, "reasonText", $4
     FROM jsonb_to_recordset($5) AS o("childId" uuid, reason text, "reasonText" text) WHERE reason IS NOT NULL
     RETURNING id, server_seq`,
    [areaId, ctx.userId, id, ctx.createdOnDevice, outcomes],
  );
  await auditRows(client, ctx, rows, 'create', 'refusals', id);
}

async function recordRevisits(client, ctx, { areaId, campaignId, id, visitedOn, serverSeq, outcomes }) {
  const { rows: completed } = await client.query(
    `UPDATE revisits r SET completed_at = $1::date::timestamp AT TIME ZONE 'Asia/Karachi', outcome = answer.status
     FROM campaign_household_status origin, jsonb_to_recordset($2) AS answer("childId" uuid, status text)
     WHERE r.campaign_household_status_id = origin.id AND r.area_id = $3 AND r.deleted_at IS NULL
       AND origin.campaign_id = $4 AND origin.area_id = r.area_id AND origin.deleted_at IS NULL
       AND r.child_id = answer."childId" AND (origin.visited_on, origin.server_seq) < ($1::date, $5::bigint)
       AND (r.completed_at IS NULL OR (r.completed_at AT TIME ZONE 'Asia/Karachi')::date > $1::date)
     RETURNING r.id, r.server_seq`,
    [visitedOn, outcomes, areaId, campaignId, serverSeq],
  );
  // An out-of-order visit still keeps its historical revisit. Close it on the
  // first already synced later visit that recorded an answer for that child.
  const { rows: scheduled } = await client.query(
    `INSERT INTO revisits (area_id, created_by, campaign_household_status_id, child_id, scheduled_on,
                          completed_at, outcome, created_on_device)
     SELECT $1, $2, $3, answer."childId", answer."revisitOn",
            later.visited_on::timestamp AT TIME ZONE 'Asia/Karachi', later.status, $4
     FROM jsonb_to_recordset($5) AS answer("childId" uuid, "revisitOn" date)
     LEFT JOIN LATERAL (
       SELECT v.visited_on, outcome->>'status' AS status FROM campaign_household_status v
       CROSS JOIN LATERAL jsonb_array_elements(v.outcomes) AS outcome
       WHERE v.campaign_id = $6 AND v.area_id = $1 AND v.deleted_at IS NULL
         AND (v.visited_on, v.server_seq) > ($7::date, $8::bigint) AND outcome->>'childId' = answer."childId"::text
       ORDER BY v.visited_on, v.server_seq LIMIT 1
     ) later ON true
     WHERE answer."revisitOn" IS NOT NULL RETURNING id, server_seq`,
    [areaId, ctx.userId, id, ctx.createdOnDevice, outcomes, campaignId, visitedOn, serverSeq],
  );
  await auditRows(client, ctx, completed, 'edit', 'revisits', id);
  await auditRows(client, ctx, scheduled, 'create', 'revisits', id);
}

async function applyVisit(client, ctx, record) {
  const { id, data, table } = record;
  const rejected = (reason) => ({ id, table, status: 'rejected', reason });
  // Use the existing sync write lock before reading the round's history. A
  // second phone can't reapply this visit or change the order of its revisits.
  await client.query("SELECT pg_advisory_xact_lock(hashtext('mediqore.sync_server_seq'))");
  const { rows: [existing] } = await client.query('SELECT * FROM campaign_household_status WHERE id = $1', [id]);
  if (existing && !ctx.allowedAreaIds.includes(existing.area_id)) return rejected('OUT_OF_AREA');
  if (record.deleted || existing?.deleted_at) return rejected('IMMUTABLE_CAMPAIGN_VISIT');
  if (existing) {
    return sameVisit(existing, data)
      ? { id, table, status: 'unchanged', serverSeq: Number(existing.server_seq), version: existing.version }
      : rejected('IMMUTABLE_CAMPAIGN_VISIT');
  }
  if (record.baseVersion !== undefined) return rejected('MISSING_RECORD');
  const areaId = record.areaId || ctx.areaId;
  if (!ctx.allowedAreaIds.includes(areaId)) return rejected('OUT_OF_AREA');
  const { reason, revisitOn } = await visitProblem(client, data, areaId);
  if (reason) return rejected(reason);

  const vaccinated = data.outcomes.filter(({ status }) => status === 'vaccinated').map(({ childId }) => childId);
  const outcomes = JSON.stringify(data.outcomes.map((outcome) => ({
    ...outcome, revisitOn: outcome.status === 'vaccinated' ? null : revisitOn,
  })));
  const { rows: [saved] } = await client.query(
    `INSERT INTO campaign_household_status (id, area_id, created_by, created_on_device, campaign_id,
                                           household_id, visited_on, children_under_5, children_vaccinated, status, outcomes)
     VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11) RETURNING server_seq, version`,
    [id, areaId, ctx.userId, record.createdOnDevice, data.campaignId, data.householdId, data.visitedOn,
      data.outcomes.length, vaccinated.length, householdStatus(data.outcomes, vaccinated.length), outcomes],
  );
  const serverSeq = Number(saved.server_seq);
  await writeAudit(client, {
    userId: ctx.userId, deviceId: ctx.deviceId, action: 'create', entityType: table, entityId: id,
    details: { areaId, serverSeq },
  });
  const projection = { id, areaId, campaignId: data.campaignId, visitedOn: data.visitedOn, serverSeq, outcomes, vaccinated };
  const actor = { ...ctx, createdOnDevice: record.createdOnDevice };
  await recordDoses(client, actor, projection);
  await recordRefusals(client, actor, projection);
  await recordRevisits(client, actor, projection);
  return { id, table, status: 'created', serverSeq, version: saved.version };
}

async function registryProblem(client, data, areaId) {
  const today = new Date(Date.now() + 5 * 60 * 60 * 1000).toISOString().slice(0, 10);
  if (data.dateOfBirth > today || data.deceasedOn > today) return 'INVALID_VALUE';
  let pregnancyId = data.pregnancyId;
  if (data.pregnancyOutcomeId) {
    const { rows: [outcome] } = await client.query(
      `SELECT area_id, pregnancy_id, outcome_type, outcome_on
       FROM pregnancy_outcomes WHERE id = $1 AND deleted_at IS NULL`, [data.pregnancyOutcomeId],
    );
    if (!outcome) return 'MISSING_PARENT';
    if (outcome.area_id !== areaId) return 'OUT_OF_AREA';
    if ((pregnancyId && pregnancyId !== outcome.pregnancy_id) || outcome.outcome_type !== 'live_birth'
        || data.dateOfBirth !== outcome.outcome_on) return 'INVALID_VALUE';
    pregnancyId = outcome.pregnancy_id;
  }
  if (pregnancyId) {
    const { rows: [pregnancy] } = await client.query(
      `SELECT p.area_id, w.area_id AS woman_area, w.household_id FROM pregnancies p
       JOIN women w ON w.id = p.woman_id AND w.deleted_at IS NULL WHERE p.id = $1 AND p.deleted_at IS NULL`,
      [pregnancyId],
    );
    if (!pregnancy) return 'MISSING_PARENT';
    if (pregnancy.area_id !== areaId || pregnancy.woman_area !== areaId) return 'OUT_OF_AREA';
    if (pregnancy.household_id !== data.householdId) return 'WRONG_HOUSEHOLD';
  }
  return null;
}

module.exports = { applyVisit, registryProblem };

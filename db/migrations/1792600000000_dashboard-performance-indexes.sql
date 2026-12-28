-- Up Migration

-- M10 FE-1 (roadmap Phase 3, performance): per-LHW lookups of the dashboard,
-- which had no index on the LHW who made the record.
CREATE INDEX households_lhw_synced_idx ON households (created_by, synced_at);
CREATE INDEX women_lhw_synced_idx ON women (created_by, synced_at);
CREATE INDEX visits_lhw_synced_idx ON visits (created_by, synced_at);
CREATE INDEX referrals_lhw_date_idx ON referrals (created_by, referred_at) WHERE deleted_at IS NULL;
CREATE INDEX anc_schedule_open_due_idx ON anc_schedule (created_by, due_on)
  WHERE deleted_at IS NULL AND completed_visit_id IS NULL;
-- M6 FE-4: maternal deaths marked for the supervisor to review.
CREATE INDEX pregnancy_outcomes_review_idx ON pregnancy_outcomes (area_id) WHERE needs_review AND deleted_at IS NULL;

-- Down Migration

DROP INDEX pregnancy_outcomes_review_idx;
DROP INDEX anc_schedule_open_due_idx;
DROP INDEX referrals_lhw_date_idx;
DROP INDEX visits_lhw_synced_idx;
DROP INDEX women_lhw_synced_idx;
DROP INDEX households_lhw_synced_idx;

-- Up Migration

-- New visits carry the per-child answers. Legacy household totals still pull
-- with a null outcomes value because they never had a complete child roster.
ALTER TABLE campaign_household_status
  ADD COLUMN outcomes jsonb CHECK (outcomes IS NULL OR jsonb_typeof(outcomes) = 'array');
ALTER TABLE campaign_household_status DROP CONSTRAINT campaign_household_status_status_check;
ALTER TABLE campaign_household_status ADD CONSTRAINT campaign_household_status_status_check
  CHECK (status IN ('all_vaccinated', 'partially_covered', 'refusal', 'not_available', 'no_eligible_child'));

-- Pre-Module-7 entries can keep their household-only attribution.
ALTER TABLE refusals ADD COLUMN child_id uuid REFERENCES children (id);
ALTER TABLE revisits ADD COLUMN child_id uuid REFERENCES children (id);
CREATE UNIQUE INDEX refusals_child_visit_key
  ON refusals (campaign_household_status_id, child_id) WHERE child_id IS NOT NULL AND deleted_at IS NULL;
CREATE UNIQUE INDEX revisits_child_visit_key
  ON revisits (campaign_household_status_id, child_id) WHERE child_id IS NOT NULL AND deleted_at IS NULL;
CREATE INDEX polio_revisits_child_idx ON revisits (child_id, scheduled_on) WHERE child_id IS NOT NULL AND deleted_at IS NULL;

-- Down Migration

DROP INDEX polio_revisits_child_idx;
DROP INDEX revisits_child_visit_key;
DROP INDEX refusals_child_visit_key;
ALTER TABLE revisits DROP COLUMN child_id;
ALTER TABLE refusals DROP COLUMN child_id;
ALTER TABLE campaign_household_status DROP CONSTRAINT campaign_household_status_status_check;
UPDATE campaign_household_status SET status = 'refusal' WHERE status = 'partially_covered';
UPDATE campaign_household_status SET status = 'all_vaccinated' WHERE status = 'no_eligible_child';
ALTER TABLE campaign_household_status ADD CONSTRAINT campaign_household_status_status_check
  CHECK (status IN ('all_vaccinated', 'refusal', 'not_available'));
ALTER TABLE campaign_household_status DROP COLUMN outcomes;

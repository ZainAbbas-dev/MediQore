-- Up Migration

ALTER TABLE refusals ADD COLUMN reason_text text;
ALTER TABLE refusals DROP CONSTRAINT refusals_reason_check;
ALTER TABLE refusals ADD CONSTRAINT refusals_reason_check CHECK (
  (reason IN ('religious_concern', 'misinformation', 'past_reaction') AND reason_text IS NULL)
  OR (reason = 'other' AND reason_text IS NOT NULL AND char_length(btrim(reason_text)) BETWEEN 1 AND 250)
);

-- Down Migration

-- PostgreSQL refuses this rollback when a saved Other reason would be lost.
ALTER TABLE refusals DROP CONSTRAINT refusals_reason_check;
ALTER TABLE refusals ADD CONSTRAINT refusals_reason_check
  CHECK (reason IN ('religious_concern', 'misinformation', 'past_reaction'));
ALTER TABLE refusals DROP COLUMN reason_text;

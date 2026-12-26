-- Up Migration

-- Module 4 (M4 FE-1, FE-4): the phone sends its risk results through sync.

-- The model needs age, both BP values, temperature and pulse. Without them, or
-- with a missing or damaged model file, only the danger-sign rules run (SRS
-- FR4.2, "AI assessment not available"): the three model columns are then all
-- empty, never a made-up result.
ALTER TABLE risk_assessments ALTER COLUMN model_level DROP NOT NULL;
ALTER TABLE risk_assessments ALTER COLUMN model_version DROP NOT NULL;
ALTER TABLE risk_assessments ALTER COLUMN input_set DROP NOT NULL;
ALTER TABLE risk_assessments ADD CONSTRAINT risk_assessments_model_all_or_nothing
  CHECK (num_nonnulls(model_level, model_version, input_set) IN (0, 3)
         AND (model_level IS NOT NULL OR model_probabilities IS NULL));

-- The six-feature model was trained on fasting glucose, so it may read only a
-- blood sugar recorded as fasting. NULL: not asked or not known.
ALTER TABLE visits ADD COLUMN blood_sugar_fasting boolean;
ALTER TABLE visits ADD CONSTRAINT visits_blood_sugar_fasting_check
  CHECK (blood_sugar_fasting IS NULL OR blood_sugar_value IS NOT NULL);

-- One row per flag of a result, so a resent flag cannot be stored twice.
CREATE UNIQUE INDEX risk_flags_one_per_assessment ON risk_flags (risk_assessment_id, flag_type, flag_key)
  WHERE deleted_at IS NULL AND risk_assessment_id IS NOT NULL;

-- Down Migration

DROP INDEX risk_flags_one_per_assessment;
ALTER TABLE visits DROP COLUMN blood_sugar_fasting;
-- Results without a model have no place in the earlier schema; the rollback
-- stops here if any exist, instead of inventing a model result for them.
ALTER TABLE risk_assessments DROP CONSTRAINT risk_assessments_model_all_or_nothing;
ALTER TABLE risk_assessments ALTER COLUMN input_set SET NOT NULL;
ALTER TABLE risk_assessments ALTER COLUMN model_version SET NOT NULL;
ALTER TABLE risk_assessments ALTER COLUMN model_level SET NOT NULL;

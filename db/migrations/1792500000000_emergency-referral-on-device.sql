-- Up Migration

-- Module 5: the phone sends its referrals, emergency alerts, every attempt and
-- "supervisor reached" through sync.

-- How an attempt was confirmed (M5 FE-4 d): automatic is the server's receipt or
-- the phone's SMS report; manual is the LHW tapping "SMS sent" or "Supervisor
-- reached". NULL: not confirmed, so the alert may not have been delivered.
ALTER TABLE alert_attempts ADD COLUMN confirmation text CHECK (confirmation IN ('automatic', 'manual'));
ALTER TABLE alert_attempts ADD CONSTRAINT alert_attempts_confirmed_was_sent
  CHECK (confirmation IS NULL OR status IN ('sent', 'delivered'));

-- The emergency screen closes only with a logged reason, shown to the
-- supervisor (M5 FE-4 a, SRS FR5.12). value_corrected: an edited value ended the
-- Emergency; false_alarm: the LHW chose it and the re-checked values agreed.
ALTER TABLE emergency_alerts ADD COLUMN closed_at timestamptz;
ALTER TABLE emergency_alerts ADD COLUMN close_reason text
  CHECK (close_reason IN ('referral_done', 'supervisor_reached', 'false_alarm', 'value_corrected'));
ALTER TABLE emergency_alerts ADD CONSTRAINT emergency_alerts_closed_with_reason
  CHECK ((closed_at IS NULL) = (close_reason IS NULL));

-- What happened at the hospital, in the LHW's words (M5 FE-3); outcome holds the choice.
ALTER TABLE referrals ADD COLUMN outcome_note text;

COMMENT ON COLUMN emergency_alerts.escalation_seconds IS 'Seconds from raising the alert to the first attempt (time-to-escalation)';
COMMENT ON COLUMN emergency_alerts.escalated_at IS 'When the time limit passed and the phone prompted for the secondary contact';

-- Down Migration

COMMENT ON COLUMN emergency_alerts.escalated_at IS NULL;
COMMENT ON COLUMN emergency_alerts.escalation_seconds IS NULL;
ALTER TABLE referrals DROP COLUMN outcome_note;
ALTER TABLE emergency_alerts DROP CONSTRAINT emergency_alerts_closed_with_reason;
ALTER TABLE emergency_alerts DROP COLUMN close_reason;
ALTER TABLE emergency_alerts DROP COLUMN closed_at;
ALTER TABLE alert_attempts DROP CONSTRAINT alert_attempts_confirmed_was_sent;
ALTER TABLE alert_attempts DROP COLUMN confirmation;

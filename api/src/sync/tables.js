const { isDeepStrictEqual } = require('node:util');
const Joi = require('joi');

const CLINICAL_RULES = require('../../../clinical-rules/clinical-rules.json');
const { finalLevel } = require('../../../clinical-rules/conditions');

const {
  visit_entry_checks: { vitals: VISIT_ENTRY_CHECKS, blood_sugar_conversion: { mg_dl_per_mmol_l: MG_DL_PER_MMOL_L } },
  gestational_age: GESTATION,
  pregnancy_outcomes: { stillbirth_min_gestational_weeks: STILLBIRTH_FROM_WEEKS },
} = CLINICAL_RULES;

// Tables that devices may push and pull through /sync, with the fields the
// device sends (camelCase) and the column each maps to. Only tables listed here
// can be synced, and their names are the only identifiers ever placed in SQL.
// Add a table here when its module is built, together with its tests.
//
// `duplicateOf` marks a table whose new records are checked for a likely
// duplicate (M3 FE-2): it names the columns that must match. A possible
// duplicate is stored and listed on the supervisor's Conflict Review page.
//
// `parent` names the record a row belongs to (a woman's household, a
// pregnancy's woman). The parent must already be on the server and in the same
// area, so the device pushes parents first. Pull order can still bring a child
// before its parent (an edited parent gets a higher server_seq), so devices
// must not require the parent when they apply a pulled row.
//
// `sameAs` names fields that must hold the parent's value too, for example a
// risk result's pregnancy, which is its visit's pregnancy.
//
// `links` are further references checked the same way when they are given: the
// visit that completed an ANC contact, the pregnancy of a health report.
//
// `phoneFields` marks a table that the server also writes (an alert's owner and
// status) while its phone keeps working on it. The two never write the same
// column, so an edit from the phone is never outdated: only these fields are
// taken from it.
//
// `audit` gives the audit row of a table its own action and details.
//
// Every listed table has the sync base columns (id, server_seq, version, area_id,
// created_by, created_on_device, synced_at, deleted_at); see docs/schema-v1.md.

const text = (max) => Joi.string().trim().max(max).empty('').allow(null).default(null);
const coordinate = (limit) => Joi.number().min(-limit).max(limit).precision(6).allow(null).default(null);
const reference = () => Joi.string().guid({ version: 'uuidv4' }).required();
const optionalReference = () => Joi.string().guid({ version: 'uuidv4' }).allow(null).default(null);
const count = () => Joi.number().integer().min(0).max(30).default(0);
const flag = () => Joi.boolean().default(false);

// A danger-sign checklist answer (M3 FE-1, M4 FE-4): yes or no; null means the
// question was not asked (visits recorded before the checklist existed).
const answer = () => Joi.boolean().allow(null).default(null);

const moment = () => Joi.date().iso();

// An ID from the Clinical Rules Table or the explanation lookup, for example raised_bp.
const key = () => Joi.string().pattern(/^[a-z0-9_.]{1,80}$/);
const probability = () => Joi.number().min(0).max(1).required();

// A vital sign in its stored unit. Its bounds are the "allowed" range in the
// Clinical Rules Table (clinical-rules/, P0-11), the same table the app reads, so
// a visit saved offline is never refused at sync. They only refuse impossible
// values; implausible ones (for example systolic BP outside 60-250) are
// confirmed in the app.
const vital = (field, decimals = 0) => {
  const [min, max] = VISIT_ENTRY_CHECKS[field].allowed;
  return (decimals ? Joi.number().precision(decimals) : Joi.number().integer()).min(min).max(max).allow(null).default(null);
};

// The allowed range is in mmol/L; a mg/dL reading is compared after converting it.
function sugarAllowed(value, unit) {
  const mmol = unit === 'mg_dl' ? value / MG_DL_PER_MMOL_L : value;
  const [min, max] = VISIT_ENTRY_CHECKS.bloodSugarMmolL.allowed;
  return mmol >= min && mmol <= max;
}

// A calendar date as YYYY-MM-DD (DATE columns are read back as the same text, see db/pool.js).
const calendarDate = () =>
  Joi.string()
    .pattern(/^\d{4}-\d{2}-\d{2}$/)
    .custom((value, helpers) => {
      const date = new Date(`${value}T00:00:00Z`);
      return !value.startsWith('0000') && !Number.isNaN(date.getTime()) && date.toISOString().startsWith(value)
        ? value : helpers.error('any.invalid');
    });

const childOutcome = Joi.object({
  childId: reference().lowercase(),
  status: Joi.string().valid('vaccinated', 'refused', 'not_available').required(),
  reason: Joi.when('status', {
    is: 'refused',
    then: Joi.string().valid('religious_concern', 'misinformation', 'past_reaction', 'other').required(),
    otherwise: Joi.valid(null).default(null),
  }),
  reasonText: Joi.when('reason', {
    is: 'other',
    then: Joi.string().trim().min(1).max(250).required(),
    otherwise: Joi.forbidden(),
  }),
});

// The values of a scanned or typed health report (M6 FE-2), by field name, and
// how each was entered: read clearly by OCR, read uncertainly and then checked,
// or typed by hand. The LHW has verified every one of them (LI-9).
const REPORT_VALUES = {
  haemoglobinGDl: vital('haemoglobinGDl', 1),
  systolicBpMmhg: vital('systolicBpMmhg'),
  diastolicBpMmhg: vital('diastolicBpMmhg'),
  bloodSugarValue: Joi.number().precision(1).positive().allow(null).default(null),
  temperatureC: vital('temperatureC', 1),
  weightKg: vital('weightKg', 2),
  urineProtein: Joi.string().valid('negative', 'trace', '1+', '2+', '3+', '4+').allow(null).default(null),
};

const DAY_MS = 24 * 60 * 60 * 1000;
const dayNumber = (date) => Date.parse(`${date}T00:00:00Z`) / DAY_MS;

// Gestational age in weeks on a date, from the estimated delivery date (M2 FE-1).
function weeksOn(edd, date) {
  return GESTATION.full_term_weeks - (dayNumber(edd) - dayNumber(date)) / 7;
}

// The estimated delivery date from the pregnancy month only: the month's
// midpoint, as the Clinical Rules Table describes (gestational_age).
function eddFromMonth(registeredOn, month) {
  const weeks = (month - 0.5) * GESTATION.weeks_per_month;
  const days = Math.round((GESTATION.full_term_weeks - weeks) * 7);
  return new Date((dayNumber(registeredOn) + days) * DAY_MS).toISOString().slice(0, 10);
}

const TABLES = {
  // M2 FE-3: household with GPS. The first table synced end to end (P0-6).
  households: {
    fields: {
      householdNumber: { column: 'household_number', schema: text(50) },
      address: { column: 'address', schema: text(500) },
      village: { column: 'village', schema: text(200) },
      latitude: { column: 'latitude', type: 'number', schema: coordinate(90) },
      longitude: { column: 'longitude', type: 'number', schema: coordinate(180) },
    },
    check(data) {
      return (data.latitude === null) === (data.longitude === null)
        ? null
        : 'latitude and longitude must be given together';
    },
  },

  // M2 FE-1: registered woman. The patient ID is [LHW code]-[activation
  // number]-[sequence] made on the phone, so it is unique without a connection.
  // The same name and husband's name in the same household is a possible
  // duplicate (M3 FE-2).
  women: {
    parent: { field: 'householdId', table: 'households' },
    duplicateOf: { sameColumns: ['household_id'], sameText: ['name', 'husband_name'] },
    fields: {
      householdId: { column: 'household_id', schema: reference() },
      patientCode: {
        column: 'patient_code',
        schema: Joi.string().trim().max(40).pattern(/^[A-Za-z0-9-]+$/).required(),
      },
      name: { column: 'name', schema: Joi.string().trim().min(1).max(200).required() },
      age: { column: 'age', type: 'number', schema: Joi.number().integer().min(10).max(60).allow(null).default(null) },
      husbandName: { column: 'husband_name', schema: text(200) },
      contactNumber: { column: 'contact_number', schema: text(20).pattern(/^[0-9+\- ]+$/) },
    },
  },

  // M2 FE-1: the pregnancy file. A woman can have several pregnancies over
  // time, but only one active at a time (a unique index in the database).
  pregnancies: {
    parent: { field: 'womanId', table: 'women' },
    fields: {
      womanId: { column: 'woman_id', schema: reference() },
      registeredOn: { column: 'registered_on', schema: calendarDate().required() },
      pregnancyMonthAtRegistration: {
        column: 'pregnancy_month_at_registration',
        type: 'number',
        schema: Joi.number().integer().min(1).max(10).required(),
      },
      status: { column: 'status', schema: Joi.string().valid('active', 'closed').default('active') },
      closedOn: { column: 'closed_on', schema: calendarDate().allow(null).default(null) },
      // Estimated delivery date from the LMP date, a known EDD or the month (M2 FE-1).
      lmpDate: { column: 'lmp_date', schema: calendarDate().allow(null).default(null) },
      reportedEdd: { column: 'reported_edd', schema: calendarDate().allow(null).default(null) },
      estimatedDeliveryDate: { column: 'estimated_delivery_date', schema: calendarDate().allow(null).default(null) },
      eddBasis: { column: 'edd_basis', schema: Joi.string().valid('lmp', 'edd', 'month').allow(null).default(null) },
    },
    check(data) {
      if (data.closedOn !== null && data.status !== 'closed') return 'closedOn is only for a closed pregnancy';
      // An app from before 22 Oct 2026 sends no date: estimate it from the month as the app does now.
      if (data.estimatedDeliveryDate === null && data.eddBasis === null && data.lmpDate === null && data.reportedEdd === null) {
        Object.assign(data, { eddBasis: 'month', estimatedDeliveryDate: eddFromMonth(data.registeredOn, data.pregnancyMonthAtRegistration) });
      }
      if (data.estimatedDeliveryDate === null || data.eddBasis === null) return 'estimatedDeliveryDate and eddBasis go together';
      if ((data.eddBasis === 'lmp') !== (data.lmpDate !== null)) return 'lmpDate is given exactly when eddBasis is lmp';
      if ((data.eddBasis === 'edd') !== (data.reportedEdd !== null)) return 'reportedEdd is given exactly when eddBasis is edd';
      const [lo, hi] = GESTATION.registration_weeks;
      const weeks = weeksOn(data.estimatedDeliveryDate, data.registeredOn);
      return weeks < lo || weeks > hi ? `gestational age at registration must be ${lo}-${hi} weeks` : null;
    },
  },

  // M2 FE-2: obstetric history at registration, the baseline risk profile.
  obstetric_history: {
    parent: { field: 'womanId', table: 'women' },
    fields: {
      womanId: { column: 'woman_id', schema: reference() },
      previousPregnancies: { column: 'previous_pregnancies', type: 'number', schema: count() },
      previousCSections: { column: 'previous_c_sections', type: 'number', schema: count() },
      stillbirths: { column: 'stillbirths', type: 'number', schema: count() },
      knownConditions: { column: 'known_conditions', schema: text(1000) },
    },
    check(data) {
      if (data.previousCSections > data.previousPregnancies) return 'previousCSections cannot exceed previousPregnancies';
      if (data.stillbirths > data.previousPregnancies) return 'stillbirths cannot exceed previousPregnancies';
      return null;
    },
  },

  // M3 FE-1: one home visit with its vitals and symptoms. Units are in the
  // names and never converted in storage; blood sugar keeps the unit it was
  // recorded in.
  visits: {
    parent: { field: 'pregnancyId', table: 'pregnancies' },
    fields: {
      pregnancyId: { column: 'pregnancy_id', schema: reference() },
      visitedAt: { column: 'visited_at', type: 'timestamp', schema: Joi.date().iso().required() },
      systolicBpMmhg: { column: 'systolic_bp_mmhg', type: 'number', schema: vital('systolicBpMmhg') },
      diastolicBpMmhg: { column: 'diastolic_bp_mmhg', type: 'number', schema: vital('diastolicBpMmhg') },
      weightKg: { column: 'weight_kg', type: 'number', schema: vital('weightKg', 2) },
      temperatureC: { column: 'temperature_c', type: 'number', schema: vital('temperatureC', 1) },
      // Pulse is required (M3 FE-1): read from the BP device or counted for 30 seconds.
      pulseBpm: { column: 'pulse_bpm', type: 'number', schema: vital('pulseBpm').invalid(null).required() },
      // Optional blood sugar with its value in the unit it was recorded in, the
      // date it was measured and its source (M3 FE-1, M4 FE-1).
      bloodSugarValue: {
        column: 'blood_sugar_value',
        type: 'number',
        schema: Joi.number().precision(1).positive().allow(null).default(null),
      },
      bloodSugarUnit: {
        column: 'blood_sugar_unit',
        schema: Joi.string().valid('mmol_l', 'mg_dl').allow(null).default(null),
      },
      bloodSugarMeasuredOn: { column: 'blood_sugar_measured_on', schema: calendarDate().allow(null).default(null) },
      bloodSugarSource: {
        column: 'blood_sugar_source',
        schema: Joi.string().valid('glucometer', 'lab_report').allow(null).default(null),
      },
      // Whether the reading was taken fasting; null when not asked or not known.
      // The six-feature model reads fasting readings only (M4 FE-1).
      bloodSugarFasting: { column: 'blood_sugar_fasting', addedLater: true, schema: answer() },
      fetalMovement: {
        column: 'fetal_movement',
        schema: Joi.string().valid('normal', 'reduced', 'absent').allow(null).default(null),
      },
      swelling: { column: 'swelling', schema: flag() },
      bleeding: { column: 'bleeding', schema: flag() },
      fever: { column: 'fever', schema: flag() },
      anaemiaSigns: { column: 'anaemia_signs', schema: Joi.string().valid('none', 'present', 'severe').default('none') },
      urineSymptoms: { column: 'urine_symptoms', schema: flag() },
      convulsions: { column: 'convulsions', schema: answer() },
      severeHeadache: { column: 'severe_headache', schema: answer() },
      blurredVision: { column: 'blurred_vision', schema: answer() },
      severeAbdominalPain: { column: 'severe_abdominal_pain', schema: answer() },
      fastBreathing: { column: 'fast_breathing', schema: answer() },
      feverWithWeakness: { column: 'fever_with_weakness', schema: answer() },
    },
    check(data) {
      const details = [data.bloodSugarUnit, data.bloodSugarMeasuredOn, data.bloodSugarSource];
      if (data.bloodSugarValue === null) {
        return [...details, data.bloodSugarFasting].every((d) => d === null) ? null : 'blood sugar details need a blood sugar value';
      }
      if (!details.every((d) => d !== null)) return 'a blood sugar value needs its unit, date and source';
      return sugarAllowed(data.bloodSugarValue, data.bloodSugarUnit) ? null : 'blood sugar is outside the allowed range';
    },
  },

  // M4 FE-1, FE-2, FE-4: the risk result the phone worked out for a visit, with
  // everything needed to trace it: input set, model version and rules version.
  // The model fields are all null when only the danger-sign rules could run.
  risk_assessments: {
    parent: { field: 'visitId', table: 'visits', sameAs: { pregnancyId: 'pregnancy_id' } },
    fields: {
      visitId: { column: 'visit_id', schema: reference() },
      pregnancyId: { column: 'pregnancy_id', schema: reference() },
      modelLevel: { column: 'model_level', schema: Joi.string().valid('low', 'mid', 'high').allow(null).default(null) },
      modelProbabilities: {
        column: 'model_probabilities',
        type: 'json',
        schema: Joi.object({ low: probability(), mid: probability(), high: probability() }).allow(null).default(null),
      },
      modelVersion: { column: 'model_version', schema: Joi.string().trim().max(60).allow(null).default(null) },
      inputSet: {
        column: 'input_set',
        schema: Joi.string().valid('five_feature', 'six_feature').allow(null).default(null),
      },
      ruleResult: { column: 'rule_result', schema: Joi.string().valid('none', 'yellow', 'emergency').required() },
      triggeredRules: { column: 'triggered_rules', type: 'json', schema: Joi.array().items(key()).unique().max(50).required() },
      rulesVersion: { column: 'rules_version', schema: Joi.string().trim().max(40).required() },
      finalLevel: { column: 'final_level', schema: Joi.string().valid('green', 'yellow', 'red').required() },
      isEmergency: { column: 'is_emergency', schema: Joi.boolean().required() },
      explanationKey: { column: 'explanation_key', schema: key().allow(null).default(null) },
    },
    check(data) {
      const model = [data.modelLevel, data.modelVersion, data.inputSet];
      if (!model.every((value) => value === null) && !model.every((value) => value !== null)) {
        return 'modelLevel, modelVersion and inputSet go together';
      }
      if (data.modelLevel === null && data.modelProbabilities !== null) return 'modelProbabilities need a model result';
      if ((data.ruleResult === 'none') !== (data.triggeredRules.length === 0)) return 'triggeredRules must match ruleResult';
      if (data.isEmergency !== (data.ruleResult === 'emergency')) return 'only a danger-sign rule makes an Emergency';
      // The higher of the model and the rules is final; without a model the rules decide alone.
      const expected = finalLevel(CLINICAL_RULES, data.modelLevel ?? 'low', data.ruleResult);
      return data.finalLevel === expected ? null : 'finalLevel must be the higher of the model and rule results';
    },
  },

  // M4 FE-4, M2 FE-2: the flags shown beside a result. They never change its colour.
  risk_flags: {
    parent: { field: 'riskAssessmentId', table: 'risk_assessments', sameAs: { visitId: 'visit_id', pregnancyId: 'pregnancy_id' } },
    links: [{ field: 'healthDocumentId', table: 'health_documents', sameAs: { pregnancyId: 'pregnancy_id' } }],
    check(data) {
      if ((data.riskAssessmentId === null) === (data.healthDocumentId === null)) {
        return 'a flag belongs to a risk result or to a health document';
      }
      if ((data.riskAssessmentId === null) !== (data.visitId === null)) return 'visitId is given exactly with riskAssessmentId';
      return data.healthDocumentId !== null && data.flagType !== 'anaemia' ? 'a health document gives an anaemia flag only' : null;
    },
    fields: {
      riskAssessmentId: { column: 'risk_assessment_id', schema: optionalReference() },
      visitId: { column: 'visit_id', schema: optionalReference() },
      // The verified haemoglobin value behind an anaemia flag (M6 FE-2).
      healthDocumentId: { column: 'health_document_id', addedLater: true, schema: optionalReference() },
      pregnancyId: { column: 'pregnancy_id', schema: reference() },
      flagType: { column: 'flag_type', schema: Joi.string().valid('obstetric', 'anaemia', 'swelling').required() },
      flagKey: { column: 'flag_key', schema: key().required() },
      rulesVersion: { column: 'rules_version', schema: Joi.string().trim().max(40).required() },
    },
  },

  // M5 FE-1, FE-3: the one-tap referral of a Red result, and later its outcome.
  referrals: {
    parent: { field: 'riskAssessmentId', table: 'risk_assessments', sameAs: { visitId: 'visit_id', pregnancyId: 'pregnancy_id' } },
    audit: (data) => ({ action: 'referral', details: { attended: data.attended, outcome: data.outcome } }),
    fields: {
      pregnancyId: { column: 'pregnancy_id', schema: reference() },
      visitId: { column: 'visit_id', schema: reference() },
      riskAssessmentId: { column: 'risk_assessment_id', schema: reference() },
      // Null when the phone has no registered facility for the area.
      hospitalId: { column: 'hospital_id', schema: Joi.string().guid().allow(null).default(null) },
      // IDs of the danger-sign rules, model phrase and flags behind the result.
      riskFactors: { column: 'risk_factors', type: 'json', schema: Joi.array().items(key()).unique().max(50).required() },
      referredAt: { column: 'referred_at', type: 'timestamp', schema: moment().required() },
      followUpDueOn: { column: 'follow_up_due_on', schema: calendarDate().allow(null).default(null) },
      attended: { column: 'attended', schema: answer() },
      outcome: {
        column: 'outcome',
        schema: Joi.string().valid('treated_sent_home', 'admitted', 'referred_onward', 'other').allow(null).default(null),
      },
      outcomeNote: { column: 'outcome_note', schema: text(500) },
      outcomeRecordedAt: { column: 'outcome_recorded_at', type: 'timestamp', schema: moment().allow(null).default(null) },
    },
    check(data) {
      if ((data.attended === null) !== (data.outcomeRecordedAt === null)) return 'attended and outcomeRecordedAt go together';
      if ((data.attended === true) !== (data.outcome !== null)) return 'outcome is given exactly when she attended';
      if (data.attended === null && data.outcomeNote !== null) return 'outcomeNote needs an outcome';
      return null;
    },
  },

  // M5 FE-2, FE-4, FE-5: one alert per rule-based Emergency, made with the
  // visit on the phone, whether or not anything is sent.
  emergency_alerts: {
    parent: { field: 'riskAssessmentId', table: 'risk_assessments', sameAs: { visitId: 'visit_id', pregnancyId: 'pregnancy_id' } },
    phoneFields: ['escalationSeconds', 'escalationPromptedAt', 'closedAt', 'closeReason'],
    audit: (data) => ({ action: 'alert', details: { closeReason: data.closeReason, escalationSeconds: data.escalationSeconds } }),
    fields: {
      pregnancyId: { column: 'pregnancy_id', schema: reference() },
      visitId: { column: 'visit_id', schema: reference() },
      riskAssessmentId: { column: 'risk_assessment_id', schema: reference() },
      visitRecordedAt: { column: 'visit_recorded_at', type: 'timestamp', schema: moment().required() },
      raisedAt: { column: 'raised_at', type: 'timestamp', schema: moment().required() },
      escalationSeconds: {
        column: 'escalation_seconds', type: 'number', schema: Joi.number().integer().min(0).max(2147483647).allow(null).default(null),
      },
      escalationPromptedAt: { column: 'escalated_at', type: 'timestamp', schema: moment().allow(null).default(null) },
      closedAt: { column: 'closed_at', type: 'timestamp', schema: moment().allow(null).default(null) },
      closeReason: {
        column: 'close_reason',
        schema: Joi.string().valid('referral_done', 'supervisor_reached', 'false_alarm', 'value_corrected').allow(null).default(null),
      },
    },
    check(data) {
      return (data.closedAt === null) === (data.closeReason === null) ? null : 'an alert closes only with a reason';
    },
  },

  // M5 FE-2, FE-4 d: every attempt on each option, with its delivery status.
  alert_attempts: {
    parent: { field: 'alertId', table: 'emergency_alerts' },
    audit: ({ alertId, channel, recipient, status, confirmation, attemptedAt }) =>
      ({ action: 'alert', details: { alertId, channel, recipient, status, confirmation, attemptedAt } }),
    fields: {
      alertId: { column: 'alert_id', schema: reference() },
      channel: { column: 'channel', schema: Joi.string().valid('internet', 'sms', 'call').required() },
      recipient: { column: 'recipient', schema: Joi.string().valid('supervisor', 'secondary').required() },
      status: { column: 'status', schema: Joi.string().valid('sent', 'delivered', 'failed', 'not_available').required() },
      confirmation: { column: 'confirmation', schema: Joi.string().valid('automatic', 'manual').allow(null).default(null) },
      attemptedAt: { column: 'attempted_at', type: 'timestamp', schema: moment().required() },
    },
    check(data) {
      if (data.confirmation !== null && !['sent', 'delivered'].includes(data.status)) return 'only a sent attempt can be confirmed';
      return data.channel === 'internet' && data.recipient !== 'supervisor' ? 'the internet option reaches the supervisor only' : null;
    },
  },

  // M5 FE-5: "supervisor reached" from the phone; the portal's acknowledgements
  // come back by pull with method dashboard.
  alert_acknowledgements: {
    parent: { field: 'alertId', table: 'emergency_alerts' },
    audit: ({ alertId, method }) => ({ action: 'alert', details: { alertId, method, event: 'acknowledged' } }),
    fields: {
      alertId: { column: 'alert_id', schema: reference() },
      method: { column: 'method', schema: Joi.string().valid('supervisor_reached').required() },
      acknowledgedAt: { column: 'acknowledged_at', type: 'timestamp', schema: moment().required() },
    },
  },

  // M6 FE-1: the ANC contacts of a pregnancy, made on the phone from the
  // Clinical Rules Table, and the visit that completed each.
  anc_schedule: {
    parent: { field: 'pregnancyId', table: 'pregnancies' },
    links: [{ field: 'completedVisitId', table: 'visits', sameAs: { pregnancyId: 'pregnancy_id' } }],
    fields: {
      pregnancyId: { column: 'pregnancy_id', schema: reference() },
      visitNumber: { column: 'visit_number', type: 'number', schema: Joi.number().integer().min(1).max(50).required() },
      dueOn: { column: 'due_on', schema: calendarDate().required() },
      completedVisitId: { column: 'completed_visit_id', schema: optionalReference() },
    },
  },

  // M6 FE-1: TT doses given and pending.
  tt_doses: {
    parent: { field: 'pregnancyId', table: 'pregnancies' },
    fields: {
      pregnancyId: { column: 'pregnancy_id', schema: reference() },
      doseNumber: { column: 'dose_number', type: 'number', schema: Joi.number().integer().min(1).max(10).required() },
      dueOn: { column: 'due_on', schema: calendarDate().allow(null).default(null) },
      givenOn: { column: 'given_on', schema: calendarDate().allow(null).default(null) },
    },
    check: (data) => (data.dueOn === null && data.givenOn === null ? 'a dose needs its due date or the date it was given' : null),
  },

  // M6 FE-1: one check of whether she takes the supplement every day.
  supplement_logs: {
    parent: { field: 'pregnancyId', table: 'pregnancies' },
    fields: {
      pregnancyId: { column: 'pregnancy_id', schema: reference() },
      supplement: { column: 'supplement', schema: Joi.string().valid('iron', 'folic_acid').required() },
      logDate: { column: 'log_date', schema: calendarDate().required() },
      taken: { column: 'taken', schema: Joi.boolean().required() },
    },
  },

  // M6 FE-2: the verified values of a health report. The image follows on its
  // own route after the data (routes/sync.routes.js) and fills image_path.
  health_documents: {
    parent: { field: 'womanId', table: 'women' },
    links: [{ field: 'pregnancyId', table: 'pregnancies', sameAs: { womanId: 'woman_id' } }],
    fields: {
      womanId: { column: 'woman_id', schema: reference() },
      pregnancyId: { column: 'pregnancy_id', schema: optionalReference() },
      capturedAt: { column: 'captured_at', type: 'timestamp', schema: moment().required() },
      extractedValues: {
        column: 'extracted_values',
        type: 'json',
        schema: Joi.object({
          measuredOn: calendarDate().required(),
          ...REPORT_VALUES,
          bloodSugarUnit: Joi.string().valid('mmol_l', 'mg_dl').allow(null).default(null),
        }).required(),
      },
      confidence: {
        column: 'confidence',
        type: 'json',
        schema: Joi.object(Object.fromEntries(Object.keys(REPORT_VALUES)
          .map((name) => [name, Joi.string().valid('high', 'uncertain', 'typed')]))).required(),
      },
      verifiedAt: { column: 'verified_at', type: 'timestamp', schema: moment().required() },
      verifiedHbGDl: { column: 'verified_hb_g_dl', type: 'number', schema: vital('haemoglobinGDl', 1) },
      hbMeasuredOn: { column: 'hb_measured_on', schema: calendarDate().allow(null).default(null) },
    },
    check(data) {
      const values = data.extractedValues;
      const given = Object.keys(REPORT_VALUES).filter((name) => values[name] !== null);
      if (!given.length) return 'a health document needs at least one verified value';
      if (!isDeepStrictEqual(given.toSorted(), Object.keys(data.confidence).toSorted())) return 'confidence must cover exactly the given values';
      if ((values.systolicBpMmhg === null) !== (values.diastolicBpMmhg === null)) return 'systolic and diastolic BP go together';
      if ((values.bloodSugarValue === null) !== (values.bloodSugarUnit === null)) return 'a blood sugar value needs its unit';
      if (values.bloodSugarValue !== null && !sugarAllowed(values.bloodSugarValue, values.bloodSugarUnit)) {
        return 'blood sugar is outside the allowed range';
      }
      if (data.verifiedHbGDl !== values.haemoglobinGDl) return 'verifiedHbGDl must be the verified haemoglobin value';
      return data.hbMeasuredOn === (data.verifiedHbGDl === null ? null : values.measuredOn) ? null
        : 'hbMeasuredOn is the report date of a haemoglobin value';
    },
  },

  // M6 FE-4: how a pregnancy ended. The phone closes the pregnancy in the same save.
  pregnancy_outcomes: {
    parent: { field: 'pregnancyId', table: 'pregnancies' },
    fields: {
      pregnancyId: { column: 'pregnancy_id', schema: reference() },
      outcomeType: {
        column: 'outcome_type',
        schema: Joi.string()
          .valid('live_birth', 'stillbirth', 'miscarriage', 'maternal_death', 'moved_out', 'lost_to_follow_up').required(),
      },
      outcomeOn: { column: 'outcome_on', schema: calendarDate().required() },
      place: { column: 'place', schema: Joi.string().valid('home', 'health_facility', 'other').allow(null).default(null) },
      gestationalAgeWeeks: {
        column: 'gestational_age_weeks', type: 'number', schema: Joi.number().integer().min(1).max(45).allow(null).default(null),
      },
      needsReview: { column: 'needs_review', schema: Joi.boolean().required() },
      rulesVersion: { column: 'rules_version', schema: Joi.string().trim().max(40).required() },
    },
    check(data) {
      const type = data.outcomeType;
      if (data.needsReview !== (type === 'maternal_death')) return 'needsReview marks a maternal death';
      const moved = ['moved_out', 'lost_to_follow_up'].includes(type);
      if (moved !== (data.place === null)) return 'place is given exactly when the pregnancy ended';
      if (!['stillbirth', 'miscarriage'].includes(type)) return null;
      if (data.gestationalAgeWeeks === null) return 'a stillbirth or miscarriage needs the gestational age';
      // An outcome classified with another version of the table keeps that version's boundary.
      const expected = data.gestationalAgeWeeks >= STILLBIRTH_FROM_WEEKS ? 'stillbirth' : 'miscarriage';
      return data.rulesVersion !== CLINICAL_RULES.version || type === expected ? null : 'outcomeType does not match the gestational age';
    },
  },

  children: {
    parent: { field: 'householdId', table: 'households' },
    fields: {
      householdId: { column: 'household_id', schema: reference() },
      pregnancyId: { column: 'pregnancy_id', schema: Joi.string().guid().allow(null).default(null) },
      pregnancyOutcomeId: { column: 'pregnancy_outcome_id', schema: Joi.string().guid().allow(null).default(null) },
      name: { column: 'name', schema: Joi.string().trim().max(200).required() },
      dateOfBirth: { column: 'date_of_birth', schema: calendarDate().required() },
      sex: { column: 'sex', schema: Joi.string().valid('female', 'male').required() },
      caregiverName: { column: 'caregiver_name', schema: text(200) },
      birthWeightKg: { column: 'birth_weight_kg', type: 'number', schema: Joi.number().precision(2).positive().max(99.99).allow(null).default(null) },
      source: { column: 'source', schema: Joi.string().valid('manual', 'outcome').default('manual') },
      status: { column: 'status', schema: Joi.string().valid('active', 'deceased').default('active') },
      deceasedOn: { column: 'deceased_on', schema: calendarDate().allow(null).default(null) },
    },
    check(data) {
      if ((data.source === 'outcome') !== (data.pregnancyOutcomeId !== null)) return 'pregnancyOutcomeId is required for an outcome child';
      if ((data.status === 'deceased') !== (data.deceasedOn !== null)) return 'deceasedOn is required for a deceased child';
      if (data.deceasedOn && data.deceasedOn < data.dateOfBirth) return 'deceasedOn cannot precede dateOfBirth';
      return null;
    },
  },

  campaign_household_status: {
    fields: {
      campaignId: { column: 'campaign_id', schema: reference() },
      householdId: { column: 'household_id', schema: reference() },
      visitedOn: { column: 'visited_on', schema: calendarDate().required() },
      outcomes: { column: 'outcomes', schema: Joi.array().items(childOutcome).unique('childId').max(32767).required() },
      vaccineType: { column: 'vaccine_type' },
      status: { column: 'status' },
      childrenUnder5: { column: 'children_under_5', type: 'number' },
      childrenVaccinated: { column: 'children_vaccinated', type: 'number' },
    },
    check(data) {
      // Stable child order and field order make an equivalent retry idempotent.
      data.outcomes = data.outcomes.map(({ childId, status, reason, reasonText }) => ({ childId, status, reason, reasonText }))
        .sort((a, b) => a.childId.localeCompare(b.childId));
      return null;
    },
  },

  campaign_child_doses: {
    pullOnly: true,
    fields: {
      campaignId: { column: 'campaign_id' },
      campaignHouseholdStatusId: { column: 'campaign_household_status_id' },
      childId: { column: 'child_id' },
      vaccineType: { column: 'vaccine_type' },
      givenOn: { column: 'given_on' },
    },
  },

  // Module 7 reads recorded routine OPV without accepting routine dose writes.
  immunisations: {
    pullOnly: true,
    fields: {
      childId: { column: 'child_id' },
      antigen: { column: 'antigen' },
      doseNumber: { column: 'dose_number', type: 'number' },
      givenOn: { column: 'given_on' },
      scheduleVersion: { column: 'schedule_version' },
    },
  },
};

// Joi schema for the `data` object of one table.
function dataSchema(def) {
  const keys = Object.fromEntries(Object.entries(def.fields).filter(([, field]) => field.schema)
    .map(([name, field]) => [name, field.schema]));
  return Joi.object(keys).custom((value, helpers) => {
    const problem = def.check ? def.check(value) : null;
    return problem ? helpers.message(problem) : value;
  });
}

// A value as it is stored, so a resent record can be compared with the database row.
function normalise(field, value) {
  if (value === null || value === undefined) return null;
  if (field.type === 'number') return Number(value);
  if (field.type === 'timestamp') return new Date(value).toISOString();
  return value;
}

// A value as the database driver takes it: JSON columns as text, because the
// driver would send a JavaScript array as a PostgreSQL array.
function toColumn(field, value) {
  return field.type === 'json' && value !== null && value !== undefined ? JSON.stringify(value) : value;
}

module.exports = { TABLES, dataSchema, normalise, toColumn, eddFromMonth, weeksOn };

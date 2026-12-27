const db = require('../db/pool');
const AppError = require('../utils/app-error');
const CLINICAL_RULES = require('../../../clinical-rules/clinical-rules.json');
const { anaemiaLevel, trend, treatmentCompliance } = require('../../../clinical-rules/conditions');
const { weeksOn } = require('../sync/tables');
const { writeAudit } = require('./audit.service');
const { lhwAreaId } = require('./scope.service');
const { requireActivatedDevice } = require('./sync.service');
const { renderPdf } = require('./reports-render.service');
const { progressReportHtml } = require('./progress-report.html');

const PAKISTAN_OFFSET_MS = 5 * 60 * 60 * 1000;
const dayOf = (moment) => new Date(moment.getTime() + PAKISTAN_OFFSET_MS).toISOString().slice(0, 10);
const number = (value) => (value === null ? null : Number(value));
const share = (part, whole) => (whole ? Math.round((part / whole) * 100) : null);

// The vitals of the report's graphs, by their field in the Clinical Rules Table.
const VITALS = {
  systolicBpMmhg: 'systolic_bp_mmhg', diastolicBpMmhg: 'diastolic_bp_mmhg', pulseBpm: 'pulse_bpm',
  temperatureC: 'temperature_c', weightKg: 'weight_kg',
};

// Everything the report shows, read from what the phone has synced (M6 FE-3).
async function reportData(client, areaId, pregnancyId) {
  const { rows: [file] } = await client.query(
    `SELECT p.id, p.registered_on, p.estimated_delivery_date, p.status, p.closed_on,
            w.name, w.patient_code, w.age, w.husband_name, h.village, a.name AS area_name,
            o.outcome_type, o.outcome_on, o.place
     FROM pregnancies p JOIN women w ON w.id = p.woman_id AND w.deleted_at IS NULL
     JOIN households h ON h.id = w.household_id JOIN areas a ON a.id = p.area_id
     LEFT JOIN pregnancy_outcomes o ON o.pregnancy_id = p.id AND o.deleted_at IS NULL
     WHERE p.id = $1 AND p.area_id = $2 AND p.deleted_at IS NULL`,
    [pregnancyId, areaId],
  );
  if (!file) throw new AppError(404, 'NOT_FOUND', 'No pregnancy with this ID in your area');
  const list = async (sql) => (await client.query(sql, [pregnancyId])).rows;

  // The order of the server numbers, never of the phone's clock (LI-7).
  const visits = await list(
    `SELECT v.*, r.final_level, r.is_emergency FROM visits v
     LEFT JOIN risk_assessments r ON r.visit_id = v.id AND r.deleted_at IS NULL
     WHERE v.pregnancy_id = $1 AND v.deleted_at IS NULL ORDER BY v.server_seq`,
  );
  const contacts = await list(
    `SELECT s.visit_number, s.due_on, v.visited_at FROM anc_schedule s
     LEFT JOIN visits v ON v.id = s.completed_visit_id AND v.deleted_at IS NULL
     WHERE s.pregnancy_id = $1 AND s.deleted_at IS NULL ORDER BY s.visit_number`,
  );
  const doses = await list(
    `SELECT dose_number, due_on, given_on FROM tt_doses
     WHERE pregnancy_id = $1 AND deleted_at IS NULL ORDER BY dose_number`,
  );
  const [supplements] = await list(
    `SELECT count(*) FILTER (WHERE supplement = 'iron')::int AS iron,
            count(*) FILTER (WHERE supplement = 'iron' AND taken)::int AS iron_taken,
            count(*) FILTER (WHERE supplement = 'folic_acid')::int AS folic,
            count(*) FILTER (WHERE supplement = 'folic_acid' AND taken)::int AS folic_taken
     FROM supplement_logs WHERE pregnancy_id = $1 AND deleted_at IS NULL`,
  );
  const documents = await list(
    `SELECT extracted_values, verified_hb_g_dl, hb_measured_on FROM health_documents
     WHERE pregnancy_id = $1 AND deleted_at IS NULL AND verified_at IS NOT NULL ORDER BY server_seq`,
  );
  const notes = await list(
    `SELECT f.referred_at, f.attended, f.outcome, f.outcome_note, f.outcome_recorded_at, h.name AS hospital
     FROM referrals f LEFT JOIN hospitals h ON h.id = f.hospital_id
     WHERE f.pregnancy_id = $1 AND f.deleted_at IS NULL ORDER BY f.server_seq`,
  );

  const today = dayOf(new Date());
  const anc = contacts.map((contact) => ({
    week: Math.round(weeksOn(file.estimated_delivery_date, contact.due_on)),
    dueOn: contact.due_on,
    completedOn: contact.visited_at && dayOf(contact.visited_at),
    state: contact.visited_at ? 'completed' : contact.due_on < today ? 'missed' : 'upcoming',
  }));
  const past = anc.filter(({ state }) => state !== 'upcoming');
  const compliance = {
    iron: share(supplements.iron_taken, supplements.iron),
    folic_acid: share(supplements.folic_taken, supplements.folic),
    anc_attendance: share(past.filter(({ state }) => state === 'completed').length, past.length),
  };
  const haemoglobin = documents.filter((document) => document.verified_hb_g_dl !== null).at(-1);

  return {
    today,
    rulesVersion: CLINICAL_RULES.version,
    rulesPending: CLINICAL_RULES.status === 'pending clinical review',
    woman: {
      name: file.name, patientCode: file.patient_code, age: file.age, husbandName: file.husband_name,
      village: file.village, areaName: file.area_name,
    },
    pregnancy: {
      registeredOn: file.registered_on, estimatedDeliveryDate: file.estimated_delivery_date, status: file.status,
      weeks: Math.floor(weeksOn(file.estimated_delivery_date, file.closed_on ?? today)),
      outcome: file.outcome_type && { type: file.outcome_type, on: file.outcome_on, place: file.place },
    },
    visits: visits.map((visit) => ({
      on: dayOf(visit.visited_at),
      ...Object.fromEntries(Object.entries(VITALS).map(([name, column]) => [name, number(visit[column])])),
      bloodSugar: visit.blood_sugar_value === null ? null
        : { value: number(visit.blood_sugar_value), unit: visit.blood_sugar_unit },
      level: visit.final_level,
      isEmergency: visit.is_emergency ?? false,
    })),
    trends: Object.fromEntries(Object.keys(VITALS).map((name) => [name, {
      ...trend(CLINICAL_RULES, name, visits.map((visit) => number(visit[VITALS[name]]))),
      threshold: CLINICAL_RULES.trend_monitoring.vitals[name]?.threshold ?? null,
    }])),
    anc,
    doses: doses.map((dose) => ({ number: dose.dose_number, dueOn: dose.due_on, givenOn: dose.given_on })),
    compliance: { ...compliance, treatment: treatmentCompliance(CLINICAL_RULES, compliance) },
    haemoglobin: haemoglobin && {
      value: number(haemoglobin.verified_hb_g_dl), on: haemoglobin.hb_measured_on,
      level: anaemiaLevel(CLINICAL_RULES, number(haemoglobin.verified_hb_g_dl)),
    },
    documents: documents.map(({ extracted_values: values }) => values),
    notes: notes.map((note) => ({
      referredOn: dayOf(note.referred_at), hospital: note.hospital, attended: note.attended, outcome: note.outcome,
      note: note.outcome_note, recordedOn: note.outcome_recorded_at && dayOf(note.outcome_recorded_at),
    })),
  };
}

// One Chromium at a time: the staging server has little memory.
let queue = Promise.resolve();

// GET /sync/pregnancies/:id/progress-report: the LHW's bilingual PDF of one
// pregnancy in her area, made from the synced records.
async function create(user, pregnancyId) {
  const data = await db.withTransaction(async (client) => {
    const areaId = await lhwAreaId(client, user.id);
    await requireActivatedDevice(client, user.deviceId, user);
    return reportData(client, areaId, pregnancyId);
  });
  const rendered = queue.then(() => renderPdf((fontUrl) => progressReportHtml(data, fontUrl)));
  queue = rendered.catch(() => {});
  const bytes = await rendered;
  await writeAudit(db, {
    userId: user.id, deviceId: user.deviceId, action: 'report_download', entityType: 'pregnancies', entityId: pregnancyId,
    details: { report: 'progress', rulesVersion: data.rulesVersion },
  });
  return { filename: `mediqore-progress-${data.woman.patientCode}-${data.today}.pdf`, bytes };
}

module.exports = { create };

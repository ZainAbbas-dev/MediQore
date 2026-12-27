// Module 6: the ANC schedule with completed and missed contacts and TT doses
// (FE-1), iron and folic acid checks (FE-1), verified haemoglobin values with
// their anaemia flag (FE-2) and a few pregnancy outcomes with the newborns'
// child records (FE-4). Everything follows the Clinical Rules Table.
const table = require('../../../../clinical-rules/clinical-rules.json');
const { ancContacts, anaemiaLevel, outcomeType } = require('../../../../clinical-rules/conditions');
const { round } = require('../random');

const DAY_MS = 86_400_000;
const PAKISTAN_OFFSET_MS = 5 * 3_600_000;
const FULL_TERM = table.gestational_age.full_term_weeks;

const dayOf = (moment) => new Date(moment.getTime() + PAKISTAN_OFFSET_MS).toISOString().slice(0, 10);
const addDays = (date, days) => new Date(Date.parse(`${date}T00:00:00Z`) + days * DAY_MS).toISOString().slice(0, 10);
const weeksOn = (edd, date) => FULL_TERM - (Date.parse(edd) - Date.parse(date)) / (7 * DAY_MS);

// How each closed file ended: the wanted outcome and the weeks it can happen at.
const ENDINGS = [
  { babies: 2, from: 34, below: 43 },
  { babies: 1, from: 36, below: 43 },
  { babies: 0, from: 8, below: 28 },
  { type: 'moved_out', from: 8, below: 43 },
  { type: 'maternal_death', from: 30, below: 43 },
];

function build({ random, now }, pregnant, busyPregnancyIds) {
  const today = dayOf(now);
  const rows = { anc: [], tt: [], supplements: [], documents: [], flags: [], outcomes: [], children: [] };
  const womanOf = new Map(pregnant.women.map((woman) => [woman.id, woman]));
  const visitsOf = Map.groupBy(pregnant.visits, (visit) => visit.pregnancy_id);
  const endings = [...ENDINGS];

  for (const pregnancy of pregnant.pregnancies) {
    const base = { area_id: pregnancy.area_id, created_by: pregnancy.created_by };
    const child = (createdAt) => ({ id: random.uuid(), ...base, created_on_device: createdAt });
    const edd = pregnancy.estimated_delivery_date;
    const visits = [...(visitsOf.get(pregnancy.id) ?? [])].sort((a, b) => a.visited_at - b.visited_at);
    const lastVisitOn = visits.length ? dayOf(visits.at(-1).visited_at) : pregnancy.registered_on;

    // The end of the pregnancy, for the first file that fits each ending.
    const weeks = weeksOn(edd, lastVisitOn);
    const index = busyPregnancyIds.has(pregnancy.id) ? -1 : endings.findIndex((e) => weeks >= e.from && weeks < e.below);
    const ending = index < 0 ? null : endings.splice(index, 1)[0];
    if (ending) {
      const type = ending.type ?? outcomeType(table, { liveBirth: ending.babies > 0, gestationalWeeks: Math.floor(weeks) });
      const outcome = {
        ...child(now), pregnancy_id: pregnancy.id, outcome_type: type, outcome_on: lastVisitOn,
        place: type === 'moved_out' ? null : 'health_facility', gestational_age_weeks: Math.floor(weeks),
        needs_review: type === 'maternal_death', rules_version: table.version,
      };
      rows.outcomes.push(outcome);
      Object.assign(pregnancy, { status: 'closed', closed_on: lastVisitOn });
      for (let baby = 1; baby <= (ending.babies ?? 0); baby += 1) {
        const woman = womanOf.get(pregnancy.woman_id);
        rows.children.push({
          ...child(now), household_id: woman.household_id, pregnancy_id: pregnancy.id, pregnancy_outcome_id: outcome.id,
          source: 'outcome', name: `Baby ${baby} of ${woman.name}`, date_of_birth: lastVisitOn,
          sex: baby === 1 ? 'female' : 'male', caregiver_name: woman.name,
          birth_weight_kg: round(random.normal(2.9, 0.3, 2.0, 3.9), 2),
        });
      }
    }

    // ANC contacts still ahead at registration; those after the end are dropped.
    const contacts = table.anc_schedule.contacts_at_weeks
      .map((week, i) => ({ number: i + 1, dueOn: addDays(edd, (week - FULL_TERM) * 7) }))
      .filter(({ dueOn }) => dueOn >= pregnancy.registered_on);
    const visitDays = visits.map((visit) => dayOf(visit.visited_at));
    const states = ancContacts(table, { dueOn: contacts.map(({ dueOn }) => dueOn), visits: visitDays, today });
    contacts.forEach(({ number, dueOn }, i) => {
      const { visitIndex } = states[i];
      if (ending && visitIndex === null && dueOn > lastVisitOn) return;
      rows.anc.push({
        ...child(pregnancy.created_on_device), pregnancy_id: pregnancy.id, visit_number: number, due_on: dueOn,
        completed_visit_id: visitIndex === null ? null : visits[visitIndex].id,
      });
    });

    // TT 1 at the first contact for most women, then TT 2 at least four weeks later.
    const first = random.chance(0.8) ? pregnancy.registered_on : null;
    rows.tt.push({ ...child(pregnancy.created_on_device), pregnancy_id: pregnancy.id, dose_number: 1, due_on: pregnancy.registered_on, given_on: first });
    if (first) {
      const due = addDays(first, table.tetanus_toxoid.doses[1].min_interval.weeks * 7);
      const given = visitDays.find((day) => day >= due);
      rows.tt.push({
        ...child(pregnancy.created_on_device), pregnancy_id: pregnancy.id, dose_number: 2, due_on: due,
        given_on: given && random.chance(0.6) ? given : null,
      });
    }

    // Iron and folic acid are checked at every visit after the first.
    for (const visit of visits.slice(1)) {
      for (const supplement of ['iron', 'folic_acid']) {
        rows.supplements.push({
          ...child(visit.visited_at), pregnancy_id: pregnancy.id, supplement, log_date: dayOf(visit.visited_at), taken: random.chance(0.75),
        });
      }
    }

    // One in three women has a lab report typed in and verified by the LHW.
    if (visits.length && random.chance(0.33)) {
      const visit = visits.at(-1);
      const hb = round(random.normal(10.6, 1.5, 6.2, 14), 1);
      const measuredOn = dayOf(visit.visited_at);
      const document = {
        ...child(visit.visited_at), woman_id: pregnancy.woman_id, pregnancy_id: pregnancy.id, captured_at: visit.visited_at,
        extracted_values: JSON.stringify({ measuredOn, haemoglobinGDl: hb }), confidence: JSON.stringify({ haemoglobinGDl: 'typed' }),
        verified_at: visit.visited_at, verified_hb_g_dl: hb, hb_measured_on: measuredOn,
      };
      rows.documents.push(document);
      const level = anaemiaLevel(table, hb);
      if (level !== 'none') {
        rows.flags.push({
          id: random.uuid(), ...base, pregnancy_id: pregnancy.id, health_document_id: document.id,
          flag_type: 'anaemia', flag_key: `anaemia_hb_${level}`, rules_version: table.version,
        });
      }
    }
  }
  return rows;
}

module.exports = { build };

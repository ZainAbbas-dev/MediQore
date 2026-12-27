const { escape } = require('./reports-render.service');

// M6 FE-3: the page behind the progress report. It opens with the Urdu health
// summary; every heading and table label after it is in English and Urdu. All
// values come from the synced records and are escaped here.

const L = {
  title: ['Pregnancy progress report', 'حمل کی پیش رفت رپورٹ'],
  summary: ['Health summary', 'صحت کا خلاصہ'],
  trends: ['Vital sign trends', 'علامات کا رجحان'],
  visits: ['Visit history', 'وزٹ کی تاریخ'],
  anc: ['ANC compliance', 'حمل کے معائنوں کی پابندی'],
  doses: ['TT doses', 'ٹی ٹی کے ٹیکے'],
  reports: ['Verified report values', 'رپورٹ کی تصدیق شدہ مقداریں'],
  notes: ['Referral and doctor notes', 'ریفرل اور ڈاکٹر کے نوٹس'],
  date: ['Date', 'تاریخ'],
  bp: ['Blood pressure', 'بلڈ پریشر'],
  pulse: ['Pulse', 'نبض'],
  temperature: ['Temperature', 'درجہ حرارت'],
  weight: ['Weight', 'وزن'],
  sugar: ['Blood sugar', 'شوگر'],
  risk: ['Risk', 'خطرہ'],
  week: ['Week', 'ہفتہ'],
  due: ['Due', 'مقررہ تاریخ'],
  state: ['Status', 'کیفیت'],
  dose: ['Dose', 'خوراک'],
  given: ['Given', 'لگنے کی تاریخ'],
  hb: ['Haemoglobin', 'ہیموگلوبن'],
  protein: ['Urine protein', 'پیشاب میں پروٹین'],
  hospital: ['Hospital', 'ہسپتال'],
  result: ['Result', 'نتیجہ'],
  note: ['Note', 'نوٹ'],
};

const LEVEL = { green: ['Low', 'کم'], yellow: ['Medium', 'درمیانہ'], red: ['High', 'زیادہ'] };
const STATE = { completed: ['Completed', 'مکمل'], missed: ['Missed', 'رہ گیا'], upcoming: ['Upcoming', 'آنے والا'] };
const ANAEMIA = { none: ['None', 'نہیں'], mild: ['Mild', 'ہلکی'], moderate: ['Moderate', 'درمیانی'], severe: ['Severe', 'شدید'] };
const OUTCOME = {
  live_birth: ['Live birth', 'زندہ بچے کی پیدائش'], stillbirth: ['Stillbirth', 'مردہ بچے کی پیدائش'],
  miscarriage: ['Miscarriage', 'حمل ضائع ہوا'], maternal_death: ['Maternal death', 'ماں کا انتقال'],
  moved_out: ['Moved out', 'علاقے سے منتقل'], lost_to_follow_up: ['Lost to follow-up', 'رابطہ ختم'],
};
const REFERRAL = {
  treated_sent_home: ['Treated and sent home', 'علاج کے بعد گھر بھیج دیا گیا'], admitted: ['Admitted', 'داخل کر لیا گیا'],
  referred_onward: ['Referred onward', 'دوسرے ہسپتال بھیج دیا گیا'], other: ['Other', 'کچھ اور'],
};
const SUGAR_UNIT = { mmol_l: 'mmol/L', mg_dl: 'mg/dL' };
const VITAL_LABEL = { systolicBpMmhg: L.bp, diastolicBpMmhg: L.bp, pulseBpm: L.pulse, temperatureC: L.temperature };

const ur = (text) => `<span lang="ur" dir="rtl" class="ur">${text}</span>`;
const both = ([english, urdu]) => `${english} ${ur(urdu)}`;
const ltr = (value) => `<bdi dir="ltr">${escape(value)}</bdi>`;
const auto = (value) => `<bdi>${escape(value)}</bdi>`;
const optional = (labels, key) => (labels[key] ? both(labels[key]) : '–');

function table(headers, rows) {
  if (!rows.length) return `<p class="muted">No records ${ur('کوئی ریکارڈ نہیں')}</p>`;
  return `<table><thead><tr>${headers.map((header) => `<th scope="col">${both(header)}</th>`).join('')}</tr></thead>
    <tbody>${rows.map((row) => `<tr>${row.map((value) => `<td>${value}</td>`).join('')}</tr>`).join('')}</tbody></table>`;
}

const SERIES_COLOURS = ['#80336f', '#00897b'];

// One small line graph: a point per visit in the order the server numbered them,
// the threshold of the Clinical Rules Table as a dashed line.
function graph(label, unit, visits, series) {
  const values = series.flatMap(({ points }) => points.filter((value) => value !== null));
  if (!values.length) return '';
  const [width, height, left, right, top, bottom] = [330, 150, 34, 62, 12, 24];
  const thresholds = series.flatMap(({ threshold }) => (threshold === null ? [] : [threshold]));
  const span = [Math.min(...values, ...thresholds), Math.max(...values, ...thresholds)];
  const margin = Math.max((span[1] - span[0]) * 0.15, 1);
  const [low, high] = [span[0] - margin, span[1] + margin];
  const x = (i) => (visits.length === 1 ? (left + width - right) / 2 : left + (i * (width - left - right)) / (visits.length - 1));
  const y = (value) => top + ((high - value) * (height - top - bottom)) / (high - low);
  const round = (value) => Math.round(value * 10) / 10;
  const lines = series.map(({ name, points, threshold }, s) => {
    const known = points.flatMap((value, i) => (value === null ? [] : [[x(i), y(value), value]]));
    if (!known.length) return '';
    const [endX, endY, last] = known.at(-1);
    return `${threshold === null ? '' : `<line x1="${left}" x2="${width - right}" y1="${y(threshold)}" y2="${y(threshold)}" class="limit"/>
        <text x="${left - 4}" y="${y(threshold) + 3}" text-anchor="end">${threshold}</text>`}
      <polyline points="${known.map(([px, py]) => `${px},${py}`).join(' ')}" fill="none" stroke="${SERIES_COLOURS[s]}" stroke-width="2"/>
      ${known.map(([px, py]) => `<circle cx="${px}" cy="${py}" r="4" fill="${SERIES_COLOURS[s]}" stroke="#fff" stroke-width="2"/>`).join('')}
      <text x="${endX + 8}" y="${endY + 3}"><tspan class="strong">${round(last)}</tspan>${name ? ` ${name}` : ''}</text>`;
  }).join('');
  return `<figure><figcaption>${both(label)} <span class="muted">${ltr(unit)}</span></figcaption>
    <svg viewBox="0 0 ${width} ${height}" role="img" aria-label="${label[0]}">
      <line x1="${left}" x2="${width - right}" y1="${height - bottom}" y2="${height - bottom}" class="axis"/>
      ${lines}
      <text x="${x(0)}" y="${height - 8}" text-anchor="${visits.length === 1 ? 'middle' : 'start'}">${visits[0].on}</text>
      ${visits.length > 1 ? `<text x="${width - right}" y="${height - 8}" text-anchor="end">${visits.at(-1).on}</text>` : ''}
    </svg></figure>`;
}

function graphs({ visits, trends }) {
  if (!visits.length) return table([], []);
  const series = (field, name = '') => ({ name, points: visits.map((visit) => visit[field]), threshold: trends[field].threshold });
  return `<div class="graphs">
    ${graph(L.bp, 'mmHg', visits, [series('systolicBpMmhg', 'systolic'), series('diastolicBpMmhg', 'diastolic')])}
    ${graph(L.weight, 'kg', visits, [series('weightKg')])}
    ${graph(L.pulse, 'beats/min', visits, [series('pulseBpm')])}
    ${graph(L.temperature, '°C', visits, [series('temperatureC')])}
  </div>`;
}

// The vitals that rose over the last visits to or near their threshold, each named once.
const risingVitals = ({ trends }) => [...new Set(Object.keys(VITAL_LABEL).filter((name) => trends[name]?.flagged)
  .map((name) => VITAL_LABEL[name]))];

function urduSummary(data) {
  const { pregnancy, visits, anc, compliance, haemoglobin } = data;
  const count = (state) => anc.filter((contact) => contact.state === state).length;
  const next = anc.find(({ state }) => state === 'upcoming');
  const last = visits.at(-1);
  const rising = risingVitals(data);
  const closed = pregnancy.status !== 'active';
  const percent = (value) => (value === null ? 'ابھی درج نہیں' : ltr(`${value}%`));
  const lines = [
    closed ? 'حمل کی فائل بند ہے۔' : `حمل کو ${ltr(pregnancy.weeks)} ہفتے مکمل ہو چکے ہیں۔ متوقع پیدائش ${ltr(pregnancy.estimatedDeliveryDate)} ہے۔`,
    pregnancy.outcome && `نتیجہ: ${OUTCOME[pregnancy.outcome.type][1]}، ${ltr(pregnancy.outcome.on)}۔`,
    `اب تک ${ltr(visits.length)} گھریلو وزٹ ہوئے ہیں۔ حمل کے ${ltr(count('completed'))} معائنے مکمل ہیں اور ${ltr(count('missed'))} رہ گئے ہیں۔`,
    !closed && next && `اگلا معائنہ ${ltr(next.dueOn)} کو ہے۔`,
    last?.level && `آخری وزٹ پر خطرے کی سطح: ${LEVEL[last.level][1]}۔`,
    rising.length > 0 && `توجہ دیں: پچھلے تین وزٹ سے ${rising.map(([, urdu]) => urdu).join('، ')} بڑھ رہا ہے۔`,
    haemoglobin && `ہیموگلوبن ${ltr(`${haemoglobin.value} g/dL`)} (${ltr(haemoglobin.on)})، خون کی کمی: ${ANAEMIA[haemoglobin.level][1]}۔`,
    `آئرن: ${percent(compliance.iron)}، فولک ایسڈ: ${percent(compliance.folic_acid)}، علاج کی مجموعی پابندی: ${percent(compliance.treatment)}۔`,
  ];
  return `<section lang="ur" dir="rtl" class="ur summary"><h2>${L.summary[1]}</h2>
    <ul>${lines.filter(Boolean).map((line) => `<li>${line}</li>`).join('')}</ul></section>`;
}

function progressReportHtml(data, fontUrl) {
  const { woman, pregnancy, visits, anc, doses, documents, notes, compliance } = data;
  const rising = risingVitals(data);
  const percent = (value) => (value === null ? '–' : ltr(`${value}%`));
  return `<!doctype html><html lang="en"><head><meta charset="utf-8">
  <meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'; font-src ${fontUrl}">
  <title>${L.title[0]} | MediQore</title>
  <style>
    @font-face { font-family: 'Jameel Noori Nastaleeq'; src: url('${fontUrl}') format('truetype'); }
    @page { size: A4; margin: 14mm; }
    * { box-sizing: border-box; }
    body { margin: 0; color: #30282f; font: 9.5pt Arial, 'Jameel Noori Nastaleeq', sans-serif; }
    header { padding: 14px 18px; background: #f4e4ee; border-top: 4px solid #723d67; }
    .brand { color: #723d67; font-weight: bold; }
    h1 { font-size: 19pt; margin: 4px 0; }
    h2 { font-size: 13pt; margin: 16px 0 4px; break-after: avoid; }
    p { margin: 4px 0; }
    .muted { color: #645360; }
    .strong { font-weight: bold; }
    .ur { font-family: 'Jameel Noori Nastaleeq', serif; font-weight: normal; font-size: 1.25em; line-height: 1.7; }
    .ur bdi { font-family: Arial, sans-serif; font-size: .78em; margin-inline: .25em; }
    td bdi[dir='ltr'] { white-space: nowrap; }
    .summary { font-size: 14pt; padding: 2px 18px 8px; margin-top: 10px; border: 1px solid #eae0e6; }
    .summary h2 { font-weight: normal; font-size: 18pt; margin: 4px 0; color: #723d67; }
    .summary ul { margin: 0; padding-inline-start: 18px; }
    .facts { display: flex; flex-wrap: wrap; gap: 2px 22px; }
    .graphs { display: grid; grid-template-columns: 1fr 1fr; gap: 8px 14px; }
    figure { margin: 0; break-inside: avoid; }
    figcaption { font-weight: bold; }
    svg { width: 100%; }
    svg text { font: 9px Arial, sans-serif; fill: #30282f; }
    .axis { stroke: #cbbcc6; }
    .limit { stroke: #645360; stroke-dasharray: 4 3; }
    table { width: 100%; border-collapse: collapse; margin: 4px 0 8px; }
    thead { display: table-header-group; }
    th, td { padding: 3px 6px; text-align: start; border-bottom: 1px solid #eae0e6; overflow-wrap: anywhere; vertical-align: top; }
    th { color: #53294a; background: #f4e4ee; }
    tr { break-inside: avoid; }
    footer { margin-top: 14px; border-top: 1px solid #eae0e6; padding-top: 6px; }
  </style></head><body>
    <header><div class="brand">MediQore</div><h1>${both(L.title)}</h1>
      <div class="facts"><span><b>${auto(woman.name)}</b></span><span>${ltr(woman.patientCode)}</span>
        <span>Age ${ur('عمر')} ${ltr(woman.age)}</span><span>Husband ${ur('شوہر')} ${auto(woman.husbandName)}</span>
        <span>${auto([woman.village, woman.areaName].filter(Boolean).join(' / '))}</span>
        <span>Expected delivery ${ur('متوقع پیدائش')} ${ltr(pregnancy.estimatedDeliveryDate)}</span>
        <span>Report date ${ur('رپورٹ کی تاریخ')} ${ltr(data.today)}</span></div></header>
    ${urduSummary(data)}
    <section><h2>${both(L.trends)}</h2>
      ${rising.length ? `<p><b>Rising over the last three visits and at or near the threshold:</b> ${rising.map(([english]) => english).join(', ')}.</p>` : ''}
      ${graphs(data)}
      <p class="muted">Dashed line: threshold of the Clinical Rules Table. ${ur('نقطہ دار لکیر: مقررہ حد')}</p></section>
    <section><h2>${both(L.visits)}</h2>${table([L.date, L.bp, L.pulse, L.temperature, L.weight, L.sugar, L.risk], visits.map((visit) => [
      ltr(visit.on), ltr(visit.systolicBpMmhg === null ? null : `${visit.systolicBpMmhg}/${visit.diastolicBpMmhg ?? '–'}`),
      ltr(visit.pulseBpm), ltr(visit.temperatureC), ltr(visit.weightKg),
      ltr(visit.bloodSugar && `${visit.bloodSugar.value} ${SUGAR_UNIT[visit.bloodSugar.unit]}`),
      `${optional(LEVEL, visit.level)}${visit.isEmergency ? ` <b>Emergency</b> ${ur('ہنگامی')}` : ''}`,
    ]))}</section>
    <section><h2>${both(L.anc)}</h2>
      <p>ANC visits ${ur('معائنے')} <b>${percent(compliance.anc_attendance)}</b> · Iron ${ur('آئرن')} <b>${percent(compliance.iron)}</b> ·
        Folic acid ${ur('فولک ایسڈ')} <b>${percent(compliance.folic_acid)}</b> · Treatment compliance ${ur('علاج کی پابندی')} <b>${percent(compliance.treatment)}</b></p>
      ${table([L.week, L.due, L.state, L.date], anc.map((contact) => [
        ltr(contact.week), ltr(contact.dueOn), both(STATE[contact.state]), ltr(contact.completedOn),
      ]))}</section>
    <section><h2>${both(L.doses)}</h2>${table([L.dose, L.due, L.given], doses.map((dose) => [
      ltr(`TT${dose.number}`), ltr(dose.dueOn), ltr(dose.givenOn),
    ]))}</section>
    <section><h2>${both(L.reports)}</h2>${table([L.date, L.hb, L.bp, L.sugar, L.temperature, L.weight, L.protein], documents.map((values) => [
      ltr(values.measuredOn), ltr(values.haemoglobinGDl && `${values.haemoglobinGDl} g/dL`),
      ltr(values.systolicBpMmhg && `${values.systolicBpMmhg}/${values.diastolicBpMmhg}`),
      ltr(values.bloodSugarValue && `${values.bloodSugarValue} ${SUGAR_UNIT[values.bloodSugarUnit]}`),
      ltr(values.temperatureC), ltr(values.weightKg), ltr(values.urineProtein),
    ]))}</section>
    <section><h2>${both(L.notes)}</h2>${table([L.date, L.hospital, L.result, L.note], notes.map((note) => [
      `${ltr(note.referredOn)}${note.recordedOn ? ` → ${ltr(note.recordedOn)}` : ''}`, auto(note.hospital),
      note.attended === false ? both(['Did not go', 'نہیں گئی']) : optional(REFERRAL, note.outcome), auto(note.note),
    ]))}</section>
    <footer class="muted">Decision support only. A doctor or supervisor makes the final decision. ${ur('یہ رپورٹ صرف فیصلے میں مدد کے لیے ہے۔ آخری فیصلہ ڈاکٹر یا سپروائزر کا ہوگا۔')}
      Clinical Rules Table ${ltr(data.rulesVersion)}${data.rulesPending ? ` (pending clinical review ${ur('طبی جائزہ باقی ہے')})` : ''}.</footer>
  </body></html>`;
}

module.exports = { progressReportHtml };

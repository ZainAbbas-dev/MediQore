// M6 FE-1, FE-2, FE-3: the pregnancy sections of the Clinical Rules Table: ANC
// contacts, TT doses, anaemia levels, vital trends and treatment compliance.
// clinical-rules/conditions.js is the reference; both pass
// clinical-rules/test-cases.json.
import 'gestational_age.dart';

enum AncState { completed, missed, upcoming }

enum AnaemiaLevel { none, mild, moderate, severe }

/// The parts of the treatment compliance score, by their names in the table.
typedef ComplianceParts = ({int? folicAcid, int? iron, int? ancAttendance});

class PregnancyRules {
  PregnancyRules.fromJson(Map<String, dynamic> table)
    : _anc = table['anc_schedule'] as Map<String, dynamic>,
      _doses = ((table['tetanus_toxoid'] as Map<String, dynamic>)['doses'] as List).cast<Map<String, dynamic>>(),
      _anaemia = ((table['anaemia'] as Map<String, dynamic>)['bands_g_dl'] as List).cast<Map<String, dynamic>>(),
      _trends = table['trend_monitoring'] as Map<String, dynamic>,
      _weights = Map<String, num>.from((table['treatment_compliance'] as Map<String, dynamic>)['weights'] as Map),
      stillbirthFromWeeks =
          (table['pregnancy_outcomes'] as Map<String, dynamic>)['stillbirth_min_gestational_weeks'] as int,
      birthWeightKg = _bounds((table['pregnancy_outcomes'] as Map<String, dynamic>)['birth_weight_kg_allowed'] as List),
      _age = GestationalAge.fromJson(table);

  final Map<String, dynamic> _anc;
  final List<Map<String, dynamic>> _doses;
  final List<Map<String, dynamic>> _anaemia;
  final Map<String, dynamic> _trends;
  final Map<String, num> _weights;
  final GestationalAge _age;

  /// From this gestational age a pregnancy without a live birth is a
  /// stillbirth, before it a miscarriage (M6 FE-4).
  final int stillbirthFromWeeks;

  /// The birth weights the form accepts; anything else is a typing error.
  final (num, num) birthWeightKg;

  static (num, num) _bounds(List<dynamic> pair) => (pair[0] as num, pair[1] as num);

  /// How many days before a contact the phone reminds the LHW.
  int get reminderDaysBefore => _anc['reminder_days_before'] as int;

  /// The contacts of a pregnancy, by their place in the schedule (from 1). The
  /// ones before [registeredOn] are skipped.
  List<({int number, DateTime dueOn})> plan({required DateTime edd, required DateTime registeredOn}) {
    final from = calendarDay(registeredOn);
    return [
      for (final (i, week) in (_anc['contacts_at_weeks'] as List).cast<int>().indexed)
        if (calendarDay(edd).subtract(Duration(days: (_age.fullTermWeeks - week) * 7)) case final due when !due.isBefore(from))
          (number: i + 1, dueOn: due),
    ];
  }

  /// Which of [visits] (days, in the order of the visits) completes each
  /// contact in [dueOn]: the first one inside its window.
  List<({AncState state, int? visit})> contacts({
    required List<DateTime> dueOn,
    required List<DateTime> visits,
    required DateTime today,
  }) {
    final lead = Duration(days: _anc['window_days_before'] as int);
    final opens = [for (final due in dueOn) due.subtract(lead)];
    return [
      for (final (i, due) in dueOn.indexed)
        if (visits.indexWhere((v) => !v.isBefore(opens[i]) && (i + 1 == opens.length || v.isBefore(opens[i + 1])))
            case final visit)
          (
            state: visit >= 0 ? AncState.completed : (today.isAfter(due) ? AncState.missed : AncState.upcoming),
            visit: visit < 0 ? null : visit,
          ),
    ];
  }

  int get lastTtDose => _doses.last['dose_number'] as int;

  /// The first day dose [number] may be given after the one before it, given on [previous].
  DateTime ttDueOn(int number, DateTime previous) {
    final interval =
        _doses.firstWhere((dose) => dose['dose_number'] == number)['min_interval'] as Map<String, dynamic>? ?? const {};
    final day = calendarDay(previous);
    if (interval['weeks'] case final int weeks) return day.add(Duration(days: weeks * 7));
    final months = interval['months'] as int? ?? 0;
    final lastDay = DateTime.utc(day.year, day.month + months + 1, 0).day;
    return DateTime.utc(day.year, day.month + months, day.day < lastDay ? day.day : lastDay);
  }

  AnaemiaLevel anaemia(num hbGDl) {
    bool inside(Map<String, dynamic> band) =>
        (band['from'] == null || hbGDl >= (band['from'] as num)) && (band['below'] == null || hbGDl < (band['below'] as num));
    return AnaemiaLevel.values.byName(_anaemia.firstWhere(inside)['level'] as String);
  }

  /// The threshold drawn on a vital's graph; null when the table has none.
  num? trendThreshold(String vital) => ((_trends['vitals'] as Map)[vital] as Map?)?['threshold'] as num?;

  /// The least-squares slope per visit, and whether the vital rose at each of
  /// the last visits to or near its threshold. It never changes the risk colour.
  ({double? slope, bool flagged}) trend(String vital, List<num?> values) {
    final points = [for (final (x, y) in values.indexed) if (y != null) (x, y)];
    double? slope;
    if (points.length > 1) {
      final mx = points.fold<double>(0, (sum, p) => sum + p.$1) / points.length;
      final my = points.fold<double>(0, (sum, p) => sum + p.$2) / points.length;
      slope = points.fold<double>(0, (sum, p) => sum + (p.$1 - mx) * (p.$2 - my)) /
          points.fold<double>(0, (sum, p) => sum + (p.$1 - mx) * (p.$1 - mx));
    }
    final rule = (_trends['vitals'] as Map)[vital] as Map?;
    final count = _trends['consecutive_visits'] as int;
    if (rule == null || values.length < count) return (slope: slope, flagged: false);
    final last = values.sublist(values.length - count);
    final rising = !last.contains(null) &&
        [for (var i = 1; i < count; i++) last[i]! > last[i - 1]!].every((higher) => higher) &&
        last.last! >= (rule['threshold'] as num) - (rule['near_margin'] as num);
    return (slope: slope, flagged: rising);
  }

  /// The weighted score in percent. A part with nothing recorded yet is left out.
  int? treatmentCompliance(ComplianceParts parts) {
    final known = [
      for (final (name, value) in [
        ('folic_acid', parts.folicAcid),
        ('iron', parts.iron),
        ('anc_attendance', parts.ancAttendance),
      ])
        if (value != null) (_weights[name]!, value),
    ];
    if (known.isEmpty) return null;
    final total = known.fold<double>(0, (sum, part) => sum + part.$1);
    return (known.fold<double>(0, (sum, part) => sum + part.$1 * part.$2) / total).round();
  }
}

/// A calendar day without a time or a time zone.
DateTime calendarDay(DateTime date) => DateTime.utc(date.year, date.month, date.day);

/// The day of a moment in Pakistan, as the server counts it.
DateTime pakistanDay(DateTime moment) => calendarDay(moment.toUtc().add(const Duration(hours: 5)));

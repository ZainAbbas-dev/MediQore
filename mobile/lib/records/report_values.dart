// M6 FE-2: the values of a health report, and the engine that finds them in the
// text ML Kit read. It works on printed Latin-script reports (LI-9). Nothing it
// finds is saved until the LHW has checked it.

/// How a value came into the form, before the LHW verified it.
enum EntryConfidence {
  /// Read clearly, with its unit and inside the plausible range.
  high,

  /// Read, but something is unclear: she confirms or corrects it.
  uncertain,

  /// Typed by hand.
  typed,
}

/// The verified values, by the names the server uses (docs/openapi.yaml, HealthDocumentData).
class ReportValues {
  const ReportValues({
    required this.measuredOn,
    this.haemoglobinGDl,
    this.systolicBpMmhg,
    this.diastolicBpMmhg,
    this.bloodSugarValue,
    this.bloodSugarUnit,
    this.temperatureC,
    this.weightKg,
    this.urineProtein,
  });

  factory ReportValues.fromJson(Map<String, dynamic> json) => ReportValues(
    measuredOn: DateTime.parse('${json['measuredOn']}T00:00:00Z'),
    haemoglobinGDl: (json['haemoglobinGDl'] as num?)?.toDouble(),
    systolicBpMmhg: json['systolicBpMmhg'] as int?,
    diastolicBpMmhg: json['diastolicBpMmhg'] as int?,
    bloodSugarValue: (json['bloodSugarValue'] as num?)?.toDouble(),
    bloodSugarUnit: json['bloodSugarUnit'] as String?,
    temperatureC: (json['temperatureC'] as num?)?.toDouble(),
    weightKg: (json['weightKg'] as num?)?.toDouble(),
    urineProtein: json['urineProtein'] as String?,
  );

  /// The day on the report.
  final DateTime measuredOn;
  final double? haemoglobinGDl;
  final int? systolicBpMmhg;
  final int? diastolicBpMmhg;
  final double? bloodSugarValue;

  /// mmol_l or mg_dl, as on the report.
  final String? bloodSugarUnit;
  final double? temperatureC;
  final double? weightKg;

  /// One of [urineProteinLevels].
  final String? urineProtein;

  Map<String, Object?> toJson() => {
    'measuredOn': measuredOn.toIso8601String().substring(0, 10),
    'haemoglobinGDl': haemoglobinGDl,
    'systolicBpMmhg': systolicBpMmhg,
    'diastolicBpMmhg': diastolicBpMmhg,
    'bloodSugarValue': bloodSugarValue,
    'bloodSugarUnit': bloodSugarUnit,
    'temperatureC': temperatureC,
    'weightKg': weightKg,
    'urineProtein': urineProtein,
  };
}

const List<String> urineProteinLevels = ['negative', 'trace', '1+', '2+', '3+', '4+'];

/// A word on the report with its place, as ML Kit gives it. [confidence] is
/// null when the reader does not say.
typedef ReportWord = ({String text, double left, double top, double bottom, double? confidence});

/// A printed line: its words from left to right, one space between them.
class ReportRow {
  ReportRow(List<ReportWord> words) : _words = words {
    final buffer = StringBuffer();
    for (final word in words) {
      if (buffer.isNotEmpty) buffer.write(' ');
      _starts.add(buffer.length);
      buffer.write(word.text);
    }
    text = buffer.toString();
  }

  final List<ReportWord> _words;
  final List<int> _starts = [];
  late final String text;

  /// The lowest confidence of the words between two places in [text].
  double confidenceOf(int start, int end) {
    var lowest = 1.0;
    for (final (i, word) in _words.indexed) {
      if (_starts[i] >= end || _starts[i] + word.text.length <= start) continue;
      final confidence = word.confidence ?? 0;
      if (confidence < lowest) lowest = confidence;
    }
    return lowest;
  }
}

/// Joins the words of one printed line. ML Kit reads a table by columns, so a
/// test's name and its result arrive as separate blocks.
List<ReportRow> rowsOf(Iterable<ReportWord> words) {
  final rows = <List<ReportWord>>[];
  for (final word in words.toList()..sort((a, b) => (a.top + a.bottom).compareTo(b.top + b.bottom))) {
    final centre = (word.top + word.bottom) / 2;
    final row = rows.isEmpty ? null : rows.last;
    // The same line when the middle of the word lies inside the line's last word.
    if (row != null && centre >= row.last.top && centre <= row.last.bottom) {
      row.add(word);
    } else {
      rows.add([word]);
    }
  }
  return [for (final row in rows) ReportRow(row..sort((a, b) => a.left.compareTo(b.left)))];
}

/// A value found on the report; [unit] is set for blood sugar when it is printed.
typedef FoundValue = ({Object value, String? unit, bool confident});

/// Reads the clinical values from the lines of a report. [plausible] says
/// whether a value lies in the plausible range of the Clinical Rules Table, by
/// its name there. Keys: measuredOn (a DateTime), haemoglobinGDl,
/// systolicBpMmhg, diastolicBpMmhg, bloodSugar, temperatureC, weightKg,
/// urineProtein.
Map<String, FoundValue> extractReportValues(
  List<ReportRow> rows, {
  required bool Function(String field, num value) plausible,
  required DateTime today,
  double mgDlPerMmolL = 18,
}) {
  final found = <String, FoundValue>{};
  void add(String field, FoundValue value) {
    final earlier = found[field];
    // Two different results for one test: she decides which is right.
    found[field] = earlier == null || (earlier.value == value.value && earlier.unit == value.unit)
        ? value
        : (value: earlier.value, unit: earlier.unit, confident: false);
  }

  for (final row in rows) {
    final text = row.text;
    if (_find(row, _haemoglobin) case (:final value, :final sure, :final after)?) {
      final unit = _haemoglobinUnit.firstMatch(after)?.group(1)?.toLowerCase().replaceAll(' ', '');
      final gDl = unit == 'g/l' ? _round(value / 10, 1) : _round(value, 1);
      add('haemoglobinGDl', (value: gDl, unit: null, confident: sure && unit != null && plausible('haemoglobinGDl', gDl)));
    }
    if (_bloodPressure.firstMatch(text) case final match?) {
      final systolic = int.parse(match.namedGroup('sys')!);
      final diastolic = int.parse(match.namedGroup('dia')!);
      final sure = systolic > diastolic &&
          row.confidenceOf(match.start, match.end) >= _sureFrom &&
          plausible('systolicBpMmhg', systolic) &&
          plausible('diastolicBpMmhg', diastolic);
      add('systolicBpMmhg', (value: systolic, unit: null, confident: sure));
      add('diastolicBpMmhg', (value: diastolic, unit: null, confident: sure));
    }
    if (_find(row, _bloodSugar) case (:final value, :final sure, :final after)?) {
      final printed = _sugarUnit.firstMatch(after)?.group(0)?.toLowerCase();
      final unit = printed == null ? null : (printed.startsWith('mg') ? 'mg_dl' : 'mmol_l');
      final mmol = unit == 'mg_dl' ? value / mgDlPerMmolL : value;
      final rounded = unit == 'mg_dl' ? value.roundToDouble() : _round(value, 1);
      add('bloodSugar', (value: rounded, unit: unit, confident: sure && unit != null && plausible('bloodSugarMmolL', mmol)));
    }
    if (_find(row, _temperature) case (:final value, :final sure, :final after)?) {
      final unit = _temperatureUnit.firstMatch(after)?.group(1)?.toUpperCase();
      final fahrenheit = unit == 'F' || (unit == null && value > 45);
      final celsius = _round(fahrenheit ? (value - 32) * 5 / 9 : value, 1);
      add('temperatureC', (value: celsius, unit: null, confident: sure && unit != null && plausible('temperatureC', celsius)));
    }
    if (_find(row, _weight) case (:final value, :final sure, :final after)?) {
      final kg = _round(value, 1);
      add('weightKg', (value: kg, unit: null, confident: sure && _kilograms.hasMatch(after) && plausible('weightKg', kg)));
    }
    if (_urineProtein.firstMatch(text) case final match?) {
      add('urineProtein', (
        value: _proteinLevel(match.namedGroup('level')!),
        unit: null,
        confident: row.confidenceOf(match.start, match.end) >= _sureFrom,
      ));
    }
    if (!_birthDate.hasMatch(text)) {
      for (final match in _date.allMatches(text)) {
        final date = _dateOf(match);
        if (date == null || date.isAfter(today) || date.isBefore(today.subtract(const Duration(days: 366)))) continue;
        final sure = _dateLabel.hasMatch(text) && row.confidenceOf(match.start, match.end) >= _sureFrom;
        // The first dated line is usually the report's own; a labelled one is better.
        if (!found.containsKey('measuredOn') || (sure && !found['measuredOn']!.confident)) {
          found['measuredOn'] = (value: date, unit: null, confident: sure);
        }
      }
    }
  }
  return found;
}

/// ML Kit's own confidence from which a value may be pre-filled as sure.
const double _sureFrom = 0.8;

final _haemoglobin = RegExp(r'\b(?:ha?emoglobin|hgb|hb)\b(?!\s*a\s*1\s*c)', caseSensitive: false);
final _haemoglobinUnit = RegExp(r'^\W*(g[mr]?s?\s*/\s*d[l1i]|g[mr]?s?\s*%|g\s*/\s*l)(?![a-z])', caseSensitive: false);
final _bloodPressure = RegExp(
  r'(?:\b(?:b\s*\.?\s*p|blood\s+pressure)\b\.?[^0-9]{0,20}(?=\d{2,3}\s*[/\\|])|(?=\d{2,3}\s*/\s*\d{2,3}\s*mm))'
  r'(?<sys>\d{2,3})\s*[/\\|]\s*(?<dia>\d{2,3})(?!\d)',
  caseSensitive: false,
);
final _bloodSugar = RegExp(
  r'(?<!urine )(?<!urinary )\b(?:glucose|blood\s+sugar|sugar|bs[rf]|[rf]bs|fbg|rbg)\b',
  caseSensitive: false,
);
final _sugarUnit = RegExp(r'm(?:g\s*/\s*d[l1i]|g\s*%|mol\s*/\s*[l1i])', caseSensitive: false);
final _temperature = RegExp(r'\btemp(?:erature)?\b', caseSensitive: false);
final _temperatureUnit = RegExp(r'^\W*(?:deg(?:rees?)?\W*)?([CF])\b', caseSensitive: false);
final _weight = RegExp(r'(?<!birth )(?<!fetal )(?<!foetal )\b(?:weight|wt)\b', caseSensitive: false);
final _kilograms = RegExp(r'^\W*kgs?\b', caseSensitive: false);
final _urineProtein = RegExp(
  r'\b(?:proteins?|albumin)\b[^0-9+a-z]{0,20}(?:\(\s*)?'
  r'(?<level>nil|neg(?:ative)?|absent|not\s+detected|traces?|[1-4]\s*\+|\+\s*[1-4]|\+{1,4})',
  caseSensitive: false,
);
final _birthDate = RegExp(r'\b(?:d\.?\s*o\.?\s*b|birth|lmp|edd)\b', caseSensitive: false);
final _dateLabel = RegExp(r'\b(?:dated?|reported|report|collect(?:ed|ion)|received|sample)\b', caseSensitive: false);
final _date = RegExp(
  r'\b(?:(?<y>20\d{2})-(?<m>\d{1,2})-(?<d>\d{1,2})'
  r'|(?<d2>\d{1,2})\s*[-/. ]\s*(?:(?<m2>\d{1,2})|(?<name>jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*)\s*[-/., ]\s*(?<y2>(?:20)?\d{2}))\b',
  caseSensitive: false,
);
final _number = RegExp(r'\d+(?:[.,]\d+)?');
final _rangeAfter = RegExp(r'^\s*(?:-|–|to\b)\s*\d', caseSensitive: false);
final _rangeBefore = RegExp(r'\d\s*(?:-|–|to)\s*$', caseSensitive: false);

double _round(double value, int decimals) => double.parse(value.toStringAsFixed(decimals));

// The first number after the test's name that is not part of its normal range,
// with the text behind it, where the unit stands.
({double value, bool sure, String after})? _find(ReportRow row, RegExp label) {
  final name = label.firstMatch(row.text);
  if (name == null) return null;
  for (final number in _number.allMatches(row.text, name.end)) {
    final before = row.text.substring(name.end, number.start);
    final after = row.text.substring(number.end);
    if (_rangeAfter.hasMatch(after) || _rangeBefore.hasMatch(before)) continue;
    if (after.startsWith('/')) return null; // a date or a blood pressure
    return (
      value: double.parse(number.group(0)!.replaceAll(',', '.')),
      sure: row.confidenceOf(name.start, name.end) >= _sureFrom && row.confidenceOf(number.start, number.end) >= _sureFrom,
      after: after,
    );
  }
  return null;
}

String _proteinLevel(String printed) {
  final text = printed.toLowerCase();
  if (text.startsWith('trace')) return 'trace';
  if (!text.contains('+')) return 'negative';
  final digit = RegExp('[1-4]').firstMatch(text)?.group(0);
  return digit == null ? '${text.length}+' : '$digit+';
}

// Pakistani reports write the day first.
DateTime? _dateOf(RegExpMatch match) {
  const months = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];
  final year = int.parse(match.namedGroup('y') ?? match.namedGroup('y2')!);
  final name = match.namedGroup('name')?.toLowerCase();
  final month = name == null ? int.parse(match.namedGroup('m') ?? match.namedGroup('m2')!) : months.indexOf(name) + 1;
  final day = int.parse(match.namedGroup('d') ?? match.namedGroup('d2')!);
  final date = DateTime.utc(year < 100 ? 2000 + year : year, month, day);
  return date.month == month && date.day == day ? date : null;
}

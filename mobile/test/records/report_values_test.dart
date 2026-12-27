import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:mediqore/records/report_scanner.dart';
import 'package:mediqore/records/report_values.dart';

import '../helpers.dart';
import '../support/fake_report_scanner.dart';

/// M6 FE-2: the values found in the text of a printed report. All text is synthetic.
void main() {
  final today = DateTime.utc(2026, 12, 27);

  Map<String, FoundValue> extract(List<String> lines, {double confidence = 0.95}) => extractReportValues(
    printed(lines, confidence: confidence),
    plausible: (field, value) => visitRanges[field].isPlausible(value),
    today: today,
  );

  test('a printed laboratory report gives every value, clearly read', () {
    final found = extract([
      'SYNTHETIC LABORATORY',
      'Patient: Synthetic Woman Age: 26 Y',
      'Report Date: 12-12-2026',
      'Haemoglobin 9.8 g/dL 12.0 - 16.0',
      'Blood Glucose (Random) 140 mg/dL 70 - 140',
      'Blood Pressure 128/84 mmHg',
      'Temperature 98.6 F',
      'Weight 61.5 kg',
      'Urine Protein: Trace',
    ]);
    expect(found, {
      'measuredOn': (value: DateTime.utc(2026, 12, 12), unit: null, confident: true),
      'haemoglobinGDl': (value: 9.8, unit: null, confident: true),
      'bloodSugar': (value: 140.0, unit: 'mg_dl', confident: true),
      'systolicBpMmhg': (value: 128, unit: null, confident: true),
      'diastolicBpMmhg': (value: 84, unit: null, confident: true),
      'temperatureC': (value: 37.0, unit: null, confident: true),
      'weightKg': (value: 61.5, unit: null, confident: true),
      'urineProtein': (value: 'trace', unit: null, confident: true),
    });
  });

  test('other ways of printing the same tests', () {
    expect(extract(['Hb : 10,4 gm/dl'])['haemoglobinGDl'], (value: 10.4, unit: null, confident: true));
    expect(extract(['HGB 112 g/L'])['haemoglobinGDl'], (value: 11.2, unit: null, confident: true));
    expect(extract(['Hb 12.0 - 16.0 9.1 g%'])['haemoglobinGDl']!.value, 9.1, reason: 'the normal range comes first');
    expect(extract(['BSR 7.8 mmol/L'])['bloodSugar'], (value: 7.8, unit: 'mmol_l', confident: true));
    expect(extract(['B.P: 140 / 90'])['systolicBpMmhg']!.value, 140);
    expect(extract(['Temp: 37.2 °C'])['temperatureC'], (value: 37.2, unit: null, confident: true));
    expect(extract(['Protein: ++'])['urineProtein']!.value, '2+');
    expect(extract(['Albumin Nil'])['urineProtein']!.value, 'negative');
    expect(extract(['Collected on 3 Dec 2026'])['measuredOn']!.value, DateTime.utc(2026, 12, 3));
  });

  test('an unclear, unusual or doubtful value is uncertain, never sure', () {
    expect(extract(['Haemoglobin 9.8 g/dL'], confidence: 0.5)['haemoglobinGDl']!.confident, isFalse, reason: 'badly read');
    expect(extract(['Haemoglobin 9.8'])['haemoglobinGDl']!.confident, isFalse, reason: 'no unit');
    expect(extract(['Haemoglobin 98 g/dL'])['haemoglobinGDl']!.confident, isFalse, reason: 'a lost decimal point');
    expect(extract(['Hb 9.8 g/dL', 'Hb 11.2 g/dL'])['haemoglobinGDl'], (value: 9.8, unit: null, confident: false));
    expect(extract(['Glucose 6.1'])['bloodSugar'], (value: 6.1, unit: null, confident: false));
    expect(extract(['BP 84/128'])['systolicBpMmhg']!.confident, isFalse);
  });

  test('look-alikes are not taken for a value', () {
    expect(extract(['HbA1c 6.1 %'])['haemoglobinGDl'], isNull);
    expect(extract(['Urine Sugar 2 mg/dL'])['bloodSugar'], isNull);
    expect(extract(['DOB 01-10-2026'])['measuredOn'], isNull);
    expect(extract(['Report Date: 12-12-2027'])['measuredOn'], isNull, reason: 'in the future');
    expect(extract(['Date 12/11/2026'])['systolicBpMmhg'], isNull);
    expect(extract(['خون کا ٹیسٹ', 'scribble']), isEmpty, reason: 'Urdu and handwriting are typed (LI-9)');
  });

  test('a table read column by column is joined into its lines', () {
    ReportWord at(String text, double left, double top) => (text: text, left: left, top: top, bottom: top + 30, confidence: 0.9);
    final rows = rowsOf([
      at('Haemoglobin', 0, 0), at('Weight', 0, 50), // the names
      at('9.8', 300, 4), at('60', 300, 53), // the results
      at('g/dL', 400, 2), at('kg', 400, 48),
    ]);
    expect([for (final row in rows) row.text], ['Haemoglobin 9.8 g/dL', 'Weight 60 kg']);
  });

  test('a picture is shrunk, turned upright and loses its metadata', () {
    final photo = img.Image(width: 3000, height: 2000)..exif.imageIfd.orientation = 6;
    photo.exif.gpsIfd['GPSLatitudeRef'] = img.IfdValueAscii('N');
    final prepared = prepareReportImage(img.encodeJpg(photo));
    final kept = img.decodeJpg(prepared.jpeg)!;
    expect((kept.width, kept.height), (1067, 1600));
    expect(kept.exif.gpsIfd.isEmpty, isTrue, reason: 'no place in a stored image');
    expect(prepared.jpeg.length, lessThan(3 * 1024 * 1024));
    expect(() => prepareReportImage(Uint8List.fromList([1, 2, 3])), throwsA(isA<FormatException>()));
  });
}

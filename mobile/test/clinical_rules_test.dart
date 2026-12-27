// P0-11: the app bundles a copy of the Clinical Rules Table
// (clinical-rules/clinical-rules.json at the repository root), because Flutter
// assets must live inside the app folder. The copy must stay identical, and the
// visit form must read its ranges from it.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mediqore/clinical/maternal_rules.dart';
import 'package:mediqore/clinical/clinical_rules.dart';
import 'package:mediqore/clinical/conditions.dart';
import 'package:mediqore/clinical/pregnancy_rules.dart';
import 'package:mediqore/clinical/visit_ranges.dart';

void main() {
  final bundled = File(VisitRanges.asset);
  final shared = File('../clinical-rules/clinical-rules.json');

  test('the bundled table is an exact copy of clinical-rules/clinical-rules.json', () {
    expect(bundled.readAsStringSync(), shared.readAsStringSync(),
        reason: 'Copy clinical-rules/clinical-rules.json to mobile/${VisitRanges.asset}');
  });

  test('the table is marked pending clinical review until the Clinical Advisor signs it', () {
    final table = jsonDecode(bundled.readAsStringSync()) as Map<String, dynamic>;
    final signOff = table['sign_off'] as Map<String, dynamic>;
    expect(table['status'] == 'pending clinical review', signOff['clinical_advisor'] == null);
  });

  test('the visit form ranges come from the table, with its version', () {
    final table = jsonDecode(bundled.readAsStringSync()) as Map<String, dynamic>;
    final ranges = VisitRanges.fromJson(table);
    expect(ranges.version, table['version']);
    expect(ranges['systolicBpMmhg'].plausible, (60, 250));
    expect(ranges.pulseCountSeconds, 30);
    expect(ranges.pulseMultiplier, 2);
    expect(ranges.mgDlPerMmolL, 18.0);
    expect(ranges.mmolLFromMgDl(140), 7.8);
    expect(ranges.mmolLFromMgDl(90), 5.0);
    expect(
      ranges.vitals.keys,
      containsAll(<String>[
        'systolicBpMmhg',
        'diastolicBpMmhg',
        'weightKg',
        'temperatureC',
        'pulseBpm',
        'bloodSugarMmolL',
      ]),
    );
  });

  group('the condition language, against the shared cases (clinical-rules/test-cases.json)', () {
    final table = jsonDecode(bundled.readAsStringSync()) as Map<String, dynamic>;
    final cases = jsonDecode(File('../clinical-rules/test-cases.json').readAsStringSync()) as Map<String, dynamic>;
    final rules = ClinicalRules.fromJson(table);

    test('the cases are for this version of the table', () {
      expect(cases['rules_version'], rules.version);
    });

    test('obstetric history flags (M2 FE-2) match every case', () {
      for (final c in (cases['obstetric_histories'] as List).cast<Map<String, dynamic>>()) {
        expect(rules.obstetricFlags(Map<String, Object?>.from(c['history'] as Map)), c['flags'], reason: '${c['history']}');
      }
    });

    test('every flag in the table is covered by a case', () {
      final covered = {
        for (final c in (cases['obstetric_histories'] as List)) ...(c as Map)['flags'] as List,
      };
      expect(covered, containsAll(rules.obstetricFlagRules.map((r) => r.id)));
    });

    test('the danger-sign rules fire as in every visit case (the same evaluator, ahead of M4 FE-4)', () {
      final maternal = table['maternal_risk'] as Map<String, dynamic>;
      for (final c in (cases['maternal_visits'] as List).cast<Map<String, dynamic>>()) {
        final visit = Map<String, Object?>.from(c['visit'] as Map);
        final fired = [
          for (final rule in (maternal['rules'] as List).cast<Map<String, dynamic>>())
            if (conditionHolds(Map<String, dynamic>.from(rule['when'] as Map), visit)) rule['id'],
        ];
        expect(fired, c['triggered'], reason: c['name'] as String);
      }
    });

    test('the rule engine gives the result, rules and flags of every visit case (M4 FE-4)', () {
      final fired = <String>{};
      for (final c in (cases['maternal_visits'] as List).cast<Map<String, dynamic>>()) {
        final outcome = rules.maternal.evaluate((c['visit'] as Map).cast<String, Object?>());
        expect(outcome.result.name, c['result'], reason: '${c['name']}');
        expect(outcome.triggered, unorderedEquals(c['triggered'] as List), reason: '${c['name']}');
        expect([for (final flag in outcome.flags) flag.key], unorderedEquals(c['flags'] as List? ?? []), reason: '${c['name']}');
        fired.addAll(outcome.triggered);
      }
      final table = jsonDecode(File(ClinicalRules.asset).readAsStringSync()) as Map<String, dynamic>;
      expect(fired, {for (final rule in (table['maternal_risk'] as Map)['rules'] as List) (rule as Map)['id']});
    });

    test('the final level is the higher of the model and the rules in every case (M4 FE-4)', () {
      for (final c in (cases['final_levels'] as List).cast<Map<String, dynamic>>()) {
        final model = c['model'] == null ? null : ModelLevel.values.byName(c['model'] as String);
        final level = rules.maternal.finalLevel(model, RuleResult.values.byName(c['rule_result'] as String));
        expect(level.name, c['level'], reason: '$c');
      }
    });

    List<Map<String, dynamic>> all(String name) => (cases[name] as List).cast<Map<String, dynamic>>();
    DateTime day(Object? text) => DateTime.parse('${text}T00:00:00Z');

    test('every ANC contact is completed, missed or upcoming as in the cases (M6 FE-1)', () {
      for (final c in all('anc_contacts')) {
        final contacts = rules.pregnancy.contacts(
          dueOn: [for (final d in c['due_on'] as List) day(d)],
          visits: [for (final d in c['visits'] as List) day(d)],
          today: day(c['today']),
        );
        expect([for (final contact in contacts) contact.state.name], c['states'], reason: '${c['name']}');
      }
    });

    test('the plan starts at registration and counts back from the delivery date (M6 FE-1)', () {
      final plan = rules.pregnancy.plan(edd: day('2027-06-01'), registeredOn: day('2027-01-12'));
      expect(plan.first, (number: 2, dueOn: day('2027-01-12')), reason: '20 weeks before the term, on the day itself');
      expect(plan.last, (number: 8, dueOn: day('2027-06-01')));
      expect(plan, hasLength(7), reason: 'week 12 had passed');
    });

    test('TT doses keep the shortest intervals, also at the end of a month (M6 FE-1)', () {
      expect(rules.pregnancy.ttDueOn(2, day('2026-10-01')), day('2026-10-29'));
      expect(rules.pregnancy.ttDueOn(3, day('2026-08-31')), day('2027-02-28'));
      expect(rules.pregnancy.ttDueOn(4, day('2026-10-01')), day('2027-10-01'));
      expect(rules.pregnancy.lastTtDose, 5);
    });

    test('the anaemia level matches every haemoglobin case (M6 FE-2)', () {
      for (final c in all('haemoglobin')) {
        expect(rules.pregnancy.anaemia(c['hb_g_dl'] as num).name, c['level'], reason: '$c');
      }
    });

    test('the trend slope and flag match every case (M6 FE-3)', () {
      for (final c in all('trends')) {
        final trend = rules.pregnancy.trend(c['vital'] as String, (c['values'] as List).cast<num?>());
        expect(trend.flagged, c['flagged'], reason: '$c');
        expect(trend.slope, closeTo(c['slope'] as num, 0.0001), reason: '$c');
      }
    });

    test('the compliance score matches every case (M6 FE-3)', () {
      for (final c in all('treatment_compliance')) {
        final ComplianceParts parts =
            (folicAcid: c['folic_acid'] as int?, iron: c['iron'] as int?, ancAttendance: c['anc_attendance'] as int?);
        expect(rules.pregnancy.treatmentCompliance(parts), c['score'], reason: '$c');
      }
    });

    test('a missing value never satisfies a comparison; present needs a non-empty value', () {
      expect(conditionHolds({'field': 'x', 'op': '>=', 'value': 1}, {}), isFalse);
      expect(conditionHolds({'field': 'x', 'op': '<', 'value': 1}, {'x': null}), isFalse);
      expect(conditionHolds({'field': 'x', 'op': 'present'}, {'x': '  '}), isFalse);
      expect(conditionHolds({'field': 'x', 'op': 'present'}, {'x': 'asthma'}), isTrue);
      expect(conditionHolds({'field': 'x', 'op': 'in', 'value': ['a', 'b']}, {'x': 'b'}), isTrue);
      expect(
        conditionHolds({
          'any': [
            {'field': 'x', 'op': '==', 'value': true},
            {'all': [{'field': 'y', 'op': '>', 'value': 2}, {'field': 'z', 'op': '<=', 'value': 5}]},
          ],
        }, {'x': false, 'y': 3, 'z': 5}),
        isTrue,
      );
    });
  });
}

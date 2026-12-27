import 'package:mediqore/app_services.dart';
import 'package:mediqore/data/app_database.dart';
import 'package:mediqore/data/patient_repository.dart';
import 'package:mediqore/data/visit_repository.dart';

import '../helpers.dart';

/// Registers a synthetic woman in Dhok Syedan and returns her pregnancy.
Future<String> registerWoman(AppServices services, {bool gps = true}) async {
  final woman = await services.patients.register(
    RegistrationInput(
      name: 'Synthetic Woman',
      age: 26,
      pregnancyMonth: 7,
      village: 'Dhok Syedan',
      previousPregnancies: 1,
      previousCSections: 1,
      latitude: gps ? 33.6 : null,
      longitude: gps ? 73.0 : null,
    ),
    by: services.session.user!,
  );
  return (await services.patients.file(woman.id))!.pregnancy!.id;
}

/// Assesses and saves a visit as the form does.
Future<LocalVisit> saveVisit(
  AppServices services,
  String pregnancyId, {
  int systolic = 170,
  int diastolic = 112,
  bool severeHeadache = false,
  bool bleeding = false,
  DateTime? at,
}) async {
  final input = VisitInput(
    pregnancyId: pregnancyId,
    systolicBpMmhg: systolic,
    diastolicBpMmhg: diastolic,
    temperatureC: 37,
    pulseBpm: 84,
    bleeding: bleeding,
    severeHeadache: severeHeadache,
  );
  final visitedAt = at ?? DateTime.now();
  final risk = await services.risk.assess(input, rules: clinicalRules, visitedAt: visitedAt, ageAtRegistration: 26, registeredAt: visitedAt);
  return services.visits.record(input, by: services.session.user!, visitedAt: visitedAt, risk: risk);
}

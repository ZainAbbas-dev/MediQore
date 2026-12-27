// M3 FE-2: everything that reads or writes the encrypted database. It exists
// only while the app is unlocked: Session opens it with the password key at
// sign-in and closes it when the app locks.
import '../sync/sync_api.dart';
import '../sync/sync_service.dart';
import 'app_database.dart';
import 'emergency_repository.dart';
import 'household_repository.dart';
import 'journey_repository.dart';
import 'patient_repository.dart';
import 'polio_repository.dart';
import 'referral_repository.dart';
import 'registration_draft.dart';
import 'risk_repository.dart';
import 'visit_draft.dart';
import 'visit_repository.dart';

class LocalData {
  LocalData(this.db, {required SyncApi api, required String deviceId, DateTime Function()? clock, bool Function()? areaAvailable})
      : households = HouseholdRepository(db),
        patients = PatientRepository(db, clock: clock),
        polio = PolioRepository(db, clock: clock, areaAvailable: areaAvailable),
        visits = VisitRepository(db, clock: clock),
        risks = RiskRepository(db),
        journeys = JourneyRepository(db, clock: clock),
        emergencies = EmergencyRepository(db, clock: clock),
        referrals = ReferralRepository(db, clock: clock),
        sync = SyncService(db: db, api: api, deviceId: deviceId, clock: clock);

  final AppDatabase db;
  final HouseholdRepository households;

  /// Registered women and their pregnancy files (M2).
  final PatientRepository patients;

  /// Unfinished new registration, kept only for this unlocked session.
  RegistrationDraft? registrationDraft;

  /// Polio field operations over the shared child register (M7).
  final PolioRepository polio;

  /// Home visits with their vitals (M3 FE-1).
  final VisitRepository visits;

  /// The risk results of the visits (M4).
  final RiskRepository risks;

  /// ANC contacts, TT doses, supplements, health reports and outcomes (M6).
  final JourneyRepository journeys;

  /// Emergency alerts with their attempts and acknowledgements (M5 FE-2, FE-4, FE-5).
  final EmergencyRepository emergencies;

  /// Referrals and their outcomes (M5 FE-1, FE-3).
  final ReferralRepository referrals;

  /// Unfinished visits by pregnancy ID, kept only while this session is open.
  final visitDrafts = <String, VisitDraft>{};
  final SyncService sync;
}

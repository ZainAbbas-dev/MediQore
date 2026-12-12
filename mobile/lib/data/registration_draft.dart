import '../clinical/gestational_age.dart';
import '../location/location_service.dart';

/// Unvalidated form values kept in memory for an unlocked LHW session.
typedef RegistrationDraft = ({
  String? areaId,
  int step,
  List<String> text,
  int previous,
  int cSections,
  int stillbirths,
  int? month,
  EddBasis basis,
  DateTime? knownDate,
  bool sameHome,
  String? homeOf,
  LocationFix? fix,
  String? previewCode,
});

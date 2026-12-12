/// An unfinished visit in memory, including the original visit date and answers.
typedef VisitDraft = ({
  int step,
  DateTime? visitDate,
  int? gestationalWeeks,
  int? fetalMovementFromWeeks,
  List<String> text,
  bool temperatureInFahrenheit,
  bool sugarInMgDl,
  String? sugarSource,
  DateTime sugarDate,
  String? fetalMovement,
  String anaemia,
  bool swelling,
  bool bleeding,
  bool fever,
  bool urine,
  Map<String, bool?> danger,
});

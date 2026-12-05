import 'app_database.dart';

/// A calendar date in a campaign or child record, without a time of day.
DateTime polioDay(DateTime value) => DateTime.utc(value.year, value.month, value.day);

DateTime parsePolioDay(String value) => polioDay(DateTime.parse(value));

String polioDayText(DateTime day) => polioDay(day).toIso8601String().substring(0, 10);

class PolioRound {
  const PolioRound({
    required this.id,
    required this.name,
    required this.startsOn,
    required this.endsOn,
    this.vaccineType = 'OPV',
  });

  factory PolioRound.fromJson(Map<String, dynamic> data) => PolioRound(
        id: data['id'] as String,
        name: data['name'] as String,
        startsOn: parsePolioDay(data['startsOn'] as String),
        endsOn: parsePolioDay(data['endsOn'] as String),
        vaccineType: data['vaccineType'] as String? ?? 'OPV',
      );

  final String id;
  final String name;
  final DateTime startsOn;
  final DateTime endsOn;
  final String vaccineType;

  bool covers(DateTime date) {
    final day = polioDay(date);
    return !day.isBefore(polioDay(startsOn)) && !day.isAfter(polioDay(endsOn));
  }

  DateTime revisitAfter(DateTime day) {
    final nextDay = DateTime.utc(day.year, day.month, day.day + 1);
    return nextDay.isAfter(endsOn) ? endsOn : nextDay;
  }
}

class PolioHousehold {
  const PolioHousehold({required this.household, this.representativeName});
  final LocalHousehold household;
  final String? representativeName;
}

enum ChildSex { female, male }

class PolioChild {
  const PolioChild({
    required this.id,
    required this.householdId,
    required this.name,
    required this.dateOfBirth,
    required this.sex,
    this.caregiverName,
    this.status = 'active',
    this.deceasedOn,
  });

  factory PolioChild.fromRecord(String id, Map<String, dynamic> data) => PolioChild(
        id: id,
        householdId: data['householdId'] as String,
        name: data['name'] as String,
        dateOfBirth: parsePolioDay(data['dateOfBirth'] as String),
        sex: ChildSex.values.byName(data['sex'] as String),
        caregiverName: data['caregiverName'] as String?,
        status: data['status'] as String? ?? 'active',
        deceasedOn: data['deceasedOn'] == null ? null : parsePolioDay(data['deceasedOn'] as String),
      );

  final String id;
  final String householdId;
  final String name;
  final DateTime dateOfBirth;
  final ChildSex sex;
  final String? caregiverName;
  final String status;
  final DateTime? deceasedOn;

  int ageInMonths(DateTime on) {
    final day = polioDay(on);
    if (day.isBefore(dateOfBirth)) return 0;
    final months = (day.year - dateOfBirth.year) * 12 + day.month - dateOfBirth.month;
    final lastDay = DateTime.utc(day.year, day.month + 1, 0).day;
    final dayOfBirthInMonth = dateOfBirth.day < lastDay ? dateOfBirth.day : lastDay;
    return day.day < dayOfBirthInMonth ? months - 1 : months;
  }

  bool eligibleOn(DateTime on) {
    final day = polioDay(on);
    final deathDate = deceasedOn;
    if (status == 'deceased' && (deathDate == null || !day.isBefore(deathDate))) return false;
    return !day.isBefore(dateOfBirth) && ageInMonths(day) < 60;
  }

  Map<String, Object?> toJson() => {
        'householdId': householdId,
        'name': name,
        'dateOfBirth': polioDayText(dateOfBirth),
        'sex': sex.name,
        'caregiverName': ?caregiverName,
        'status': status,
        'deceasedOn': ?(deceasedOn == null ? null : polioDayText(deceasedOn!)),
      };
}

enum PolioChildStatus {
  vaccinated('vaccinated'),
  refused('refused'),
  notAvailable('not_available');

  const PolioChildStatus(this.code);
  final String code;
}

enum PolioRefusalReason {
  religiousConcern('religious_concern'),
  misinformation('misinformation'),
  pastReaction('past_reaction'),
  other('other');

  const PolioRefusalReason(this.code);
  final String code;
}

enum PolioHouseholdStatus {
  partiallyCovered('partially_covered'),
  allVaccinated('all_vaccinated'),
  refusal('refusal'),
  noEligibleChild('no_eligible_child'),
  notAvailable('not_available');

  const PolioHouseholdStatus(this.code);
  final String code;
}

class PolioOutcome {
  const PolioOutcome({required this.childId, required this.status, this.reason, this.reasonText, this.revisitOn});

  static const int maxReasonLength = 250;

  factory PolioOutcome.fromJson(Map<String, dynamic> data) => PolioOutcome(
        childId: data['childId'] as String,
        status: PolioChildStatus.values.firstWhere((item) => item.code == data['status']),
        reason: data['reason'] == null
            ? (data['reasonText'] == null ? null : PolioRefusalReason.other)
            : PolioRefusalReason.values.firstWhere((item) => item.code == data['reason']),
        reasonText: data['reasonText'] as String?,
        revisitOn: data['revisitOn'] == null ? null : parsePolioDay(data['revisitOn'] as String),
      );

  final String childId;
  final PolioChildStatus status;
  final PolioRefusalReason? reason;
  final String? reasonText;
  final DateTime? revisitOn;

  bool get hasOtherReasonText {
    final text = reasonText?.trim() ?? '';
    return text.isNotEmpty && text.length <= maxReasonLength;
  }

  Map<String, Object?> toJson({bool includeRevisit = false}) {
    final scheduled = revisitOn;
    return {
      'childId': childId,
      'status': status.code,
      'reason': ?reason?.code,
      if (reason == PolioRefusalReason.other) 'reasonText': reasonText?.trim(),
      if (includeRevisit && scheduled != null) 'revisitOn': polioDayText(scheduled),
    };
  }
}

PolioHouseholdStatus polioHouseholdStatus(Iterable<PolioOutcome> outcomes) {
  if (outcomes.isEmpty) return PolioHouseholdStatus.noEligibleChild;
  final vaccinated = outcomes.where((child) => child.status == PolioChildStatus.vaccinated).length;
  if (vaccinated == outcomes.length) return PolioHouseholdStatus.allVaccinated;
  if (vaccinated > 0) return PolioHouseholdStatus.partiallyCovered;
  if (outcomes.any((child) => child.status == PolioChildStatus.refused)) return PolioHouseholdStatus.refusal;
  return PolioHouseholdStatus.notAvailable;
}

class PolioVisit {
  const PolioVisit({
    required this.id,
    required this.campaignId,
    required this.householdId,
    required this.visitedOn,
    required this.status,
    required this.childrenUnder5,
    required this.childrenVaccinated,
    required this.outcomes,
  });

  factory PolioVisit.fromRecord(String id, Map<String, dynamic> data) {
    final outcomes = [
      for (final entry in data['outcomes'] as List? ?? const [])
        PolioOutcome.fromJson(Map<String, dynamic>.from(entry as Map)),
    ];
    final eligible = data['childrenUnder5'] as int? ?? outcomes.length;
    final vaccinated = data['childrenVaccinated'] as int? ??
        outcomes.where((outcome) => outcome.status == PolioChildStatus.vaccinated).length;
    final status = eligible == 0
        ? PolioHouseholdStatus.noEligibleChild
        : vaccinated > 0 && vaccinated < eligible
        ? PolioHouseholdStatus.partiallyCovered
        : PolioHouseholdStatus.values.firstWhere(
            (item) => item.code == data['status'],
            orElse: () => polioHouseholdStatus(outcomes),
          );
    return PolioVisit(
      id: id,
      campaignId: data['campaignId'] as String,
      householdId: data['householdId'] as String,
      visitedOn: parsePolioDay(data['visitedOn'] as String),
      status: status,
      childrenUnder5: eligible,
      childrenVaccinated: vaccinated,
      outcomes: outcomes,
    );
  }

  final String id;
  final String campaignId;
  final String householdId;
  final DateTime visitedOn;
  final PolioHouseholdStatus status;
  final int childrenUnder5;
  final int childrenVaccinated;
  final List<PolioOutcome> outcomes;
}

class PolioRevisit {
  const PolioRevisit({
    required this.child,
    required this.household,
    required this.dueOn,
    required this.status,
    this.reason,
    this.reasonText,
  });

  final PolioChild child;
  final LocalHousehold household;
  final DateTime dueOn;
  final PolioChildStatus status;
  final PolioRefusalReason? reason;
  final String? reasonText;
}

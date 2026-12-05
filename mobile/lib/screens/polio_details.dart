import 'package:intl/intl.dart';

import '../data/app_database.dart';
import '../data/polio_repository.dart';
import '../l10n/app_localizations.dart';

DateTime polioToday() {
  final now = DateTime.now().toUtc().add(const Duration(hours: 5));
  return DateTime(now.year, now.month, now.day);
}

String polioDate(AppLocalizations l10n, DateTime date) => DateFormat.yMMMd(l10n.localeName).format(date);

String polioRoundDetails(AppLocalizations l10n, PolioRound round) {
  final vaccine = round.vaccineType == 'OPV' ? l10n.polioOpv : round.vaccineType;
  return '${polioDate(l10n, round.startsOn)} – ${polioDate(l10n, round.endsOn)} · $vaccine';
}

String? polioText(String? input) {
  final text = input?.trim();
  return text == null || text.isEmpty ? null : text;
}

String polioHouseholdName(AppLocalizations l10n, LocalHousehold household, {String? representative}) {
  final number = polioText(household.householdNumber);
  if (number != null) return l10n.polioHouseholdNumber(number);
  return polioText(household.address) ?? polioText(representative) ?? polioText(household.village) ?? l10n.regUnnamedHousehold;
}

String polioChildStatus(AppLocalizations l10n, PolioChildStatus status) => switch (status) {
  PolioChildStatus.vaccinated => l10n.polioVaccinated,
  PolioChildStatus.refused => l10n.polioRefused,
  PolioChildStatus.notAvailable => l10n.polioNotAvailable,
};

String polioRefusalReason(AppLocalizations l10n, PolioRefusalReason reason) => switch (reason) {
  PolioRefusalReason.religiousConcern => l10n.polioReligiousConcern,
  PolioRefusalReason.misinformation => l10n.polioMisinformation,
  PolioRefusalReason.pastReaction => l10n.polioPastReaction,
  PolioRefusalReason.other => l10n.polioOtherRefusal,
};

String polioHouseholdStatusText(AppLocalizations l10n, PolioHouseholdStatus status) => switch (status) {
  PolioHouseholdStatus.partiallyCovered => l10n.polioPartiallyCovered,
  PolioHouseholdStatus.allVaccinated => l10n.polioAllVaccinated,
  PolioHouseholdStatus.refusal => l10n.polioHouseholdRefusal,
  PolioHouseholdStatus.noEligibleChild => l10n.polioNoEligibleChild,
  PolioHouseholdStatus.notAvailable => l10n.polioNotAvailable,
};

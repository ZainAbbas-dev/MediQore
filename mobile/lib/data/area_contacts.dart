// M5 FE-1, FE-2, FE-5: the referral facilities and escalation contacts of the
// LHW's area, from the configuration the last sync brought (M3 FE-2, M10 FE-3).
import 'dart:convert';

import '../location/distance.dart';
import 'app_database.dart';

/// A registered referral hospital.
class ReferralFacility {
  const ReferralFacility({required this.id, required this.name, this.type, this.phone, this.address, this.latitude, this.longitude});

  final String id;
  final String name;

  /// For example DHQ.
  final String? type;
  final String? phone;
  final String? address;
  final double? latitude;
  final double? longitude;

  /// Straight-line kilometres from a position, or null without a location.
  double? distanceFrom(double? lat, double? lng) => lat == null || lng == null || latitude == null || longitude == null
      ? null
      : distanceKm(lat, lng, latitude!, longitude!);
}

/// Who to reach in an emergency, and how long to wait for the supervisor.
class EscalationContact {
  const EscalationContact({this.supervisorPhone, this.secondaryName, this.secondaryPhone, this.minutes = defaultMinutes});

  /// The scope's default when the area has no contact record yet (M5 FE-5).
  static const int defaultMinutes = 15;

  final String? supervisorPhone;
  final String? secondaryName;
  final String? secondaryPhone;
  final int minutes;

  Duration get limit => Duration(minutes: minutes);
}

class AreaContacts {
  const AreaContacts({this.hospitals = const [], this.escalation = const EscalationContact()});

  static Future<AreaContacts> read(AppDatabase db) async {
    final saved = await db.readState(AppDatabase.areaConfigKey);
    if (saved == null) return const AreaContacts();
    final config = jsonDecode(saved) as Map<String, dynamic>;
    final contact = config['escalationContact'] as Map<String, dynamic>?;
    return AreaContacts(
      hospitals: [
        // Referral centres are for malnourished children (M9), not for this referral.
        for (final f in (config['facilities'] as List? ?? const []).cast<Map<String, dynamic>>())
          if (f['kind'] == 'hospital')
            ReferralFacility(
              id: f['id'] as String,
              name: f['name'] as String,
              type: f['type'] as String?,
              phone: f['phone'] as String?,
              address: f['address'] as String?,
              latitude: (f['latitude'] as num?)?.toDouble(),
              longitude: (f['longitude'] as num?)?.toDouble(),
            ),
      ],
      escalation: contact == null
          ? const EscalationContact()
          : EscalationContact(
              supervisorPhone: contact['supervisorPhone'] as String?,
              secondaryName: contact['secondaryName'] as String?,
              secondaryPhone: contact['secondaryPhone'] as String?,
              minutes: contact['escalateAfterMinutes'] as int? ?? EscalationContact.defaultMinutes,
            ),
    );
  }

  final List<ReferralFacility> hospitals;
  final EscalationContact escalation;

  /// The hospitals from the nearest to the farthest; those without a location last.
  List<ReferralFacility> nearestTo(double? lat, double? lng) => [...hospitals]..sort((a, b) {
    final (first, second) = (a.distanceFrom(lat, lng), b.distanceFrom(lat, lng));
    if (first == null || second == null) {
      if (first == null && second == null) return a.name.compareTo(b.name);
      return first == null ? 1 : -1;
    }
    return first.compareTo(second);
  });
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

const bloodGroups = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];
const cities = ['Peshawar', 'Mardan', 'Swat', 'Abbottabad', 'Kohat', 'Nowshera'];
const neededByOptions = ['Today', 'Tomorrow', 'Within 3 days'];

const _peshawar = LatLng(34.0151, 71.5249);

// Approximate city centres (used when a user is outside Peshawar).
const cityCenters = <String, LatLng>{
  'Peshawar': _peshawar,
  'Mardan': LatLng(34.1986, 72.0404),
  'Swat': LatLng(34.7717, 72.3600),
  'Abbottabad': LatLng(34.1688, 73.2215),
  'Kohat': LatLng(33.5869, 71.4414),
  'Nowshera': LatLng(34.0153, 71.9747),
};

// Approximate area positions inside Peshawar (used for the map and distance).
const peshawarAreas = <String, LatLng>{
  'University Town': LatLng(34.0016, 71.4871),
  'Hayatabad': LatLng(33.9850, 71.4450),
  'Saddar': LatLng(34.0040, 71.5400),
  'Gulbahar': LatLng(34.0200, 71.5600),
  'Qissa Khwani': LatLng(34.0120, 71.5750),
  'Warsak Road': LatLng(34.0500, 71.4700),
  'Ring Road': LatLng(33.9900, 71.5300),
};
const otherArea = 'Other';

String initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return (parts.first[0] + parts.last[0]).toUpperCase();
}

String maskCnic(String cnic) {
  final d = cnic.replaceAll(RegExp(r'\D'), '');
  if (d.length != 13) return '*************';
  return '${d.substring(0, 5)}-*******-${d.substring(12)}';
}

String fmtDate(DateTime d) => '${d.day}/${d.month}/${d.year}';

double kmBetween(LatLng a, LatLng b) => const Distance().distance(a, b) / 1000;

String kmText(double km) => km < 1 ? '< 1 km' : '${km.toStringAsFixed(1)} km';

class AppUser {
  final String uid, name, fatherName, cnic, phone, email, city, area, bloodGroup, role, status;
  final bool available;
  final int donations;
  final DateTime? lastDonation;

  AppUser({
    required this.uid,
    required this.name,
    required this.fatherName,
    required this.cnic,
    required this.phone,
    required this.email,
    required this.city,
    required this.area,
    required this.bloodGroup,
    required this.role,
    required this.status,
    required this.available,
    required this.donations,
    required this.lastDonation,
  });

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    final ts = m['lastDonation'];
    return AppUser(
      uid: d.id,
      name: (m['name'] ?? '') as String,
      fatherName: (m['fatherName'] ?? '') as String,
      cnic: (m['cnic'] ?? '') as String,
      phone: (m['phone'] ?? '') as String,
      email: (m['email'] ?? '') as String,
      city: (m['city'] ?? 'Peshawar') as String,
      area: (m['area'] ?? otherArea) as String,
      bloodGroup: (m['bloodGroup'] ?? 'O+') as String,
      role: (m['role'] ?? 'user') as String,
      status: (m['status'] ?? 'pending') as String,
      available: (m['available'] ?? true) as bool,
      donations: ((m['donations'] ?? 0) as num).toInt(),
      lastDonation: ts is Timestamp ? ts.toDate() : null,
    );
  }

  bool get isAdmin => role == 'admin';
  String get firstName => name.trim().isEmpty ? 'there' : name.trim().split(' ').first;
  String get address => area == otherArea ? city : '$area, $city';

  LatLng get pos => peshawarAreas[area] ?? cityCenters[city] ?? _peshawar;

  // Small stable offset so pins in the same area do not sit on top of each other.
  LatLng get mapPos {
    final h = uid.codeUnits.fold<int>(0, (a, b) => a + b);
    final dx = ((h % 97) / 97 - 0.5) * 0.008;
    final dy = (((h * 7) % 89) / 89 - 0.5) * 0.008;
    return LatLng(pos.latitude + dy, pos.longitude + dx);
  }

  DateTime? get nextDonationDate =>
      lastDonation?.add(const Duration(days: 90));
}

class BloodRequest {
  final String id, requesterUid, patient, bloodGroup, neededBy, hospital, city, contact, status;
  final int bags;
  final DateTime? createdAt;

  BloodRequest({
    required this.id,
    required this.requesterUid,
    required this.patient,
    required this.bloodGroup,
    required this.neededBy,
    required this.hospital,
    required this.city,
    required this.contact,
    required this.status,
    required this.bags,
    required this.createdAt,
  });

  factory BloodRequest.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    final ts = m['createdAt'];
    return BloodRequest(
      id: d.id,
      requesterUid: (m['requesterUid'] ?? '') as String,
      patient: (m['patient'] ?? '') as String,
      bloodGroup: (m['bloodGroup'] ?? '') as String,
      neededBy: (m['neededBy'] ?? '') as String,
      hospital: (m['hospital'] ?? '') as String,
      city: (m['city'] ?? '') as String,
      contact: (m['contact'] ?? '') as String,
      status: (m['status'] ?? 'open') as String,
      bags: ((m['bags'] ?? 1) as num).toInt(),
      createdAt: ts is Timestamp ? ts.toDate() : null,
    );
  }

  bool get isOpen => status == 'open';
}

class Report {
  final String id, reportedUid, reportedName, reportedGroup, reason, status;

  Report({
    required this.id,
    required this.reportedUid,
    required this.reportedName,
    required this.reportedGroup,
    required this.reason,
    required this.status,
  });

  factory Report.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Report(
      id: d.id,
      reportedUid: (m['reportedUid'] ?? '') as String,
      reportedName: (m['reportedName'] ?? '') as String,
      reportedGroup: (m['reportedGroup'] ?? '') as String,
      reason: (m['reason'] ?? '') as String,
      status: (m['status'] ?? 'new') as String,
    );
  }

  bool get isNew => status == 'new';
}

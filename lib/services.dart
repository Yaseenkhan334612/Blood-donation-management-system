import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'models.dart';

String friendlyError(Object e) {
  if (e is FirebaseAuthException) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'This email is already registered. Please log in.';
      case 'invalid-email':
        return 'This email address is not valid.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Wrong email or password.';
      case 'network-request-failed':
        return 'No internet connection.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
    }
    return e.message ?? 'Login failed.';
  }
  if (e is FirebaseException) {
    if (e.code == 'permission-denied') {
      return 'You do not have permission to do this. Check the Firestore rules.';
    }
    return e.message ?? 'Something went wrong.';
  }
  return 'Something went wrong. Please try again.';
}

/// All Firebase work lives here so the screens stay simple.
class Svc {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> get _users => _db.collection('users');
  static CollectionReference<Map<String, dynamic>> get _requests => _db.collection('requests');
  static CollectionReference<Map<String, dynamic>> get _reports => _db.collection('reports');

  // ---------- Auth ----------
  static Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  }

  static Future<void> logout() => _auth.signOut();

  static Future<void> register({
    required String email,
    required String password,
    required Map<String, dynamic> data,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    try {
      await _users.doc(cred.user!.uid).set({
        ...data,
        'email': email.trim(),
        'role': 'user',
        'status': 'pending',
        'available': true,
        'donations': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      await cred.user!.delete();
      rethrow;
    }
  }

  // ---------- Users ----------
  static Stream<AppUser?> userStream(String uid) => _users
      .doc(uid)
      .snapshots()
      .map((s) => s.exists ? AppUser.fromDoc(s) : null);

  static Stream<List<AppUser>> approvedDonors() => _users
      .where('status', isEqualTo: 'approved')
      .snapshots()
      .map((s) => s.docs.map(AppUser.fromDoc).where((u) => !u.isAdmin).toList());

  static Stream<List<AppUser>> allUsers() => _users
      .snapshots()
      .map((s) => s.docs.map(AppUser.fromDoc).where((u) => !u.isAdmin).toList());

  static Future<void> setAvailable(String uid, bool value) =>
      _users.doc(uid).update({'available': value});

  static Future<void> markDonatedToday(AppUser u) => _users.doc(u.uid).update({
        'donations': u.donations + 1,
        'lastDonation': FieldValue.serverTimestamp(),
        'available': false,
      });

  // ---------- Blood requests ----------
  static Stream<List<BloodRequest>> requests() => _requests
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(BloodRequest.fromDoc).toList());

  static Future<void> postRequest({
    required String uid,
    required String patient,
    required String bloodGroup,
    required int bags,
    required String neededBy,
    required String hospital,
    required String city,
    required String contact,
  }) =>
      _requests.add({
        'requesterUid': uid,
        'patient': patient,
        'bloodGroup': bloodGroup,
        'bags': bags,
        'neededBy': neededBy,
        'hospital': hospital,
        'city': city,
        'contact': contact,
        'status': 'open',
        'createdAt': FieldValue.serverTimestamp(),
      });

  static Future<void> closeRequest(String id) =>
      _requests.doc(id).update({'status': 'closed'});

  static Future<void> deleteRequest(String id) => _requests.doc(id).delete();

  // ---------- Reports ----------
  static Stream<List<Report>> reports() => _reports
      .snapshots()
      .map((s) => s.docs.map(Report.fromDoc).toList());

  static Future<void> reportUser({
    required AppUser reported,
    required String reportedBy,
    required String reason,
  }) =>
      _reports.add({
        'reportedUid': reported.uid,
        'reportedName': reported.name,
        'reportedGroup': reported.bloodGroup,
        'reportedBy': reportedBy,
        'reason': reason,
        'status': 'new',
        'createdAt': FieldValue.serverTimestamp(),
      });

  static Future<void> dismissReport(String id) =>
      _reports.doc(id).update({'status': 'resolved', 'action': 'dismissed'});

  static Future<void> removeUserFromReport(Report r) async {
    final batch = _db.batch();
    batch.update(_users.doc(r.reportedUid), {'status': 'removed', 'available': false});
    batch.update(_reports.doc(r.id), {'status': 'resolved', 'action': 'removed'});
    await batch.commit();
  }

  // ---------- Admin ----------
  static Future<void> setStatus(String uid, String status) => _users.doc(uid).update({
        'status': status,
        'available': status == 'approved',
      });
}

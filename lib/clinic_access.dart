import 'package:cloud_firestore/cloud_firestore.dart';

/// Multi-clinic access: every clinic is approved by Optsam before it can use
/// the app, and each clinic keeps its records in its own Firestore space.
class ClinicAccess {
  ClinicAccess._();

  static final ClinicAccess instance = ClinicAccess._();

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Stream<DocumentSnapshot<Map<String, dynamic>>> userDoc(String uid) {
    return _db.collection('users').doc(uid).snapshots();
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> clinicDoc(String clinicId) {
    return _db.collection('clinics').doc(clinicId).snapshots();
  }

  /// A document here marks an Optsam admin. The first admin is added in the
  /// Firebase console. After that, admins add and remove admins from the app.
  Stream<DocumentSnapshot<Map<String, dynamic>>> adminDoc(String uid) {
    return _db.collection('admins').doc(uid).snapshots();
  }

  /// All clinics, newest first. Rules allow this list for Optsam admins only.
  Stream<QuerySnapshot<Map<String, dynamic>>> clinicsStream() {
    return _db
        .collection('clinics')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// All Optsam admins. Rules allow this list for Optsam admins only.
  Stream<QuerySnapshot<Map<String, dynamic>>> adminsStream() {
    return _db.collection('admins').orderBy('email').snapshots();
  }

  /// Creates a clinic request with status "pending" and links the signed-in
  /// user to it. Optsam admins approve or reject it in the admin screen.
  Future<void> requestAccess({
    required String uid,
    required String email,
    required String clinicName,
    required String clinicPlace,
    required String doctorName,
  }) async {
    final clinicRef = _db.collection('clinics').doc();
    await clinicRef.set({
      'name': clinicName.trim(),
      'place': clinicPlace.trim(),
      'doctorName': doctorName.trim(),
      'ownerUid': uid,
      'ownerEmail': email,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
    await _db.collection('users').doc(uid).set({
      'email': email,
      'clinicId': clinicRef.id,
      'role': 'owner',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Approves or rejects a clinic request. Rules allow this for Optsam
  /// admins only, and only these three fields can change.
  Future<void> reviewClinic({
    required String clinicId,
    required bool approve,
    required String adminUid,
  }) {
    return _db.collection('clinics').doc(clinicId).update({
      'status': approve ? 'approved' : 'rejected',
      'reviewedBy': adminUid,
      'reviewedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Adds an Optsam admin. The account must already exist in Firebase
  /// Authentication. Rules allow this for Optsam admins only.
  Future<void> addAdmin({
    required String uid,
    required String email,
    required String addedBy,
  }) {
    return _db.collection('admins').doc(uid.trim()).set({
      'email': email.trim().toLowerCase(),
      'addedBy': addedBy,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Removes another Optsam admin. Rules block removing your own access.
  Future<void> removeAdmin(String uid) {
    return _db.collection('admins').doc(uid).delete();
  }

  /// Removes a clinic and its patient records. Optsam admins only.
  Future<void> removeClinic(String clinicId) {
    return _db.collection('clinics').doc(clinicId).delete();
  }
}
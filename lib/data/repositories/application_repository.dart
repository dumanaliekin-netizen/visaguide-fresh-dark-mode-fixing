import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:visaguide/data/models/application.dart';

class ApplicationRepository {
  final FirebaseFirestore _firestore;

  const ApplicationRepository(this._firestore);

  CollectionReference<Map<String, dynamic>> _applicationsRef(String userId) =>
      _firestore.collection('users').doc(userId).collection('applications');

  Stream<Application?> watchApplication(String userId, String appId) {
    return _applicationsRef(userId)
        .doc(appId)
        .snapshots()
        .map((snap) => snap.exists ? Application.fromFirestore(snap) : null);
  }

  Stream<List<Application>> watchApplications(String userId) {
    return _applicationsRef(userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Application.fromFirestore).toList());
  }

  Future<Application> createApplication({
    required String userId,
    required String visaTypeId,
    required Map<String, bool> documentChecklist,
    DateTime? appointmentDate,
  }) async {
    final now = DateTime.now();
    final doc = await _applicationsRef(userId).add({
      'userId': userId,
      'visaTypeId': visaTypeId,
      'status': ApplicationStatus.draft.name,
      'createdAt': Timestamp.fromDate(now),
      'updatedAt': Timestamp.fromDate(now),
      'documentChecklist': documentChecklist,
      if (appointmentDate != null)
        'appointmentDate': Timestamp.fromDate(appointmentDate),
    });
    final snapshot = await doc.get();
    return Application.fromFirestore(snapshot);
  }

  Future<void> updateApplication(String userId, Application application) async {
    await _applicationsRef(userId)
        .doc(application.id)
        .update(application.copyWith(updatedAt: DateTime.now()).toFirestore());
  }

  /// Sets or clears the appointment date for an application.
  ///
  /// Passing [date] as non-null writes the timestamp. Passing null removes
  /// the field from the document entirely via [FieldValue.delete].
  Future<void> updateAppointmentDate(
    String userId,
    String applicationId,
    DateTime? date,
  ) async {
    final now = DateTime.now();
    await _applicationsRef(userId).doc(applicationId).update({
      'appointmentDate':
          date != null ? Timestamp.fromDate(date) : FieldValue.delete(),
      'updatedAt': Timestamp.fromDate(now),
    });
  }

  Future<void> deleteApplication(String userId, String applicationId) async {
    await _applicationsRef(userId).doc(applicationId).delete();
  }
}

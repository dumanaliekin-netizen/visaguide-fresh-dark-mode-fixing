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
  }) async {
    final now = DateTime.now();
    final doc = await _applicationsRef(userId).add({
      'userId': userId,
      'visaTypeId': visaTypeId,
      'status': ApplicationStatus.draft.name,
      'createdAt': Timestamp.fromDate(now),
      'updatedAt': Timestamp.fromDate(now),
      'documentChecklist': documentChecklist,
    });
    final snapshot = await doc.get();
    return Application.fromFirestore(snapshot);
  }

  Future<void> updateApplication(String userId, Application application) async {
    await _applicationsRef(userId)
        .doc(application.id)
        .update(application.copyWith(updatedAt: DateTime.now()).toFirestore());
  }

  Future<void> deleteApplication(String userId, String applicationId) async {
    await _applicationsRef(userId).doc(applicationId).delete();
  }
}

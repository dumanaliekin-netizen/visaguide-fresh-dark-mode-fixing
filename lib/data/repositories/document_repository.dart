import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:visaguide/data/models/document_submission.dart';

class DocumentRepository {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  const DocumentRepository(this._firestore, this._storage);

  CollectionReference<Map<String, dynamic>> _submissionsRef(
          String userId, String appId) =>
      _firestore
          .collection('users')
          .doc(userId)
          .collection('applications')
          .doc(appId)
          .collection('submissions');

  // Watch all submissions for an application as a map of docId → submission.
  Stream<Map<String, DocumentSubmission>> watchSubmissions(
      String userId, String appId) {
    return _submissionsRef(userId, appId).snapshots().map(
          (snap) => {
            for (final doc in snap.docs)
              doc.id: DocumentSubmission.fromFirestore(doc),
          },
        );
  }

  // Upload file to Firebase Storage and return both the download URL and storage path.
  Future<({String downloadUrl, String storagePath})> uploadToStorage(
      String userId, String appId, String docId, File file) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final ext = file.path.contains('.')
        ? file.path.split('.').last.toLowerCase()
        : 'jpg';
    final contentType = _contentType(ext);
    final ref =
        _storage.ref('documents/$userId/$appId/$docId/$timestamp.$ext');
    await ref.putFile(file, SettableMetadata(contentType: contentType));
    final downloadUrl = await ref.getDownloadURL();
    return (downloadUrl: downloadUrl, storagePath: ref.fullPath);
  }

  static String _contentType(String ext) => switch (ext) {
        'pdf' => 'application/pdf',
        'jpg' || 'jpeg' => 'image/jpeg',
        'png' => 'image/png',
        'heic' || 'heif' => 'image/heic',
        'doc' => 'application/msword',
        'docx' =>
          'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        _ => 'application/octet-stream',
      };

  // Delete every application, submission, Storage file, and user document for
  // the given user. Used by "Delete All Data" and "Delete Account" flows.
  Future<void> deleteAllUserData(String userId) async {
    final appsSnap = await _firestore
        .collection('users')
        .doc(userId)
        .collection('applications')
        .get();
    for (final appDoc in appsSnap.docs) {
      await deleteAllSubmissions(userId, appDoc.id);
      await appDoc.reference.delete();
    }
    await _firestore.collection('users').doc(userId).delete();
  }

  // Delete all submissions for an application (Storage files + Firestore docs).
  Future<void> deleteAllSubmissions(String userId, String appId) async {
    final snap = await _submissionsRef(userId, appId).get();
    for (final doc in snap.docs) {
      final storagePath = doc.data()['storagePath'] as String?;
      if (storagePath != null) {
        try {
          await _storage.ref(storagePath).delete();
        } catch (_) {}
      }
      await doc.reference.delete();
    }
  }

  // Delete a submission document and its associated Storage file.
  Future<void> deleteSubmission({
    required String userId,
    required String appId,
    required String docId,
    String? storagePath,
  }) async {
    if (storagePath != null) {
      try {
        await _storage.ref(storagePath).delete();
      } catch (_) {
        // Storage file may already be gone; proceed with Firestore cleanup.
      }
    }
    await _submissionsRef(userId, appId).doc(docId).delete();
  }

  // Create or update a submission.
  // After a successful upload, pass status == DocumentStatus.pendingVerification
  // so the Cloud Function watcher triggers AI verification.
  Future<void> saveSubmission({
    required String userId,
    required String appId,
    required String docId,
    required DocumentStatus status,
    String? storageUrl,
    String? storagePath,
    String? documentType,
    String? visaType,
    String? language,
  }) async {
    final now = FieldValue.serverTimestamp();
    final existing =
        await _submissionsRef(userId, appId).doc(docId).get();

    if (existing.exists) {
      await _submissionsRef(userId, appId).doc(docId).update({
        'status': status.name,
        if (storageUrl != null) 'storageUrl': storageUrl,
        if (storagePath != null) 'storagePath': storagePath,
        if (storageUrl != null) 'uploadedAt': now,
        if (documentType != null) 'documentType': documentType,
        if (visaType != null) 'visaType': visaType,
        if (language != null) 'language': language,
      });
    } else {
      await _submissionsRef(userId, appId).doc(docId).set({
        'documentId': docId,
        'applicationId': appId,
        'userId': userId,
        'status': status.name,
        if (storageUrl != null) 'storageUrl': storageUrl,
        if (storagePath != null) 'storagePath': storagePath,
        if (storageUrl != null) 'uploadedAt': now,
        if (documentType != null) 'documentType': documentType,
        if (visaType != null) 'visaType': visaType,
        if (language != null) 'language': language,
        'createdAt': now,
      });
    }
  }
}

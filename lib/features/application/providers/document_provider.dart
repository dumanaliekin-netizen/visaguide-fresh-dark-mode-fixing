import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:visaguide/data/models/document_submission.dart';
import 'package:visaguide/data/repositories/document_repository.dart';
import 'package:visaguide/features/auth/providers/auth_provider.dart';
import 'package:visaguide/shared/providers/language_provider.dart';

final documentRepositoryProvider = Provider<DocumentRepository>(
  (ref) => DocumentRepository(FirebaseFirestore.instance, FirebaseStorage.instance),
);

/// Watches all document submissions for an application.
/// Returns a map of docId → DocumentSubmission.
final documentSubmissionsProvider =
    StreamProvider.family<Map<String, DocumentSubmission>, String>((ref, appId) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return const Stream.empty();
  return ref.watch(documentRepositoryProvider).watchSubmissions(user.uid, appId);
});

/// AsyncNotifier that handles uploading a document image and triggering AI verification.
class DocumentUploader extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> upload({
    required String appId,
    required String docId,
    required File file,
    required String documentType,
    required String visaType,
  }) async {
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) throw Exception('Not authenticated');
    final lang = ref.read(languageProvider);
    state = const AsyncLoading();
    try {
      final repo = ref.read(documentRepositoryProvider);
      final (:downloadUrl, :storagePath) =
          await repo.uploadToStorage(user.uid, appId, docId, file);
      await repo.saveSubmission(
        userId: user.uid,
        appId: appId,
        docId: docId,
        status: DocumentStatus.pendingVerification,
        storageUrl: downloadUrl,
        storagePath: storagePath,
        documentType: documentType,
        visaType: visaType,
        language: lang,
      );
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<void> delete({
    required String appId,
    required String docId,
    String? storagePath,
  }) async {
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) throw Exception('Not authenticated');
    state = const AsyncLoading();
    try {
      final repo = ref.read(documentRepositoryProvider);
      await repo.deleteSubmission(
        userId: user.uid,
        appId: appId,
        docId: docId,
        storagePath: storagePath,
      );
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}

final documentUploaderProvider =
    AsyncNotifierProvider<DocumentUploader, void>(DocumentUploader.new);

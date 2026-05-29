import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:visaguide/data/models/application.dart';
import 'package:visaguide/data/visa_requirements.dart';
import 'package:visaguide/features/application/providers/document_provider.dart';
import 'package:visaguide/features/auth/providers/auth_provider.dart';
import 'package:visaguide/features/home/providers/home_provider.dart';

// Creates an application and returns it. Throws on failure.
// Usage: ref.read(applicationCreatorProvider.notifier).create(visaTypeId)
class ApplicationCreator extends AsyncNotifier<Application?> {
  @override
  FutureOr<Application?> build() => null;

  Future<Application> create(
    String visaTypeId, {
    DateTime? appointmentDate,
  }) async {
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) throw Exception('Not authenticated');

    // Build documentChecklist from visa_requirements
    final requirement = visaRequirements.firstWhere(
      (r) => r.visaTypeId == visaTypeId,
      orElse: () => throw Exception('Unknown visa type: $visaTypeId'),
    );
    final checklist = {
      for (final doc in requirement.documents) doc.id: false,
    };

    state = const AsyncLoading();
    final app = await ref
        .read(applicationRepositoryProvider)
        .createApplication(
          userId: user.uid,
          visaTypeId: visaTypeId,
          documentChecklist: checklist,
          appointmentDate: appointmentDate,
        );
    state = AsyncData(app);
    return app;
  }
}

final applicationCreatorProvider =
    AsyncNotifierProvider<ApplicationCreator, Application?>(ApplicationCreator.new);

/// Watches a single application by its Firestore document ID.
final singleApplicationProvider = StreamProvider.family<Application?, String>((ref, appId) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return const Stream.empty();
  return ref.watch(applicationRepositoryProvider).watchApplication(user.uid, appId);
});

/// Deletes an application and all its uploaded documents.
class ApplicationDeleter extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> delete(String appId) async {
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) throw Exception('Not authenticated');
    state = const AsyncLoading();
    try {
      await ref.read(documentRepositoryProvider).deleteAllSubmissions(user.uid, appId);
      await ref.read(applicationRepositoryProvider).deleteApplication(user.uid, appId);
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}

final applicationDeleterProvider =
    AsyncNotifierProvider<ApplicationDeleter, void>(ApplicationDeleter.new);

/// Sets or clears the appointment date on an existing application.
///
/// Usage:
///   // set a date
///   await ref.read(appointmentDateUpdaterProvider.notifier).setDate(appId, someDate);
///   // clear the date
///   await ref.read(appointmentDateUpdaterProvider.notifier).setDate(appId, null);
class AppointmentDateUpdater extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> setDate(String appId, DateTime? date) async {
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) throw Exception('Not authenticated');
    state = const AsyncLoading();
    try {
      await ref
          .read(applicationRepositoryProvider)
          .updateAppointmentDate(user.uid, appId, date);
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}

final appointmentDateUpdaterProvider =
    AsyncNotifierProvider<AppointmentDateUpdater, void>(AppointmentDateUpdater.new);

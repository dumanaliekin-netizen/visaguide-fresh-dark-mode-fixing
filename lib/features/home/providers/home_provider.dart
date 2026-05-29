import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:visaguide/data/models/application.dart';
import 'package:visaguide/data/repositories/application_repository.dart';
import 'package:visaguide/features/auth/providers/auth_provider.dart';

final applicationRepositoryProvider = Provider<ApplicationRepository>(
  (ref) => ApplicationRepository(FirebaseFirestore.instance),
);

final applicationsProvider = StreamProvider<List<Application>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return const Stream.empty();
  return ref.watch(applicationRepositoryProvider).watchApplications(user.uid);
});

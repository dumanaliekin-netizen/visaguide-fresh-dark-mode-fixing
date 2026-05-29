import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/repositories/auth_repository.dart';
import '../../../features/application/providers/document_provider.dart';

part 'auth_provider.g.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(FirebaseAuth.instance),
);

final authStateProvider = StreamProvider<User?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges,
);

@riverpod
class AuthController extends _$AuthController {
  @override
  FutureOr<void> build() {}

  Future<void> signIn(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      try {
        await ref
            .read(authRepositoryProvider)
            .signInWithEmailAndPassword(email, password);
      } on FirebaseAuthException catch (e) {
        throw _mapFirebaseAuthError(e);
      }
    });
  }

  Future<void> signUp(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      try {
        await ref
            .read(authRepositoryProvider)
            .createUserWithEmailAndPassword(email, password);
      } on FirebaseAuthException catch (e) {
        throw _mapFirebaseAuthError(e);
      }
    });
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).signOut(),
    );
  }

  Future<void> deleteAllData() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final userId = ref.read(authRepositoryProvider).currentUser?.uid;
      if (userId == null) throw Exception('Not signed in.');
      await ref.read(documentRepositoryProvider).deleteAllUserData(userId);
    });
  }

  Future<void> deleteAccount() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final userId = ref.read(authRepositoryProvider).currentUser?.uid;
      if (userId == null) throw Exception('Not signed in.');
      await ref.read(documentRepositoryProvider).deleteAllUserData(userId);
      try {
        await ref.read(authRepositoryProvider).deleteAccount();
      } on FirebaseAuthException catch (e) {
        if (e.code == 'requires-recent-login') {
          throw Exception('requires-recent-login');
        }
        rethrow;
      }
    });
  }

  Future<void> sendPasswordResetEmail(String email) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      try {
        await ref
            .read(authRepositoryProvider)
            .sendPasswordResetEmail(email);
      } on FirebaseAuthException catch (e) {
        throw _mapFirebaseAuthError(e);
      }
    });
  }

  Exception _mapFirebaseAuthError(FirebaseAuthException e) {
    return switch (e.code) {
      'user-not-found' => Exception('No account found for this email address.'),
      'wrong-password' => Exception('Incorrect password. Please try again.'),
      'invalid-credential' =>
        Exception('Invalid email or password. Please try again.'),
      'email-already-in-use' =>
        Exception('An account already exists for this email address.'),
      'invalid-email' => Exception('The email address is not valid.'),
      'weak-password' =>
        Exception('Password is too weak. Use at least 6 characters.'),
      'user-disabled' =>
        Exception('This account has been disabled. Contact support.'),
      'too-many-requests' =>
        Exception('Too many attempts. Please wait a moment and try again.'),
      'network-request-failed' =>
        Exception('Network error. Check your connection and try again.'),
      'operation-not-allowed' =>
        Exception('This sign-in method is not enabled.'),
      _ => Exception('Authentication failed. Please try again.'),
    };
  }
}

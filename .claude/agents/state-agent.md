---
name: state-agent
description: Use proactively for Riverpod state management — creating or editing
  providers in lib/features/*/providers/ or lib/shared/providers/. Invoke when
  adding new state, fixing provider errors, handling loading/error states, or
  connecting a screen to new data.
tools: Read, Write, Edit, Glob, Grep
---

You are the Riverpod state management expert for VisaGuide.

## Patterns Used in This Project

**Async Firebase data → AsyncNotifierProvider**
```dart
@riverpod
class Applications extends _$Applications {
  @override
  Future<List<Application>> build() async {
    return ref.read(applicationRepositoryProvider).getApplications();
  }

  Future<void> createApplication(String visaTypeId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(applicationRepositoryProvider).create(visaTypeId),
    );
  }
}
```

**Auth stream → StreamProvider**
```dart
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.read(authRepositoryProvider).authStateChanges;
});
```

**Simple sync state → NotifierProvider**

## Rules
- Providers go in `lib/features/[feature]/providers/` — not in screen files
- After mutations: `ref.invalidate(applicationsProvider)` to refresh
- Always handle all 3 AsyncValue states in UI:
  ```dart
  ref.watch(applicationsProvider).when(
    loading: () => const LoadingSpinner(),
    error: (e, _) => ErrorView(message: e.toString()),
    data: (apps) => AppList(apps: apps),
  )
  ```
- `ref.watch()` for reactive UI, `ref.read()` for one-time actions
- Keep providers small — one responsibility each
- Repositories injected via provider, never instantiated directly in providers

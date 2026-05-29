import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:visaguide/features/application/screens/all_applications_screen.dart';
import 'package:visaguide/features/application/screens/application_detail_screen.dart';
import 'package:visaguide/features/application/screens/document_detail_screen.dart';
import 'package:visaguide/features/application/screens/new_application_screen.dart';
import 'package:visaguide/features/application/screens/schengen_country_select_screen.dart';
import 'package:visaguide/features/auth/screens/sign_in_screen.dart';
import 'package:visaguide/features/auth/screens/sign_up_screen.dart';
import 'package:visaguide/features/auth/screens/welcome_screen.dart';
import 'package:visaguide/features/documents/screens/documents_screen.dart';
import 'package:visaguide/features/home/screens/home_screen.dart';
import 'package:visaguide/features/profile/screens/privacy_policy_screen.dart';
import 'package:visaguide/features/profile/screens/profile_screen.dart';
import 'package:visaguide/features/shell/shell_screen.dart';
import 'package:visaguide/features/verification/screens/verification_result_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/welcome',
    routes: [
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/sign-up',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/privacy-policy',
        builder: (context, state) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: '/schengen-select',
        builder: (context, state) => const SchengenCountrySelectScreen(),
      ),
      GoRoute(
        path: '/application/new',
        builder: (context, state) => const NewApplicationScreen(),
      ),
      GoRoute(
        path: '/application/:id',
        builder: (context, state) => ApplicationDetailScreen(
          id: state.pathParameters['id']!,
        ),
        routes: [
          GoRoute(
            path: 'document/:docId',
            builder: (context, state) => DocumentDetailScreen(
              applicationId: state.pathParameters['id']!,
              docId: state.pathParameters['docId']!,
            ),
          ),
          GoRoute(
            path: 'verify/:docId',
            builder: (context, state) => VerificationResultScreen(
              applicationId: state.pathParameters['id']!,
              docId: state.pathParameters['docId']!,
            ),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ShellScreen(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/applications',
                builder: (context, state) => const AllApplicationsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/documents',
                builder: (context, state) => const DocumentsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

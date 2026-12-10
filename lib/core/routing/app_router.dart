import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers/auth_provider.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/home/app_shell.dart';
import '../../features/emergency/emergency_screen.dart';
import '../../features/profile/profile_screen.dart';

// ═══════════════════════════════════════════════════════════════════════════
// GoRouter ↔ Supabase Auth Bridge
// ═══════════════════════════════════════════════════════════════════════════

/// Converts the Supabase auth stream into a [ChangeNotifier] so GoRouter
/// can reactively re-evaluate its redirect logic on auth state changes.
class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<AuthState> _subscription;

  GoRouterRefreshStream(Stream<AuthState> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Onboarding State
// ═══════════════════════════════════════════════════════════════════════════

/// Key used in flutter_secure_storage to track onboarding completion.
const kOnboardingCompleteKey = 'has_seen_onboarding';

/// Tracks whether the user has completed onboarding.
/// Loaded at startup and updated when onboarding is completed.
class OnboardingStatusNotifier extends StateNotifier<bool> {
  OnboardingStatusNotifier() : super(false) {
    _load();
  }

  final _storage = const FlutterSecureStorage();

  Future<void> _load() async {
    final value = await _storage.read(key: kOnboardingCompleteKey);
    if (mounted) {
      state = value == 'true';
    }
  }

  Future<void> complete() async {
    await _storage.write(key: kOnboardingCompleteKey, value: 'true');
    if (mounted) {
      state = true;
    }
  }
}

final onboardingStatusProvider =
    StateNotifierProvider<OnboardingStatusNotifier, bool>((ref) {
      return OnboardingStatusNotifier();
    });

// ═══════════════════════════════════════════════════════════════════════════
// Router Configuration
// ═══════════════════════════════════════════════════════════════════════════

/// Routes that do NOT require authentication.
const _publicPaths = {'/login', '/register', '/onboarding', '/emergency'};

/// MindMentor navigation with auth + onboarding redirect guards.
final routerProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  // Watch onboarding + auth state — triggers router refresh when it changes
  final hasSeenOnboarding = ref.watch(onboardingStatusProvider);
  final isGuest = ref.watch(guestModeProvider);
  final authState = ref.watch(authStateProvider).valueOrNull;
  final isLoggedIn = authState?.session != null;

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    debugLogDiagnostics: false,

    // Re-evaluate redirects whenever auth state changes
    refreshListenable: GoRouterRefreshStream(
      ref.read(authServiceProvider).authStateChanges,
    ),

    // ── Auth + Onboarding Redirect Guard ─────────────────────
    redirect: (context, state) {
      final isLoggedInOrGuest = isLoggedIn || isGuest;
      final currentPath = state.uri.path;

      // Emergency is ALWAYS accessible — critical safety feature
      if (currentPath == '/emergency') return null;

      // Check onboarding status
      final seenOnboarding = hasSeenOnboarding;

      // First-time user: redirect to onboarding
      if (!seenOnboarding &&
          !isLoggedInOrGuest &&
          currentPath != '/onboarding') {
        return '/onboarding';
      }

      // Not logged in → force to login (unless already on a public page)
      if (!isLoggedInOrGuest && !_publicPaths.contains(currentPath)) {
        return '/login';
      }

      // Logged in/guest but on auth/onboarding pages → redirect to home
      if (isLoggedInOrGuest &&
          (currentPath == '/login' ||
              currentPath == '/register' ||
              currentPath == '/onboarding')) {
        return '/';
      }

      return null; // No redirect needed
    },

    routes: [
      // ── Onboarding Route ───────────────────────────────────
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const OnboardingScreen(),
          transitionsBuilder: (context, animation, _, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),

      // ── Auth Routes (No Bottom Nav) ────────────────────────
      GoRoute(
        path: '/login',
        name: 'login',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const LoginScreen(),
          transitionsBuilder: (context, animation, _, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const RegisterScreen(),
          transitionsBuilder: (context, animation, _, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),

      // ── Protected App Shell Routes ─────────────────────────
      GoRoute(
        path: '/',
        name: 'home',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: AppShell(initialIndex: 0)),
      ),
      GoRoute(
        path: '/chat',
        name: 'chat',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: AppShell(initialIndex: 1)),
      ),
      GoRoute(
        path: '/library',
        name: 'library',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: AppShell(initialIndex: 2)),
      ),
      GoRoute(
        path: '/support',
        name: 'support',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: AppShell(initialIndex: 3)),
      ),
      GoRoute(
        path: '/insights',
        name: 'insights',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: AppShell(initialIndex: 2)),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const ProfileScreen(),
          transitionsBuilder: (context, animation, _, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),

      // ── Emergency Route (Full Screen, Always Accessible) ───
      GoRoute(
        path: '/emergency',
        name: 'emergency',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const EmergencyScreen(),
          transitionsBuilder: (context, animation, _, child) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeInOut,
              ),
              child: child,
            );
          },
        ),
      ),
    ],
  );
});

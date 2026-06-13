import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/otp_verification_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/community/presentation/screens/community_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/main_shell/presentation/screens/main_shell_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/rewards/presentation/screens/rewards_screen.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/trips/presentation/screens/trips_screen.dart';
import '../../features/trips/presentation/screens/trip_planner_form_screen.dart';
import '../../features/trips/presentation/screens/trip_results_screen.dart';
import '../../features/trips/domain/entities/trip_plan.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/emergency_contacts_screen.dart';
import 'app_routes.dart';

/// MARVIZ AI's router configuration.
///
/// Structure:
/// - Standalone routes (splash, auth screens) live at the top level
/// - Main app routes are inside a [StatefulShellRoute] that provides the
///   persistent bottom navigation bar
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    routes: [
      // ---- Standalone routes (no bottom nav) ----
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        name: 'signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.otpVerification,
        name: 'otp-verification',
        builder: (context, state) => const OtpVerificationScreen(),
      ),
        GoRoute(
          path: AppRoutes.tripPlanner,
          name: 'trip-planner',
          builder: (context, state) => const TripPlannerFormScreen(),
        ),
        GoRoute(
        path: AppRoutes.tripResults,
        name: 'trip-results',
        builder: (context, state) {
          final trip = state.extra as TripPlan;
          return TripResultsScreen(trip: trip);
        },
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        name: 'edit-profile',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.emergencyContacts,
        name: 'emergency-contacts',
        builder: (context, state) => const EmergencyContactsScreen(),
      ),

      // ---- Main app — wrapped in StatefulShellRoute for bottom nav ----
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScreen(navigationShell: navigationShell);
        },
        branches: [
          // Branch 0: Home
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                name: 'home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          // Branch 1: Trips
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.trips,
                name: 'trips',
                builder: (context, state) => const TripsScreen(),
              ),
            ],
          ),
          // Branch 2: Community
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.community,
                name: 'community',
                builder: (context, state) => const CommunityScreen(),
              ),
            ],
          ),
          // Branch 3: Rewards
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.rewards,
                name: 'rewards',
                builder: (context, state) => const RewardsScreen(),
              ),
            ],
          ),
          // Branch 4: Profile
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                name: 'profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Route not found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(state.error?.toString() ?? 'Unknown error'),
          ],
        ),
      ),
    ),
  );
});
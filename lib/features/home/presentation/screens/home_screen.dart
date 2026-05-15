import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../widgets/weekly_stats_section.dart';
import '../widgets/upcoming_trips_section.dart';


import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../widgets/bike_connection_card.dart';
import '../widgets/home_header.dart';
import '../widgets/quick_actions_grid.dart';
import '../widgets/speedometer_card.dart';

/// MARVIZ AI Home Dashboard.
///
/// Built in chunks:
/// - ✅ Chunk 2: Header (greeting, avatar, notification bell)
/// - ✅ Chunk 3: Bike Connection Card
/// - ✅ Chunk 4: Speedometer Card with live dial
/// - ✅ Chunk 5: Quick Actions Grid (5 buttons)
/// - Chunk 6: Weekly Stats horizontal scroll
/// - Chunk 7: Upcoming Trips section
/// - Chunk 8: Subscription Banner
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _onAvatarTapped(BuildContext context) {
    context.go(AppRoutes.profile);
  }

  void _onNotificationTapped(BuildContext context) {
    _showComingSoon(context, 'Notifications');
  }

  void _onStartRidePressed(BuildContext context) {
    _showComingSoon(context, 'Ride tracking');
  }

  void _onPlanTripPressed(BuildContext context) {
    context.go(AppRoutes.trips);
  }

  void _onNearbyPetrolPressed(BuildContext context) {
    _showComingSoon(context, 'Nearby petrol bunks');
  }

  void _onSosPressed(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.danger, width: 1.5),
        ),
        title: Row(
          children: [
            const Icon(Icons.emergency_rounded, color: AppColors.danger, size: 28),
            const SizedBox(width: 12),
            Text(
              'SOS',
              style: AppTextStyles.titleLarge.copyWith(
                color: AppColors.danger,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
        content: Text(
          'Emergency alert system will activate auto SOS, share live location, and notify emergency contacts. Coming soon.',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'GOT IT',
              style: AppTextStyles.labelMedium.copyWith(
                color: AppColors.primaryNeon,
                letterSpacing: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onHotelBookingPressed(BuildContext context) {
    _showComingSoon(context, 'Hotel booking');
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature coming soon'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _onViewAllTrips(BuildContext context) {
    context.go(AppRoutes.trips);
  }

  void _onTripTapped(BuildContext context, String tripId) {
    _showComingSoon(context, 'Trip details');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProfileProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: userAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primaryNeon),
          ),
          error: (e, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Failed to load profile: $e',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.error,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          data: (user) {
            if (user == null) {
              return const Center(
                child: Text(
                  'No user data',
                  style: TextStyle(color: AppColors.textPrimary),
                ),
              );
            }

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Chunk 2: Header
                  HomeHeader(
                    user: user,
                    onAvatarTap: () => _onAvatarTapped(context),
                    onNotificationTap: () => _onNotificationTapped(context),
                  ),

                  const SizedBox(height: 8),

                  // Chunk 3: Bike Connection Card
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: BikeConnectionCard(user: user),
                  ),

                  const SizedBox(height: 20),

                  // Chunk 4: Speedometer Card
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: SpeedometerCard(
                      currentSpeed: 0,
                      avgSpeed: null,
                      maxSpeed: null,
                      overspeedCount: 0,
                      onRidePressed: () => _onStartRidePressed(context),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Chunk 5: Quick Actions Grid
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: QuickActionsGrid(
                      onStartRide: () => _onStartRidePressed(context),
                      onPlanTrip: () => _onPlanTripPressed(context),
                      onNearbyPetrol: () => _onNearbyPetrolPressed(context),
                      onSosEmergency: () => _onSosPressed(context),
                      onHotelBooking: () => _onHotelBookingPressed(context),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Chunk 6: Weekly Stats Section
                  const WeeklyStatsSection(),

                  const SizedBox(height: 28),

                  // Chunk 7: Upcoming Trips Section
                  UpcomingTripsSection(
                    onViewAllTapped: () => _onViewAllTrips(context),
                    onTripTapped: (tripId) => _onTripTapped(context, tripId),
                  ),

                  const SizedBox(height: 28),

                  // Placeholder for remaining chunk (8)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _NextChunksPlaceholder(),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Temporary placeholder for chunks 6-8. Will be removed when complete.
class _NextChunksPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(
            Icons.construction_rounded,
            size: 32,
            color: AppColors.primaryNeon.withValues(alpha: 0.6),
          ),
          const SizedBox(height: 8),
          Text(
            'Subscription Banner Coming Next',
            style: AppTextStyles.labelMedium.copyWith(
              color: AppColors.primaryNeon,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }
}
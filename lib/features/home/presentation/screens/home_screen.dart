import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../widgets/bike_connection_card.dart';
import '../widgets/home_header.dart';
import '../widgets/speedometer_card.dart';

/// MARVIZ AI Home Dashboard.
///
/// Built in chunks:
/// - ✅ Chunk 2: Header (greeting, avatar, notification bell)
/// - ✅ Chunk 3: Bike Connection Card
/// - ✅ Chunk 4: Speedometer Card with live dial
/// - Chunk 5: Quick Actions Grid
/// - Chunk 6: Weekly Stats horizontal scroll
/// - Chunk 7: Upcoming Trips section
/// - Chunk 8: Subscription Banner
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _onAvatarTapped(BuildContext context) {
    context.go(AppRoutes.profile);
  }

  void _onNotificationTapped(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notifications coming soon'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _onStartRidePressed(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ride tracking coming soon'),
        duration: Duration(seconds: 2),
      ),
    );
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

                  const SizedBox(height: 24),

                  // Placeholder for remaining chunks (5-8)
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

/// Temporary placeholder for chunks 5-8. Will be removed when complete.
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
            'MORE COMING SOON',
            style: AppTextStyles.labelMedium.copyWith(
              color: AppColors.primaryNeon,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Quick actions, weekly stats, and trips next.',
            style: AppTextStyles.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
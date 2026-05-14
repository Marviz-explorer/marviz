import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('PROFILE'),
        titleTextStyle: AppTextStyles.titleLarge.copyWith(letterSpacing: 2),
      ),
      body: userAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primaryNeon),
        ),
        error: (e, _) => Center(
          child: Text(
            'Error: $e',
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.error),
          ),
        ),
        data: (user) {
          if (user == null) return const SizedBox.shrink();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 24),
                // Avatar with neon glow
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primaryNeon,
                      width: 3,
                    ),
                    boxShadow: AppColors.neonGlow(intensity: 0.8, radius: 20),
                  ),
                  child: ClipOval(
                    child: Container(
                      color: AppColors.backgroundCard,
                      alignment: Alignment.center,
                      child: Text(
                        user.name.isNotEmpty
                            ? user.name[0].toUpperCase()
                            : 'R',
                        style: AppTextStyles.displayLarge.copyWith(
                          color: AppColors.primaryNeon,
                          fontSize: 48,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  user.name.toUpperCase(),
                  style: AppTextStyles.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: AppTextStyles.bodyMedium,
                ),
                const SizedBox(height: 32),

                // Bike info card
                _InfoCard(
                  icon: Icons.motorcycle_rounded,
                  title: 'YOUR RIDE',
                  rows: [
                    _InfoRow(label: 'Bike', value: user.bikeName),
                    _InfoRow(label: 'Mileage', value: '${user.bikeMileage} km/L'),
                    _InfoRow(
                      label: 'Fuel Tank',
                      value: '${user.fuelTankCapacity} L',
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Personal info card
                _InfoCard(
                  icon: Icons.person_outline_rounded,
                  title: 'PERSONAL INFO',
                  rows: [
                    _InfoRow(label: 'Age', value: '${user.age}'),
                    _InfoRow(label: 'Phone', value: user.phone),
                  ],
                ),
                const SizedBox(height: 16),

                // Stats card
                _InfoCard(
                  icon: Icons.bar_chart_rounded,
                  title: 'YOUR STATS',
                  rows: [
                    _InfoRow(
                      label: 'Total Rides',
                      value: '${user.totalRides}',
                    ),
                    _InfoRow(
                      label: 'Total Distance',
                      value: '${user.totalDistanceKm.toStringAsFixed(1)} km',
                    ),
                    _InfoRow(
                      label: 'Ride Points',
                      value: '${user.ridePoints}',
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Logout button
                AppPrimaryButton(
                  label: 'Log Out',
                  icon: Icons.logout_rounded,
                  onPressed: () async {
                    await ref.read(authRepositoryProvider).signOut();
                    if (context.mounted) {
                      context.go(AppRoutes.login);
                    }
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<_InfoRow> rows;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.primaryNeon),
              const SizedBox(width: 8),
              Text(
                title,
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.primaryNeon,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...rows,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.bodyMedium,
          ),
          Text(
            value,
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
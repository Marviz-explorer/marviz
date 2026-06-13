import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';

/// Profile tab — rider's account home.
///
/// Shows avatar, identity, edit/contacts entry points, then the three
/// info cards (Bike, Personal, Stats). Logout pinned at the bottom.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _onLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => _LogoutDialog(),
    );
    if (confirmed == true) {
      await ref.read(authRepositoryProvider).signOut();
      if (context.mounted) {
        context.go(AppRoutes.login);
      }
    }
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
                'Something went wrong loading your profile.\n\n$e',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.error),
              ),
            ),
          ),
          data: (user) {
            if (user == null) return const SizedBox.shrink();

            return ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              children: [
                _Header(),
                const SizedBox(height: 22),

                // Avatar + name + email
                _IdentityBlock(
                  name: user.name,
                  email: user.email,
                ),
                const SizedBox(height: 22),

                // Action row — edit profile + emergency contacts
                Row(
                  children: [
                    Expanded(
                      child: _ActionTile(
                        icon: Icons.edit_rounded,
                        label: 'EDIT PROFILE',
                        sub: 'Name, age, bike',
                        onTap: () => context.push(AppRoutes.editProfile),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ActionTile(
                        icon: Icons.shield_rounded,
                        label: 'EMERGENCY',
                        sub: 'SOS contacts',
                        accent: AppColors.danger,
                        onTap: () => context.push(AppRoutes.emergencyContacts),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                _SectionLabel('YOUR RIDE'),
                const SizedBox(height: 10),
                _InfoCard(
                  rows: [
                    _InfoRow(label: 'Bike', value: user.bikeName),
                    _InfoRow(
                        label: 'Mileage',
                        value: '${user.bikeMileage} km/L'),
                    _InfoRow(
                        label: 'Fuel Tank',
                        value: '${user.fuelTankCapacity} L'),
                  ],
                ),
                const SizedBox(height: 18),

                _SectionLabel('PERSONAL INFO'),
                const SizedBox(height: 10),
                _InfoCard(
                  rows: [
                    _InfoRow(label: 'Age', value: '${user.age}'),
                    _InfoRow(label: 'Phone', value: user.phone),
                  ],
                ),
                const SizedBox(height: 18),

                _SectionLabel('YOUR STATS'),
                const SizedBox(height: 10),
                _InfoCard(
                  rows: [
                    _InfoRow(
                        label: 'Total Rides',
                        value: '${user.totalRides}'),
                    _InfoRow(
                      label: 'Total Distance',
                      value:
                          '${user.totalDistanceKm.toStringAsFixed(1)} km',
                    ),
                    _InfoRow(
                        label: 'Ride Points',
                        value: '${user.ridePoints}'),
                  ],
                ),
                const SizedBox(height: 28),

                _LogoutButton(onTap: () => _onLogout(context, ref)),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ============================================================
// Pieces
// ============================================================

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 4,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primaryNeon,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('PROFILE', style: AppTextStyles.headlineSmall),
              const SizedBox(height: 2),
              Text(
                'Your rider identity.',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
        ),
        Icon(
          Icons.person_outline_rounded,
          color: AppColors.primaryNeon.withValues(alpha: 0.7),
          size: 26,
        ),
      ],
    );
  }
}

class _IdentityBlock extends StatelessWidget {
  final String name;
  final String email;
  const _IdentityBlock({required this.name, required this.email});

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'R';
    return Column(
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.primaryNeon, width: 2.5),
            boxShadow: AppColors.neonGlow(intensity: 0.6, radius: 16),
          ),
          child: ClipOval(
            child: Container(
              color: AppColors.backgroundCard,
              alignment: Alignment.center,
              child: Text(
                initial,
                style: AppTextStyles.displayLarge.copyWith(
                  color: AppColors.primaryNeon,
                  fontSize: 42,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          name.isEmpty ? 'RIDER' : name.toUpperCase(),
          style: AppTextStyles.headlineSmall.copyWith(letterSpacing: 1.5),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          email,
          style: AppTextStyles.bodySmall,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

/// Tappable tile for top-of-profile actions (Edit / Emergency).
class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sub;
  final Color? accent;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    required this.sub,
    required this.onTap,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final c = accent ?? AppColors.primaryNeon;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.backgroundCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: c.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 20, color: c),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: AppTextStyles.labelMedium.copyWith(
                        color: c, letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sub,
                      style: AppTextStyles.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.textTertiary.withValues(alpha: 0.7),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
            color: AppColors.primaryNeon,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: AppTextStyles.labelMedium.copyWith(
            color: AppColors.primaryNeon,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<_InfoRow> rows;
  const _InfoCard({required this.rows});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i < rows.length - 1)
              const Divider(height: 1, color: AppColors.border),
          ],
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
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodyMedium),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Subtle outlined logout button — destructive action shouldn't shout.
class _LogoutButton extends StatelessWidget {
  final VoidCallback onTap;
  const _LogoutButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.danger.withValues(alpha: 0.5),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.logout_rounded,
                  size: 18, color: AppColors.danger),
              const SizedBox(width: 10),
              Text(
                'LOG OUT',
                style: AppTextStyles.labelLarge.copyWith(
                  color: AppColors.danger,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Confirmation dialog before signing out.
class _LogoutDialog extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.backgroundCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Log out?',
              style: AppTextStyles.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'You\'ll need to sign in again to access your account.',
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(
                      'CANCEL',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.textSecondary,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.danger,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(true),
                    child: Text(
                      'LOG OUT',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: Colors.white,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../auth/domain/entities/user_model.dart';

/// Home screen header — greeting row with avatar, name, and notification bell.
///
/// Tappable elements:
/// - Avatar → navigates to Profile tab (handled by parent)
/// - Bell → notification panel (placeholder for now)
class HomeHeader extends ConsumerWidget {
  final UserModel user;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onNotificationTap;
  final bool hasNotifications;

  const HomeHeader({
    super.key,
    required this.user,
    this.onAvatarTap,
    this.onNotificationTap,
    this.hasNotifications = true,
  });

  String _firstName() {
    final parts = user.name.trim().split(' ');
    return parts.first;
  }

  String _avatarInitial() {
    if (user.name.isEmpty) return 'R';
    return user.name[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          // Avatar with neon glow ring
          GestureDetector(
            onTap: onAvatarTap,
            child: _AvatarWithRing(initial: _avatarInitial()),
          ),
          const SizedBox(width: 14),

          // Greeting text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hi, ${_firstName()}',
                  style: AppTextStyles.headlineSmall.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'READY TO RIDE',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.primaryNeon,
                    letterSpacing: 2.5,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          // Notification bell
          _NotificationBell(
            hasUnread: hasNotifications,
            onTap: onNotificationTap,
          ),
        ],
      ),
    );
  }
}

/// Circular avatar with an orange neon glow ring.
class _AvatarWithRing extends StatelessWidget {
  final String initial;

  const _AvatarWithRing({required this.initial});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.primaryNeon,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryNeon.withValues(alpha: 0.4),
            blurRadius: 12,
            spreadRadius: 0,
          ),
        ],
      ),
      child: ClipOval(
        child: Container(
          color: AppColors.backgroundCard,
          alignment: Alignment.center,
          child: Text(
            initial,
            style: const TextStyle(
              color: AppColors.primaryNeon,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              fontFamily: 'Audiowide',
            ),
          ),
        ),
      ),
    );
  }
}

/// Notification bell with an optional unread dot indicator.
class _NotificationBell extends StatelessWidget {
  final bool hasUnread;
  final VoidCallback? onTap;

  const _NotificationBell({
    required this.hasUnread,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.backgroundCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.border,
            width: 1,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Icon(
              Icons.notifications_outlined,
              size: 22,
              color: AppColors.textPrimary,
            ),
            if (hasUnread)
              Positioned(
                top: 10,
                right: 12,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.primaryNeon,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryNeon.withValues(alpha: 0.6),
                        blurRadius: 4,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
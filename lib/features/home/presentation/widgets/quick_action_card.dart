import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// A single tappable action card used in the Quick Actions grid.
///
/// Two visual variants:
/// - Standard (orange icon) — used for Start Ride, Plan Trip, etc.
/// - Danger (red icon + red tint) — used for SOS Emergency only
///
/// On tap, the card animates with a subtle scale + glow effect.
class QuickActionCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isDanger;
  final bool isWide;

  const QuickActionCard({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
    this.isDanger = false,
    this.isWide = false,
  });

  @override
  State<QuickActionCard> createState() => _QuickActionCardState();
}

class _QuickActionCardState extends State<QuickActionCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final accentColor = widget.isDanger
        ? AppColors.danger
        : AppColors.primaryNeon;

    final glowColor = widget.isDanger
        ? AppColors.danger.withValues(alpha: 0.25)
        : AppColors.primaryNeon.withValues(alpha: 0.15);

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: widget.isWide ? 18 : 22,
          ),
          decoration: BoxDecoration(
            gradient: widget.isDanger
                ? LinearGradient(
                    colors: [
                      AppColors.danger.withValues(alpha: 0.10),
                      AppColors.backgroundCard,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: widget.isDanger ? null : AppColors.backgroundCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: widget.isDanger
                  ? AppColors.danger.withValues(alpha: 0.4)
                  : AppColors.border,
              width: 1,
            ),
            boxShadow: _isPressed
                ? [
                    BoxShadow(
                      color: glowColor,
                      blurRadius: 16,
                      spreadRadius: 0,
                    ),
                  ]
                : null,
          ),
          child: widget.isWide ? _buildWideLayout(accentColor) : _buildSquareLayout(accentColor),
        ),
      ),
    );
  }

  Widget _buildSquareLayout(Color accentColor) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.12),
            shape: BoxShape.circle,
            border: Border.all(
              color: accentColor.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Icon(
            widget.icon,
            size: 24,
            color: accentColor,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          widget.label,
          textAlign: TextAlign.center,
          style: AppTextStyles.labelMedium.copyWith(
            color: AppColors.textPrimary,
            letterSpacing: 1.2,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildWideLayout(Color accentColor) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.12),
            shape: BoxShape.circle,
            border: Border.all(
              color: accentColor.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Icon(
            widget.icon,
            size: 22,
            color: accentColor,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.label,
                style: AppTextStyles.labelLarge.copyWith(
                  color: AppColors.textPrimary,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Find hotels along your route',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textTertiary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        Icon(
          Icons.arrow_forward_ios_rounded,
          size: 14,
          color: AppColors.textTertiary,
        ),
      ],
    );
  }
}
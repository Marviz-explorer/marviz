import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// A single stat card used in the "THIS WEEK" horizontal scroll.
///
/// Each card shows:
/// - Icon in a colored circle (top-left)
/// - Big number value in Audiowide
/// - Unit label (KM, KM/L, RIDES, ₹) in orange
/// - Small descriptive label at the bottom
class WeeklyStatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String unit;
  final String label;
  final bool isPositive;

  const WeeklyStatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.unit,
    required this.label,
    this.isPositive = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 130,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.backgroundElevated,
            AppColors.backgroundCard,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.border,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon in colored circle
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.primaryNeon.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primaryNeon.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Icon(
              icon,
              size: 16,
              color: AppColors.primaryNeon,
            ),
          ),

          const SizedBox(height: 16),

          // Value + unit
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  value,
                  style: AppTextStyles.displayMedium.copyWith(
                    color: AppColors.textPrimary,
                    fontSize: 24,
                    height: 1.0,
                    letterSpacing: 0,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.primaryNeon,
                  fontSize: 10,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Audiowide',
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Label
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textTertiary,
              letterSpacing: 1.2,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
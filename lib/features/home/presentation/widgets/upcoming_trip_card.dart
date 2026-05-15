import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import 'route_preview_painter.dart';

/// Card displaying an upcoming trip in the home dashboard.
///
/// Shows:
/// - Stylized dotted route preview at the top
/// - Trip name + date badge
/// - From → To cities
/// - Number of riders joining
class UpcomingTripCard extends StatelessWidget {
  final String title;
  final String fromCity;
  final String toCity;
  final String date;
  final int ridersCount;
  final VoidCallback? onTap;

  const UpcomingTripCard({
    super.key,
    required this.title,
    required this.fromCity,
    required this.toCity,
    required this.date,
    required this.ridersCount,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Route preview at the top
            SizedBox(
              height: 100,
              child: CustomPaint(
                size: const Size.fromHeight(100),
                painter: RoutePreviewPainter(),
              ),
            ),

            // Subtle divider
            Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    AppColors.border,
                    Colors.transparent,
                  ],
                ),
              ),
            ),

            // Trip details
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + Date badge
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: AppTextStyles.titleMedium.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      _DateBadge(date: date),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // From → To
                  Row(
                    children: [
                      const Icon(
                        Icons.trip_origin_rounded,
                        size: 14,
                        color: AppColors.primaryNeon,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        fromCity,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 14,
                        color: AppColors.textTertiary,
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.location_on_rounded,
                        size: 14,
                        color: AppColors.success,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        toCity,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      // Riders count
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundElevated,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.border,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.groups_rounded,
                              size: 12,
                              color: AppColors.primaryNeon,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$ridersCount',
                              style: AppTextStyles.labelMedium.copyWith(
                                color: AppColors.textPrimary,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small orange date badge shown in the top-right of the trip card.
class _DateBadge extends StatelessWidget {
  final String date;

  const _DateBadge({required this.date});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primaryNeon.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: AppColors.primaryNeon.withValues(alpha: 0.4),
          width: 1,
        ),
      ),
      child: Text(
        date,
        style: AppTextStyles.labelSmall.copyWith(
          color: AppColors.primaryNeon,
          letterSpacing: 1.5,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          fontFamily: 'Audiowide',
        ),
      ),
    );
  }
}
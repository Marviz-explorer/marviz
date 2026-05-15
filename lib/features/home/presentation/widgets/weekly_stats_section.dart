import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import 'weekly_stat_card.dart';

/// The "THIS WEEK" section showing a horizontally scrollable row of stat cards.
///
/// Shows: Total Distance, Rides Count, Avg Mileage, Fuel Cost.
/// All values are mocked. Real data comes once ride tracking is implemented.
class WeeklyStatsSection extends StatelessWidget {
  /// Mock weekly data — replace with real Firestore-aggregated values later.
  final double totalDistanceKm;
  final int ridesCount;
  final double avgMileage;
  final double fuelCostRupees;

  const WeeklyStatsSection({
    super.key,
    this.totalDistanceKm = 245,
    this.ridesCount = 12,
    this.avgMileage = 28,
    this.fuelCostRupees = 1420,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header with orange accent bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Container(
                width: 3,
                height: 16,
                decoration: BoxDecoration(
                  color: AppColors.primaryNeon,
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryNeon.withValues(alpha: 0.5),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'THIS WEEK',
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.textPrimary,
                  letterSpacing: 2.5,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                'LAST 7 DAYS',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.textTertiary,
                  letterSpacing: 1.5,
                  fontSize: 9,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Horizontal scrollable row of cards
        SizedBox(
          height: 130,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              WeeklyStatCard(
                icon: Icons.alt_route_rounded,
                value: totalDistanceKm.toInt().toString(),
                unit: 'KM',
                label: 'DISTANCE',
              ),
              const SizedBox(width: 12),
              WeeklyStatCard(
                icon: Icons.motorcycle_rounded,
                value: ridesCount.toString(),
                unit: 'RIDES',
                label: 'COMPLETED',
              ),
              const SizedBox(width: 12),
              WeeklyStatCard(
                icon: Icons.local_gas_station_rounded,
                value: avgMileage.toInt().toString(),
                unit: 'KM/L',
                label: 'AVG MILEAGE',
              ),
              const SizedBox(width: 12),
              WeeklyStatCard(
                icon: Icons.currency_rupee_rounded,
                value: fuelCostRupees.toInt().toString(),
                unit: '₹',
                label: 'FUEL COST',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
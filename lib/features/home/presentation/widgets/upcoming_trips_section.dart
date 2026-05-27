import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../trips/domain/entities/trip_plan.dart';
import '../../../trips/presentation/providers/trip_planner_provider.dart';
import 'upcoming_trip_card.dart';

const _monthLabels = [
  'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
  'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
];

/// Short date badge text, e.g. "24 OCT".
String _badgeDate(DateTime d) => '${d.day} ${_monthLabels[d.month - 1]}';

/// Compresses a location into a short label for the card's route line.
/// Uses the first word, uppercased, capped at 8 characters.
String _shortCity(String location) {
  final first = location.trim().split(RegExp(r'\s+')).first;
  final upper = first.toUpperCase();
  return upper.length <= 8 ? upper : upper.substring(0, 8);
}

/// "UPCOMING TRIPS" section of the home dashboard.
///
/// Shows the rider's real planned trips from [tripPlannerProvider],
/// sorted by start date. Displays up to 3; an empty state otherwise.
class UpcomingTripsSection extends ConsumerWidget {
  final VoidCallback? onViewAllTapped;
  final ValueChanged<String>? onTripTapped;

  const UpcomingTripsSection({
    super.key,
    this.onViewAllTapped,
    this.onTripTapped,
  });

  /// How many trips to show on the dashboard before "VIEW ALL".
  static const int _maxShown = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allTrips = ref.watch(tripPlannerProvider);

    // Sort by start date and take the soonest few.
    final upcoming = [...allTrips]
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
    final shown = upcoming.take(_maxShown).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header with orange accent bar + View All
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
                'UPCOMING TRIPS',
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.textPrimary,
                  letterSpacing: 2.5,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              if (shown.isNotEmpty)
                GestureDetector(
                  onTap: onViewAllTapped,
                  child: Row(
                    children: [
                      Text(
                        'VIEW ALL',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.primaryNeon,
                          letterSpacing: 1.5,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 14,
                        color: AppColors.primaryNeon,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Body — empty state or real trip cards
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: shown.isEmpty
              ? _EmptyTrips(onPlanTapped: onViewAllTapped)
              : Column(
                  children: shown
                      .map(
                        (trip) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: UpcomingTripCard(
                            title: _tripTitle(trip),
                            fromCity: _shortCity(trip.fromLocation),
                            toCity: _shortCity(trip.toLocation),
                            date: _badgeDate(trip.startDate),
                            ridersCount: trip.maxMembers,
                            onTap: () => onTripTapped?.call(trip.id),
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }

  /// Builds a friendly trip title from the route.
  String _tripTitle(TripPlan trip) {
    final to = trip.toLocation.trim();
    if (to.isEmpty) return 'Planned Ride';
    return '$to Ride';
  }
}

/// Compact empty state shown when the rider has no planned trips.
class _EmptyTrips extends StatelessWidget {
  final VoidCallback? onPlanTapped;
  const _EmptyTrips({this.onPlanTapped});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPlanTapped,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.backgroundCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryNeon.withValues(alpha: 0.12),
              ),
              child: Icon(
                Icons.add_road_rounded,
                size: 26,
                color: AppColors.primaryNeon.withValues(alpha: 0.9),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'NO TRIPS YET',
              style: AppTextStyles.labelMedium.copyWith(
                color: AppColors.textPrimary,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Plan your first ride — tap to open the Trip Planner.',
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
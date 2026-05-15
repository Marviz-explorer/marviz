import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import 'upcoming_trip_card.dart';

/// "UPCOMING TRIPS" section of the home dashboard.
///
/// Shows a list of upcoming trips. For MVP, displays mock trip data.
/// Once Trip Planner module is built, this will fetch real trips
/// from Firestore.
class UpcomingTripsSection extends StatelessWidget {
  final VoidCallback? onViewAllTapped;
  final ValueChanged<String>? onTripTapped;

  const UpcomingTripsSection({
    super.key,
    this.onViewAllTapped,
    this.onTripTapped,
  });

  // Mock trip data — replace with Firestore query later
  static final List<_MockTrip> _mockTrips = [
    _MockTrip(
      id: 'trip-1',
      title: 'Western Ghats Run',
      fromCity: 'BLR',
      toCity: 'Ooty',
      date: '24 OCT',
      ridersCount: 4,
    ),
    _MockTrip(
      id: 'trip-2',
      title: 'Weekend Coorg Escape',
      fromCity: 'CHE',
      toCity: 'Coorg',
      date: '02 NOV',
      ridersCount: 6,
    ),
  ];

  @override
  Widget build(BuildContext context) {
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

        // Trip cards (stacked vertically)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: _mockTrips
                .map(
                  (trip) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: UpcomingTripCard(
                      title: trip.title,
                      fromCity: trip.fromCity,
                      toCity: trip.toCity,
                      date: trip.date,
                      ridersCount: trip.ridersCount,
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
}

/// Internal data class for mock trip data.
class _MockTrip {
  final String id;
  final String title;
  final String fromCity;
  final String toCity;
  final String date;
  final int ridersCount;

  _MockTrip({
    required this.id,
    required this.title,
    required this.fromCity,
    required this.toCity,
    required this.date,
    required this.ridersCount,
  });
}
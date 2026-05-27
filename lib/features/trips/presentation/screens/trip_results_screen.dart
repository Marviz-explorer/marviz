import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/trip_plan.dart';

/// Trip Planner results — fuel, cost, stops, hotel suggestions.
///
/// STUB — the full breakdown UI lands in Chunk 3. For now it confirms the
/// trip was created and shows the headline numbers from [TripPlan]'s
/// computed getters.
class TripResultsScreen extends StatelessWidget {
  final TripPlan trip;
  const TripResultsScreen({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundPrimary,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text('TRIP RESULTS', style: AppTextStyles.headlineSmall),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              '${trip.fromLocation.toUpperCase()} → '
              '${trip.toLocation.toUpperCase()}',
              style: AppTextStyles.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              '${trip.distanceKm.toStringAsFixed(0)} km · '
              '${trip.tripDurationDays} day(s) · '
              '${trip.maxMembers} rider(s)',
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: 20),
            _Line('Fuel needed',
                '${trip.fuelNeededLitres.toStringAsFixed(1)} L'),
            _Line('Fuel cost',
                '₹${trip.fuelCost.toStringAsFixed(0)}'),
            _Line('Toll estimate',
                '₹${trip.tollEstimate.toStringAsFixed(0)}'),
            _Line('Estimated trip cost',
                '₹${trip.estimatedTripCost.toStringAsFixed(0)}'),
            _Line('Suggested fuel stops',
                '${trip.suggestedFuelStops}'),
            _Line('Ride time (approx)',
                '${trip.estimatedRideHours.toStringAsFixed(1)} h'),
            _Line('Within budget',
                trip.isWithinBudget ? 'Yes' : 'Over budget'),
            const SizedBox(height: 28),
            Text(
              'Full breakdown — petrol bunks, hotels, schedule — '
              'comes in the next step.',
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Center(
              child: TextButton(
                onPressed: () => context.pop(),
                child: Text(
                  'BACK TO TRIPS',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.primaryNeon,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Simple label-value row for the stub results list.
class _Line extends StatelessWidget {
  final String label;
  final String value;
  const _Line(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodyMedium),
          Text(
            value,
            style: AppTextStyles.titleSmall.copyWith(
              color: AppColors.primaryNeon,
            ),
          ),
        ],
      ),
    );
  }
}
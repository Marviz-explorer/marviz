import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import 'quick_action_card.dart';

/// Quick Actions section of the home dashboard.
///
/// Layout: 2x2 grid of square cards + 1 full-width card for Hotel Booking.
/// All 5 actions are tappable but show placeholder snackbars until
/// their respective features are built.
class QuickActionsGrid extends StatelessWidget {
  final VoidCallback? onStartRide;
  final VoidCallback? onPlanTrip;
  final VoidCallback? onNearbyPetrol;
  final VoidCallback? onSosEmergency;
  final VoidCallback? onHotelBooking;

  const QuickActionsGrid({
    super.key,
    this.onStartRide,
    this.onPlanTrip,
    this.onNearbyPetrol,
    this.onSosEmergency,
    this.onHotelBooking,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header with orange accent bar
        Row(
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
              'QUICK ACTIONS',
              style: AppTextStyles.labelMedium.copyWith(
                color: AppColors.textPrimary,
                letterSpacing: 2.5,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Row 1: Start Ride + Plan Trip
        Row(
          children: [
            Expanded(
              child: QuickActionCard(
                icon: Icons.motorcycle_rounded,
                label: 'START RIDE',
                onTap: onStartRide,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: QuickActionCard(
                icon: Icons.map_rounded,
                label: 'PLAN TRIP',
                onTap: onPlanTrip,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Row 2: Nearby Petrol + SOS Emergency
        Row(
          children: [
            Expanded(
              child: QuickActionCard(
                icon: Icons.local_gas_station_rounded,
                label: 'NEARBY PETROL',
                onTap: onNearbyPetrol,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: QuickActionCard(
                icon: Icons.emergency_rounded,
                label: 'SOS EMERGENCY',
                onTap: onSosEmergency,
                isDanger: true,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Row 3: Hotel Booking (full-width wide card)
        QuickActionCard(
          icon: Icons.hotel_rounded,
          label: 'HOTEL BOOKING',
          onTap: onHotelBooking,
          isWide: true,
        ),
      ],
    );
  }
}
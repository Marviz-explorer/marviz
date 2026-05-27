import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/trip_plan.dart';
import '../providers/trip_planner_provider.dart';

const _monthLabels = [
  'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
  'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
];

String _shortDate(DateTime d) => '${d.day} ${_monthLabels[d.month - 1]}';

/// Trips tab — the rider's Trip Planner home.
///
/// Shows planned trips (or an empty state) plus a button to plan a new one.
class TripsScreen extends ConsumerWidget {
  const TripsScreen({super.key});

  void _onPlanNewTrip(BuildContext context) {
    context.push(AppRoutes.tripPlanner);
  }

  void _onTripTapped(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Trip details screen coming soon'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trips = ref.watch(tripPlannerProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(tripCount: trips.length),
            Expanded(
              child: trips.isEmpty
                  ? const _EmptyState()
                  : ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                      itemCount: trips.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 14),
                      itemBuilder: (context, i) => _TripCard(
                        trip: trips[i],
                        onTap: () => _onTripTapped(context),
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: _PlanTripButton(
                onTap: () => _onPlanNewTrip(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Screen header — orange accent bar, title, trip count.
class _Header extends StatelessWidget {
  final int tripCount;
  const _Header({required this.tripCount});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Row(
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
                Text(
                  'TRIP PLANNER',
                  style: AppTextStyles.headlineSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  tripCount == 0
                      ? 'Plan smart. Ride safe.'
                      : '$tripCount trip${tripCount == 1 ? '' : 's'} planned',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          Icon(
            Icons.route_rounded,
            color: AppColors.primaryNeon.withValues(alpha: 0.7),
            size: 26,
          ),
        ],
      ),
    );
  }
}

/// Shown when the rider has not planned any trips yet.
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.backgroundCard,
                border: Border.all(color: AppColors.border, width: 1.5),
              ),
              child: Icon(
                Icons.map_outlined,
                size: 44,
                color: AppColors.primaryNeon.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'NO TRIPS PLANNED YET',
              style: AppTextStyles.labelLarge.copyWith(
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Plan your first ride adventure. MARVIZ AI will '
              'estimate fuel, cost, and route stops for you.',
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// A saved trip card — from/to, dates, distance, members.
class _TripCard extends StatelessWidget {
  final TripPlan trip;
  final VoidCallback onTap;

  const _TripCard({required this.trip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.backgroundCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // From -> To row
              Row(
                children: [
                  const Icon(Icons.trip_origin,
                      size: 14, color: AppColors.primaryNeon),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      trip.fromLocation.toUpperCase(),
                      style: AppTextStyles.titleSmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.arrow_forward_rounded,
                      size: 16, color: AppColors.textTertiary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      trip.toLocation.toUpperCase(),
                      style: AppTextStyles.titleSmall,
                      textAlign: TextAlign.right,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.place_rounded,
                      size: 14, color: AppColors.success),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 12),
              // Stats row
              Row(
                children: [
                  _Chip(
                    icon: Icons.calendar_today_rounded,
                    label:
                        '${_shortDate(trip.startDate)} - ${_shortDate(trip.endDate)}',
                  ),
                  const SizedBox(width: 10),
                  _Chip(
                    icon: Icons.straighten_rounded,
                    label: '${trip.distanceKm.toStringAsFixed(0)} KM',
                  ),
                  const Spacer(),
                  _Chip(
                    icon: Icons.group_rounded,
                    label: '${trip.maxMembers}',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small icon + label pill used inside trip cards.
class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Chip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.textTertiary),
        const SizedBox(width: 5),
        Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.textSecondary,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

/// Full-width orange "PLAN NEW TRIP" call-to-action.
class _PlanTripButton extends StatelessWidget {
  final VoidCallback onTap;
  const _PlanTripButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryNeon.withValues(alpha: 0.35),
                blurRadius: 16,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add_road_rounded,
                  size: 22, color: Color(0xFF1A0A00)),
              const SizedBox(width: 10),
              Text(
                'PLAN NEW TRIP',
                style: AppTextStyles.labelLarge.copyWith(
                  color: const Color(0xFF1A0A00),
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
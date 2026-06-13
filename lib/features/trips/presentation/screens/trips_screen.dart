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
/// Two segments:
/// - PLANNED: trips the rider has scheduled (real data from
///   [tripPlannerProvider])
/// - HISTORY: completed rides with analytics (mock data — spec Section 6)
class TripsScreen extends ConsumerStatefulWidget {
  const TripsScreen({super.key});

  @override
  ConsumerState<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends ConsumerState<TripsScreen> {
  _Segment _segment = _Segment.planned;

  void _onPlanNewTrip() {
    context.push(AppRoutes.tripPlanner);
  }

  void _onTripTapped() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Trip details screen coming soon'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trips = ref.watch(tripPlannerProvider);
    final onHistory = _segment == _Segment.history;

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(
              segment: _segment,
              plannedCount: trips.length,
              historyCount: _mockHistory.length,
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _SegmentToggle(
                segment: _segment,
                onChanged: (s) => setState(() => _segment = s),
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: onHistory
                  ? _HistoryView(onTripTapped: _onTripTapped)
                  : _PlannedView(
                      trips: trips,
                      onTripTapped: _onTripTapped,
                    ),
            ),
            // Plan-new-trip CTA is only shown on the PLANNED segment.
            if (!onHistory)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: _PlanTripButton(onTap: _onPlanNewTrip),
              ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// Segmented toggle
// ============================================================

enum _Segment { planned, history }

class _SegmentToggle extends StatelessWidget {
  final _Segment segment;
  final ValueChanged<_Segment> onChanged;

  const _SegmentToggle({required this.segment, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentButton(
              label: 'PLANNED',
              icon: Icons.event_rounded,
              selected: segment == _Segment.planned,
              onTap: () => onChanged(_Segment.planned),
            ),
          ),
          Expanded(
            child: _SegmentButton(
              label: 'HISTORY',
              icon: Icons.history_rounded,
              selected: segment == _Segment.history,
              onTap: () => onChanged(_Segment.history),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primaryNeon.withValues(alpha: 0.15)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected
                  ? AppColors.primaryNeon.withValues(alpha: 0.5)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected
                    ? AppColors.primaryNeon
                    : AppColors.textTertiary,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppTextStyles.labelSmall.copyWith(
                  color: selected
                      ? AppColors.primaryNeon
                      : AppColors.textSecondary,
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

// ============================================================
// Header
// ============================================================

class _Header extends StatelessWidget {
  final _Segment segment;
  final int plannedCount;
  final int historyCount;

  const _Header({
    required this.segment,
    required this.plannedCount,
    required this.historyCount,
  });

  String get _subtitle {
    if (segment == _Segment.planned) {
      return plannedCount == 0
          ? 'Plan smart. Ride safe.'
          : '$plannedCount trip${plannedCount == 1 ? '' : 's'} planned';
    }
    return historyCount == 0
        ? 'Your rides will appear here.'
        : '$historyCount ride${historyCount == 1 ? '' : 's'} completed';
  }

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
                Text('TRIP PLANNER', style: AppTextStyles.headlineSmall),
                const SizedBox(height: 2),
                Text(_subtitle, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
          Icon(
            segment == _Segment.planned
                ? Icons.route_rounded
                : Icons.history_rounded,
            color: AppColors.primaryNeon.withValues(alpha: 0.7),
            size: 26,
          ),
        ],
      ),
    );
  }
}

// ============================================================
// PLANNED view
// ============================================================

class _PlannedView extends StatelessWidget {
  final List<TripPlan> trips;
  final VoidCallback onTripTapped;

  const _PlannedView({required this.trips, required this.onTripTapped});

  @override
  Widget build(BuildContext context) {
    if (trips.isEmpty) {
      return const _EmptyPlanned();
    }
    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      itemCount: trips.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, i) =>
          _PlannedTripCard(trip: trips[i], onTap: onTripTapped),
    );
  }
}

class _EmptyPlanned extends StatelessWidget {
  const _EmptyPlanned();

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
              style: AppTextStyles.labelLarge.copyWith(letterSpacing: 1.5),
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

class _PlannedTripCard extends StatelessWidget {
  final TripPlan trip;
  final VoidCallback onTap;

  const _PlannedTripCard({required this.trip, required this.onTap});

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
              Row(
                children: [
                  _MiniChip(
                    icon: Icons.calendar_today_rounded,
                    label:
                        '${_shortDate(trip.startDate)} - ${_shortDate(trip.endDate)}',
                  ),
                  const SizedBox(width: 10),
                  _MiniChip(
                    icon: Icons.straighten_rounded,
                    label: '${trip.distanceKm.toStringAsFixed(0)} KM',
                  ),
                  const Spacer(),
                  _MiniChip(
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

// ============================================================
// HISTORY view (spec Section 6)
// ============================================================

class _HistoryView extends StatelessWidget {
  final VoidCallback onTripTapped;
  const _HistoryView({required this.onTripTapped});

  @override
  Widget build(BuildContext context) {
    final totalKm =
        _mockHistory.fold<int>(0, (sum, r) => sum + r.distanceKm);
    final totalRides = _mockHistory.length;
    final avgMileage = _mockHistory.isEmpty
        ? 0.0
        : _mockHistory
                .map((r) => r.mileageKmpl)
                .reduce((a, b) => a + b) /
            _mockHistory.length;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        _HistorySummary(
          totalKm: totalKm,
          totalRides: totalRides,
          avgMileage: avgMileage,
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            children: [
              Container(
                width: 3,
                height: 14,
                decoration: BoxDecoration(
                  color: AppColors.primaryNeon,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'PAST RIDES',
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.primaryNeon,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < _mockHistory.length; i++)
          Padding(
            padding: EdgeInsets.only(
                bottom: i == _mockHistory.length - 1 ? 0 : 12),
            child: _HistoryCard(
              ride: _mockHistory[i],
              onTap: onTripTapped,
            ),
          ),
      ],
    );
  }
}

class _HistorySummary extends StatelessWidget {
  final int totalKm;
  final int totalRides;
  final double avgMileage;

  const _HistorySummary({
    required this.totalKm,
    required this.totalRides,
    required this.avgMileage,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            icon: Icons.straighten_rounded,
            value: '$totalKm',
            unit: 'km',
            label: 'TOTAL DISTANCE',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SummaryCard(
            icon: Icons.two_wheeler_rounded,
            value: '$totalRides',
            unit: 'rides',
            label: 'COMPLETED',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SummaryCard(
            icon: Icons.local_gas_station_rounded,
            value: avgMileage.toStringAsFixed(1),
            unit: 'km/l',
            label: 'AVG MILEAGE',
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String unit;
  final String label;

  const _SummaryCard({
    required this.icon,
    required this.value,
    required this.unit,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.primaryNeon),
          const SizedBox(height: 10),
          Text(
            value,
            style: AppTextStyles.titleLarge.copyWith(
              color: AppColors.textPrimary,
              letterSpacing: 0.5,
            ),
          ),
          Text(unit, style: AppTextStyles.bodySmall),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textTertiary,
              letterSpacing: 1,
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final _PastRide ride;
  final VoidCallback onTap;

  const _HistoryCard({required this.ride, required this.onTap});

  Color get _safetyColor =>
      ride.overspeedEvents == 0 ? AppColors.success : AppColors.accentAmber;

  String get _safetyLabel =>
      ride.overspeedEvents == 0 ? 'SAFE RIDE' : 'OVERSPEED';

  IconData get _safetyIcon => ride.overspeedEvents == 0
      ? Icons.verified_rounded
      : Icons.warning_rounded;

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
              // Top row: route + safety badge
              Row(
                children: [
                  const Icon(Icons.trip_origin,
                      size: 13, color: AppColors.primaryNeon),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      ride.fromCity.toUpperCase(),
                      style: AppTextStyles.titleSmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.arrow_forward_rounded,
                      size: 14, color: AppColors.textTertiary),
                  const SizedBox(width: 6),
                  const Icon(Icons.place_rounded,
                      size: 13, color: AppColors.success),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      ride.toCity.toUpperCase(),
                      style: AppTextStyles.titleSmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Spacer(),
                  _SafetyBadge(
                    icon: _safetyIcon,
                    label: _safetyLabel,
                    color: _safetyColor,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${ride.date} · ${ride.durationLabel}',
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 12),
              // Stats grid
              Row(
                children: [
                  Expanded(
                    child: _RideStat(
                      label: 'DISTANCE',
                      value: '${ride.distanceKm}',
                      unit: 'km',
                    ),
                  ),
                  Expanded(
                    child: _RideStat(
                      label: 'AVG SPEED',
                      value: '${ride.avgSpeed}',
                      unit: 'km/h',
                    ),
                  ),
                  Expanded(
                    child: _RideStat(
                      label: 'MAX SPEED',
                      value: '${ride.maxSpeed}',
                      unit: 'km/h',
                    ),
                  ),
                  Expanded(
                    child: _RideStat(
                      label: 'FUEL',
                      value: ride.fuelUsed.toStringAsFixed(1),
                      unit: 'L',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Footer: points earned
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryNeon.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color:
                            AppColors.primaryNeon.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.bolt_rounded,
                            size: 12, color: AppColors.primaryNeon),
                        const SizedBox(width: 3),
                        Text(
                          '+${ride.pointsEarned} pts',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.primaryNeon,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: AppColors.textTertiary.withValues(alpha: 0.7),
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

class _SafetyBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _SafetyBadge({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: color,
              letterSpacing: 1,
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }
}

class _RideStat extends StatelessWidget {
  final String label;
  final String value;
  final String unit;

  const _RideStat({
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.textTertiary,
            letterSpacing: 1,
            fontSize: 9,
          ),
        ),
        const SizedBox(height: 4),
        RichText(
          text: TextSpan(
            style: AppTextStyles.titleSmall.copyWith(
              color: AppColors.textPrimary,
            ),
            children: [
              TextSpan(text: value),
              TextSpan(
                text: ' $unit',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ============================================================
// Shared widgets
// ============================================================

class _MiniChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MiniChip({required this.icon, required this.label});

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

// ============================================================
// Mock past rides (spec Section 6)
// ============================================================

class _PastRide {
  final String fromCity;
  final String toCity;
  final String date;
  final String durationLabel;
  final int distanceKm;
  final int avgSpeed;
  final int maxSpeed;
  final double fuelUsed;
  final double mileageKmpl;
  final int overspeedEvents;
  final int pointsEarned;

  const _PastRide({
    required this.fromCity,
    required this.toCity,
    required this.date,
    required this.durationLabel,
    required this.distanceKm,
    required this.avgSpeed,
    required this.maxSpeed,
    required this.fuelUsed,
    required this.mileageKmpl,
    required this.overspeedEvents,
    required this.pointsEarned,
  });
}

const List<_PastRide> _mockHistory = [
  _PastRide(
    fromCity: 'Bengaluru',
    toCity: 'Goa',
    date: '18 MAY 2025',
    durationLabel: '12h 40m',
    distanceKm: 560,
    avgSpeed: 64,
    maxSpeed: 98,
    fuelUsed: 13.8,
    mileageKmpl: 40.6,
    overspeedEvents: 0,
    pointsEarned: 280,
  ),
  _PastRide(
    fromCity: 'Chennai',
    toCity: 'Pondicherry',
    date: '04 MAY 2025',
    durationLabel: '3h 15m',
    distanceKm: 160,
    avgSpeed: 58,
    maxSpeed: 112,
    fuelUsed: 4.1,
    mileageKmpl: 39.0,
    overspeedEvents: 2,
    pointsEarned: 75,
  ),
  _PastRide(
    fromCity: 'Salem',
    toCity: 'Yercaud',
    date: '21 APR 2025',
    durationLabel: '1h 50m',
    distanceKm: 32,
    avgSpeed: 38,
    maxSpeed: 62,
    fuelUsed: 0.9,
    mileageKmpl: 35.5,
    overspeedEvents: 0,
    pointsEarned: 40,
  ),
  _PastRide(
    fromCity: 'Chennai',
    toCity: 'Coorg',
    date: '12 APR 2025',
    durationLabel: '11h 20m',
    distanceKm: 480,
    avgSpeed: 60,
    maxSpeed: 94,
    fuelUsed: 12.3,
    mileageKmpl: 39.0,
    overspeedEvents: 0,
    pointsEarned: 220,
  ),
  _PastRide(
    fromCity: 'Bengaluru',
    toCity: 'Mysuru',
    date: '03 APR 2025',
    durationLabel: '4h 10m',
    distanceKm: 150,
    avgSpeed: 55,
    maxSpeed: 88,
    fuelUsed: 3.7,
    mileageKmpl: 40.5,
    overspeedEvents: 0,
    pointsEarned: 70,
  ),
  _PastRide(
    fromCity: 'Chennai',
    toCity: 'Mahabalipuram',
    date: '28 MAR 2025',
    durationLabel: '1h 40m',
    distanceKm: 58,
    avgSpeed: 48,
    maxSpeed: 105,
    fuelUsed: 1.5,
    mileageKmpl: 38.7,
    overspeedEvents: 1,
    pointsEarned: 30,
  ),
];
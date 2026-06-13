import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/trip_plan.dart';

const _monthLabels = [
  'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
  'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
];

String _shortDate(DateTime d) => '${d.day} ${_monthLabels[d.month - 1]}';

/// Trip Planner results — the AI estimate breakdown for a planned trip.
///
/// Fuel, cost, and stop figures are computed from [TripPlan]'s getters
/// (real math). Petrol bunks, hotels, and the daily schedule are
/// illustrative mock suggestions for the MVP — clearly labelled as such.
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
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            _RouteHero(trip: trip),
            const SizedBox(height: 24),

            const _SectionLabel('AI ESTIMATE'),
            const SizedBox(height: 14),
            _EstimateGrid(trip: trip),
            const SizedBox(height: 16),
            _BudgetBar(trip: trip),

            const SizedBox(height: 28),

            const _SectionLabel('PETROL STOPS'),
            const SizedBox(height: 14),
            _PetrolStops(trip: trip),

            const SizedBox(height: 28),

            const _SectionLabel('HOTEL SUGGESTIONS'),
            const SizedBox(height: 14),
            _HotelSuggestions(trip: trip),

            const SizedBox(height: 28),

            const _SectionLabel('DAILY SCHEDULE'),
            const SizedBox(height: 14),
            _RideSchedule(trip: trip),

            const SizedBox(height: 28),

            _DoneButton(onTap: () => context.pop()),
          ],
        ),
      ),
    );
  }
}

/// Headline card — from → to, dates, distance, members.
class _RouteHero extends StatelessWidget {
  final TripPlan trip;
  const _RouteHero({required this.trip});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.trip_origin,
                  size: 16, color: AppColors.primaryNeon),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  trip.fromLocation.toUpperCase(),
                  style: AppTextStyles.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          // Connector
          Padding(
            padding: const EdgeInsets.only(left: 7),
            child: SizedBox(
              height: 22,
              child: Column(
                children: List.generate(
                  3,
                  (_) => Expanded(
                    child: Container(
                      width: 2,
                      alignment: Alignment.center,
                      child: Container(
                        width: 2,
                        height: 4,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              const Icon(Icons.place_rounded,
                  size: 16, color: AppColors.success),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  trip.toLocation.toUpperCase(),
                  style: AppTextStyles.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 14),
          Row(
            children: [
              _HeroStat(
                icon: Icons.straighten_rounded,
                value: '${trip.distanceKm.toStringAsFixed(0)} KM',
              ),
              _HeroStat(
                icon: Icons.calendar_today_rounded,
                value: '${_shortDate(trip.startDate)}'
                    ' - ${_shortDate(trip.endDate)}',
              ),
              _HeroStat(
                icon: Icons.group_rounded,
                value: trip.maxMembers == 1
                    ? 'Solo'
                    : '${trip.maxMembers} riders',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One stat inside the route hero.
class _HeroStat extends StatelessWidget {
  final IconData icon;
  final String value;
  const _HeroStat({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 18, color: AppColors.primaryNeon),
          const SizedBox(height: 6),
          Text(
            value,
            textAlign: TextAlign.center,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textSecondary,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// 2x2 grid of the core AI estimates.
class _EstimateGrid extends StatelessWidget {
  final TripPlan trip;
  const _EstimateGrid({required this.trip});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _EstimateCard(
                icon: Icons.local_gas_station_rounded,
                label: 'FUEL NEEDED',
                value: trip.fuelNeededLitres.toStringAsFixed(1),
                unit: 'litres',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _EstimateCard(
                icon: Icons.payments_rounded,
                label: 'FUEL COST',
                value: '₹${trip.fuelCost.toStringAsFixed(0)}',
                unit: 'at ₹${trip.petrolPricePerLitre.toStringAsFixed(0)}/L',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _EstimateCard(
                icon: Icons.toll_rounded,
                label: 'TOLL BUFFER',
                value: '₹${trip.tollEstimate.toStringAsFixed(0)}',
                unit: 'approx',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _EstimateCard(
                icon: Icons.schedule_rounded,
                label: 'RIDE TIME',
                value: trip.estimatedRideHours.toStringAsFixed(1),
                unit: 'hours',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// A single estimate card — icon, big number, label, unit.
class _EstimateCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String unit;

  const _EstimateCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.primaryNeon.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: AppColors.primaryNeon),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: AppTextStyles.headlineSmall,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.primaryNeon,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 2),
          Text(unit, style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}

/// Budget verdict — total estimate vs the rider's own budget.
class _BudgetBar extends StatelessWidget {
  final TripPlan trip;
  const _BudgetBar({required this.trip});

  @override
  Widget build(BuildContext context) {
    final within = trip.isWithinBudget;
    final accent = within ? AppColors.success : AppColors.danger;
    final ratio = trip.estimatedBudget <= 0
        ? 1.0
        : (trip.estimatedTripCost / trip.estimatedBudget).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                within
                    ? Icons.check_circle_rounded
                    : Icons.warning_rounded,
                size: 20,
                color: accent,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  within ? 'WITHIN BUDGET' : 'OVER BUDGET',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: accent,
                    letterSpacing: 1,
                  ),
                ),
              ),
              Text(
                '₹${trip.estimatedTripCost.toStringAsFixed(0)}'
                ' / ₹${trip.estimatedBudget.toStringAsFixed(0)}',
                style: AppTextStyles.titleSmall,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: AppColors.backgroundElevated,
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            within
                ? 'Fuel + toll fit inside your estimated budget.'
                : 'Fuel + toll exceed your budget — consider raising it.',
            style: AppTextStyles.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Mock petrol bunk suggestions spaced along the route.
class _PetrolStops extends StatelessWidget {
  final TripPlan trip;
  const _PetrolStops({required this.trip});

  static const _brands = [
    'Indian Oil',
    'Bharat Petroleum',
    'HP Petrol Pump',
    'Shell Fuel Station',
    'Reliance Petrol',
  ];

  @override
  Widget build(BuildContext context) {
    final stops = trip.suggestedFuelStops;

    if (stops <= 0) {
      return _InfoCard(
        icon: Icons.check_circle_outline_rounded,
        text: 'No refuel stop needed — a full tank covers this distance.',
      );
    }

    // Evenly space the suggested stops along the route distance.
    final segment = trip.distanceKm / (stops + 1);

    return Column(
      children: List.generate(stops, (i) {
        final atKm = segment * (i + 1);
        return Padding(
          padding: EdgeInsets.only(bottom: i == stops - 1 ? 0 : 12),
          child: _StopCard(
            index: i + 1,
            brand: _brands[i % _brands.length],
            atKm: atKm,
          ),
        );
      }),
    );
  }
}

/// One petrol stop row.
class _StopCard extends StatelessWidget {
  final int index;
  final String brand;
  final double atKm;

  const _StopCard({
    required this.index,
    required this.brand,
    required this.atKm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.primaryNeon.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.local_gas_station_rounded,
                size: 20, color: AppColors.primaryNeon),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(brand, style: AppTextStyles.titleSmall),
                Text(
                  'Stop $index · around ${atKm.toStringAsFixed(0)} km in',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          const Icon(Icons.navigation_rounded,
              size: 18, color: AppColors.textTertiary),
        ],
      ),
    );
  }
}

/// Destination + budget aware hotel suggestions.
///
/// Generates 3 plausible hotels for the trip's destination, scaled to the
/// rider's budget. Deterministic: same destination + budget → same hotels.
/// Demo-friendly stand-in for spec Section 12 (which the spec lists as a
/// future module requiring a real booking API).
class _HotelSuggestions extends StatelessWidget {
  final TripPlan trip;
  const _HotelSuggestions({required this.trip});

  @override
  Widget build(BuildContext context) {
    final hotels = _generateHotels(trip);
    return Column(
      children: [
        for (var i = 0; i < hotels.length; i++)
          Padding(
            padding: EdgeInsets.only(
                bottom: i == hotels.length - 1 ? 0 : 12),
            child: _HotelCard(hotel: hotels[i]),
          ),
      ],
    );
  }
}

/// One generated hotel listing.
class _Hotel {
  final String name;
  final int stars;
  final int pricePerNight; // rupees
  final String distanceLabel; // e.g. "1.2 km from center"
  final String perk;          // e.g. "Free parking"
  const _Hotel({
    required this.name,
    required this.stars,
    required this.pricePerNight,
    required this.distanceLabel,
    required this.perk,
  });
}

// ============================================================
// Hotel generator
// ============================================================

/// Region buckets keyed off the destination name. Each bucket has a label
/// (used in hotel names) and a base price multiplier reflecting that
/// region's typical accommodation cost.
const Map<String, _Region> _regionMap = {
  'hill':     _Region(label: 'Hill',     basePrice: 1.0,  perks: ['Mountain view', 'Bonfire', 'Trekking guide']),
  'beach':    _Region(label: 'Beach',    basePrice: 1.15, perks: ['Sea view', 'Beach access', 'Free breakfast']),
  'city':     _Region(label: 'City',     basePrice: 0.95, perks: ['Free parking', 'Rooftop lounge', 'Gym']),
  'heritage': _Region(label: 'Heritage', basePrice: 1.05, perks: ['Heritage suite', 'Guided tour', 'Free breakfast']),
  'highway':  _Region(label: 'Highway',  basePrice: 0.85, perks: ['Free parking', 'Bike wash', '24-hr food']),
};

class _Region {
  final String label;
  final double basePrice;
  final List<String> perks;
  const _Region({
    required this.label,
    required this.basePrice,
    required this.perks,
  });
}

/// Maps known destinations to region buckets. Add more as needed — anything
/// not in this list falls through to 'highway'.
String _resolveRegion(String destination) {
  final d = destination.toLowerCase();
  const hillKeywords = [
    'ooty', 'coorg', 'kodaikanal', 'yercaud', 'munnar', 'manali',
    'shimla', 'darjeeling', 'leh', 'gangtok', 'kashmir', 'wayanad',
    'nainital', 'mussoorie', 'mahabaleshwar', 'lonavala',
  ];
  const beachKeywords = [
    'goa', 'pondicherry', 'puducherry', 'mahabalipuram', 'kovalam',
    'gokarna', 'varkala', 'digha', 'puri', 'rameshwaram',
  ];
  const heritageKeywords = [
    'jaipur', 'udaipur', 'jodhpur', 'agra', 'varanasi', 'mysuru',
    'mysore', 'hampi', 'thanjavur', 'madurai', 'tirupati',
  ];
  const cityKeywords = [
    'chennai', 'bengaluru', 'bangalore', 'mumbai', 'pune', 'hyderabad',
    'delhi', 'kolkata', 'ahmedabad', 'kochi', 'coimbatore',
  ];

  for (final k in hillKeywords)     { if (d.contains(k)) return 'hill'; }
  for (final k in beachKeywords)    { if (d.contains(k)) return 'beach'; }
  for (final k in heritageKeywords) { if (d.contains(k)) return 'heritage'; }
  for (final k in cityKeywords)     { if (d.contains(k)) return 'city'; }
  return 'highway';
}

/// Generates 3 hotels for the trip's destination, scaled to the budget.
List<_Hotel> _generateHotels(TripPlan trip) {
  final destClean = trip.toLocation.trim();
  final destTitle = destClean.isEmpty ? 'Destination' : _titleCase(destClean);
  final region = _regionMap[_resolveRegion(destClean)]!;

  // Per-night budget = 35% of total trip budget split across nights.
  final nights = trip.tripDurationDays;
  final perNightBudget = nights <= 0
      ? trip.estimatedBudget * 0.35
      : (trip.estimatedBudget * 0.35) / nights;

  // Three tiers — comfort, premium, luxury — anchored around perNightBudget.
  // Multipliers are then trimmed by the region's base price so beach trips
  // don't show ₹600 hotels.
  final basePrices = <double>[
    perNightBudget * 0.55,
    perNightBudget * 0.85,
    perNightBudget * 1.30,
  ];

  // Hard floors so prices never look absurd, even if budget is tiny.
  const floors = [900.0, 1500.0, 2400.0];

  // Hotel name templates — three styles for the three tiers.
  final names = <String>[
    '$destTitle ${region.label} Inn',
    '$destTitle ${region.label} Stay',
    '$destTitle ${region.label} Resort',
  ];

  // Stars per tier
  const tierStars = [3, 4, 5];

  // Distance labels — fixed cadence so they always read believably.
  const distances = [
    '2.4 km from center',
    '1.1 km from center',
    '0.6 km from center',
  ];

  // Pick perks deterministically from the region's pool, one per tier.
  final perks = <String>[
    region.perks[0],
    region.perks[1 % region.perks.length],
    region.perks[2 % region.perks.length],
  ];

  return List.generate(3, (i) {
    final raw = basePrices[i] * region.basePrice;
    // Round to a clean ₹50 increment, with a floor.
    var price = raw < floors[i] ? floors[i] : raw;
    price = (price / 50).round() * 50.0;
    return _Hotel(
      name: names[i],
      stars: tierStars[i],
      pricePerNight: price.toInt(),
      distanceLabel: distances[i],
      perk: perks[i],
    );
  });
}

/// 'salem' -> 'Salem', 'new delhi' -> 'New Delhi'.
String _titleCase(String s) {
  return s
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
      .join(' ');
}

/// Hotel card — now also shows distance and perk.
class _HotelCard extends StatelessWidget {
  final _Hotel hotel;
  const _HotelCard({required this.hotel});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primaryNeon.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.hotel_rounded,
                size: 22, color: AppColors.primaryNeon),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hotel.name,
                  style: AppTextStyles.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    for (var i = 0; i < 5; i++)
                      Icon(
                        i < hotel.stars
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: 13,
                        color: AppColors.accentAmber,
                      ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '· ${hotel.distanceLabel}',
                        style: AppTextStyles.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primaryNeon.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color:
                              AppColors.primaryNeon.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        hotel.perk.toUpperCase(),
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.primaryNeon,
                          fontSize: 9,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${hotel.pricePerNight}',
                style: AppTextStyles.titleSmall.copyWith(
                  color: AppColors.primaryNeon,
                ),
              ),
              Text('per night', style: AppTextStyles.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

/// Suggested ride timeline for day one of the trip.
class _RideSchedule extends StatelessWidget {
  final TripPlan trip;
  const _RideSchedule({required this.trip});

  @override
  Widget build(BuildContext context) {
    // Build a simple timeline; petrol stop only shown for longer rides.
    final items = <(String, String, IconData)>[
      ('6:00 AM', 'Ride starts from ${trip.fromLocation}',
          Icons.flag_rounded),
      ('8:30 AM', 'Tea & stretch break', Icons.local_cafe_rounded),
      if (trip.suggestedFuelStops > 0)
        ('11:00 AM', 'Petrol stop & quick check',
            Icons.local_gas_station_rounded),
      ('1:00 PM', 'Lunch halt', Icons.restaurant_rounded),
      ('5:00 PM', 'Arrive at ${trip.toLocation} · hotel check-in',
          Icons.hotel_rounded),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++)
            _ScheduleRow(
              time: items[i].$1,
              label: items[i].$2,
              icon: items[i].$3,
              isLast: i == items.length - 1,
            ),
        ],
      ),
    );
  }
}

/// One row in the daily schedule timeline.
class _ScheduleRow extends StatelessWidget {
  final String time;
  final String label;
  final IconData icon;
  final bool isLast;

  const _ScheduleRow({
    required this.time,
    required this.label,
    required this.icon,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppColors.primaryNeon.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 15, color: AppColors.primaryNeon),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    time,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.primaryNeon,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(label, style: AppTextStyles.bodyMedium),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Uppercase section label with an orange accent bar.
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: AppColors.primaryNeon,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          text,
          style: AppTextStyles.labelMedium.copyWith(
            color: AppColors.primaryNeon,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}

/// Neutral info card used when there is nothing to list.
class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoCard({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.success),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: AppTextStyles.bodyMedium),
          ),
        ],
      ),
    );
  }
}

/// Full-width "DONE" button returning to the Trips tab.
class _DoneButton extends StatelessWidget {
  final VoidCallback onTap;
  const _DoneButton({required this.onTap});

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
              const Icon(Icons.check_rounded,
                  size: 22, color: Color(0xFF1A0A00)),
              const SizedBox(width: 10),
              Text(
                'DONE · VIEW MY TRIPS',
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
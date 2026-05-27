import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/trip_plan.dart';

/// Holds the list of trips the rider has planned.
///
/// In-memory for the MVP (resets on app restart). When the `trips/`
/// Firestore collection is wired in a later chunk, this notifier becomes
/// the single place that reads/writes — screens won't need to change.
class TripPlannerNotifier extends Notifier<List<TripPlan>> {
  @override
  List<TripPlan> build() => const [];

  /// Adds a newly planned trip to the top of the list.
  void addTrip(TripPlan trip) {
    state = [trip, ...state];
  }

  /// Removes a trip by id.
  void removeTrip(String id) {
    state = state.where((t) => t.id != id).toList();
  }
}

final tripPlannerProvider =
    NotifierProvider<TripPlannerNotifier, List<TripPlan>>(
  TripPlannerNotifier.new,
);

/// The next upcoming trip (earliest start date), or null if none planned.
/// Used later to feed the Home dashboard's "Upcoming Trips" section.
final nextTripProvider = Provider<TripPlan?>((ref) {
  final trips = ref.watch(tripPlannerProvider);
  if (trips.isEmpty) return null;
  final sorted = [...trips]
    ..sort((a, b) => a.startDate.compareTo(b.startDate));
  return sorted.first;
});

/// A planned motorcycle trip in MARVIZ AI.
///
/// Stores the raw user inputs from the Trip Planner form and exposes
/// computed estimates (fuel, cost, toll, duration) as getters, so the
/// results screen can display them without re-running calculations.
class TripPlan {
  final String id;
  final String fromLocation;
  final String toLocation;
  final DateTime startDate;
  final DateTime endDate;
  final int maxMembers;
  final String bikeName;
  final double bikeMileage; // km per litre
  final double distanceKm;
  final double estimatedBudget; // rupees — the user's own estimate
  final double petrolPricePerLitre; // rupees
  final DateTime createdAt;

  const TripPlan({
    required this.id,
    required this.fromLocation,
    required this.toLocation,
    required this.startDate,
    required this.endDate,
    required this.maxMembers,
    required this.bikeName,
    required this.bikeMileage,
    required this.distanceKm,
    required this.estimatedBudget,
    required this.petrolPricePerLitre,
    required this.createdAt,
  });

  // ---- Smart calculations (spec Section 4) -------------------------------

  /// Fuel needed for the trip: distance / mileage.
  double get fuelNeededLitres =>
      bikeMileage <= 0 ? 0 : distanceKm / bikeMileage;

  /// Total fuel cost: litres needed x petrol price.
  double get fuelCost => fuelNeededLitres * petrolPricePerLitre;

  /// Rough toll buffer. Bikes are often exempt on Indian highways, so
  /// this is a conservative ~Rs 1.3/km cushion for the budget, not exact.
  double get tollEstimate => distanceKm * 1.3;

  /// Estimated riding hours at a safe blended average of 45 km/h.
  double get estimatedRideHours => distanceKm / 45.0;

  /// Inclusive trip length in days.
  int get tripDurationDays => endDate.difference(startDate).inDays + 1;

  /// Suggested fuel stops, assuming ~250 km of comfortable range per refuel.
  int get suggestedFuelStops {
    final stops = (distanceKm / 250).ceil() - 1;
    return stops < 0 ? 0 : stops;
  }

  /// Core estimated trip cost = fuel + toll. Hotels/food appear separately
  /// on the results screen as recommendations.
  double get estimatedTripCost => fuelCost + tollEstimate;

  /// Whether the rider's own budget comfortably covers the estimate.
  bool get isWithinBudget => estimatedBudget >= estimatedTripCost;

  // ---- Serialization (ready for future Firestore wiring) -----------------

  Map<String, dynamic> toMap() => {
        'id': id,
        'fromLocation': fromLocation,
        'toLocation': toLocation,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'maxMembers': maxMembers,
        'bikeName': bikeName,
        'bikeMileage': bikeMileage,
        'distanceKm': distanceKm,
        'estimatedBudget': estimatedBudget,
        'petrolPricePerLitre': petrolPricePerLitre,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TripPlan.fromMap(Map<String, dynamic> map) => TripPlan(
        id: map['id'] as String,
        fromLocation: map['fromLocation'] as String,
        toLocation: map['toLocation'] as String,
        startDate: DateTime.parse(map['startDate'] as String),
        endDate: DateTime.parse(map['endDate'] as String),
        maxMembers: (map['maxMembers'] as num).toInt(),
        bikeName: map['bikeName'] as String,
        bikeMileage: (map['bikeMileage'] as num).toDouble(),
        distanceKm: (map['distanceKm'] as num).toDouble(),
        estimatedBudget: (map['estimatedBudget'] as num).toDouble(),
        petrolPricePerLitre: (map['petrolPricePerLitre'] as num).toDouble(),
        createdAt: DateTime.parse(map['createdAt'] as String),
      );

  TripPlan copyWith({
    String? id,
    String? fromLocation,
    String? toLocation,
    DateTime? startDate,
    DateTime? endDate,
    int? maxMembers,
    String? bikeName,
    double? bikeMileage,
    double? distanceKm,
    double? estimatedBudget,
    double? petrolPricePerLitre,
    DateTime? createdAt,
  }) {
    return TripPlan(
      id: id ?? this.id,
      fromLocation: fromLocation ?? this.fromLocation,
      toLocation: toLocation ?? this.toLocation,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      maxMembers: maxMembers ?? this.maxMembers,
      bikeName: bikeName ?? this.bikeName,
      bikeMileage: bikeMileage ?? this.bikeMileage,
      distanceKm: distanceKm ?? this.distanceKm,
      estimatedBudget: estimatedBudget ?? this.estimatedBudget,
      petrolPricePerLitre: petrolPricePerLitre ?? this.petrolPricePerLitre,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
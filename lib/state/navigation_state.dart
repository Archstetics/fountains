//tracking navigation state
import 'package:latlong2/latlong.dart';
import '../models/fountain.dart';

class NavigationState {
  final List<LatLng> routePoints;
  final List<dynamic> routeSteps;
  final double? routeDistance;
  final double? routeDuration;
  final Fountain? selectedFountain;

  NavigationState({
    this.routePoints = const [],
    this.routeSteps = const [],
    this.routeDistance,
    this.routeDuration,
    this.selectedFountain,
  });

  NavigationState copyWith({
    List<LatLng>? routePoints,
    List<dynamic>? routeSteps,
    double? routeDistance,
    double? routeDuration,
    Fountain? selectedFountain,
  }) {
    return NavigationState(
      routePoints: routePoints ?? this.routePoints,
      routeSteps: routeSteps ?? this.routeSteps,
      routeDistance: routeDistance ?? this.routeDistance,
      routeDuration: routeDuration ?? this.routeDuration,
      selectedFountain: selectedFountain ?? this.selectedFountain,
    );
  }

  NavigationState clearNavigation() {
    return NavigationState(
      routePoints: [],
      routeSteps: [],
      routeDistance: null,
      routeDuration: null,
      selectedFountain: selectedFountain,
    );
  }
}
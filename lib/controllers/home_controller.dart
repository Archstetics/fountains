// Controls state of homepage
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../utils/map_utils.dart';
import '../models/fountain.dart';
import '../state/navigation_state.dart';
import '../utils/fountain_service.dart';
import '../utils/route_service.dart';
import '../utils/constants.dart';

class HomeController extends ChangeNotifier {
  // ChangeNotifier is  a "smart data container" that can tell widgets when something has changed.
  // Called by the UI when interaction need to enable/disable flags to open/close widgets


  // flags
  bool showButtonLabels = false;
  bool showNearbyFountains = false;
  bool showFountainSheet = false;
  bool showNavigationOverview = false;
  bool showNavigation = false;
  bool showAddFountain = false;
  bool isModifyingFountain = false;
  bool hasArrivedAtFountain = false;

  // fountains fields
  Fountain? fountainToModify;
  Fountain? selectedFountain;

  // navigation fields
  NavigationState _navigationState = NavigationState();
  List<LatLng> get routePoints => _navigationState.routePoints;
  List<dynamic> get routeSteps => _navigationState.routeSteps;
  double? get routeDistance => _navigationState.routeDistance;
  double? get routeDuration => _navigationState.routeDuration;

  // heading fields
  double _heading = 0.0;
  double get currentHeading => _heading;


  // route updating fields
  bool _acceptRouteUpdates = false;
  bool _routeInFlight = false; // tracks active requests
  DateTime? _lastRouteFetch; // Last routing request timestamp
  static const Duration _minRouteInterval = Duration(seconds: 2);
  
  void updateData() {
    notifyListeners();
  }

  Future<void> addNewFountain(LatLng location, List<Fountain> fountains) async {
    try {
      final newFountain = await FountainService.createFountainFromLocation(location);
      fountains.add(newFountain);
      
      showAddFountain = false;
      isModifyingFountain = false;
      fountainToModify = null;
      notifyListeners();
      
      return Future.value(); // Success
    } catch (e) {
      return Future.error(e);
    }
  }

  Future<void> modifyFountainLocation(Fountain fountainToUpdate, LatLng newLocation, List<Fountain> fountains) async {
    try {
      final index = fountains.indexWhere((f) => f.name == fountainToUpdate.name);
      if (index != -1) { // index == -1 -> not found

        final updatedFountain = await FountainService.modifyFountainLocationAndName(fountainToUpdate, newLocation);
        fountains[index] = updatedFountain;
        
        if (selectedFountain?.name == fountainToUpdate.name) {
          selectedFountain = fountains[index];
        }
      }
      
      showAddFountain = false;
      isModifyingFountain = false;
      fountainToModify = null;
      showFountainSheet = true;
      notifyListeners();
    } catch (e) {
      
      showAddFountain = false;
      isModifyingFountain = false;
      fountainToModify = null;
      showFountainSheet = true;
      notifyListeners();
      
      rethrow; //Close mfs and throw error in the ui
    }
  }

  Future<void> updateRoute(LatLng userLocation, Fountain fountain) async {
    //Don't update if navigation isn't active
    if (!_acceptRouteUpdates) return;
    
    //Skip if already fetching
    if (_routeInFlight) return;

    final now = DateTime.now();
    final hasRoute = routePoints.isNotEmpty;

    // time throttle
    if (hasRoute && _lastRouteFetch != null) {
      final timeSinceLastFetch = now.difference(_lastRouteFetch!);
      if (timeSinceLastFetch < _minRouteInterval) {
        return; // Skip this fetch - not enough time passed
      }
    }

    _routeInFlight = true;
    try {
      final result = await fetchFountainRoute( //route_service.dart
        start: userLocation,
        end: LatLng(fountain.latitude, fountain.longitude),
        apiKey: MapConstants.openRouteServApiKey,
      );

      // Check if navigation ended while waiting
      if (!_acceptRouteUpdates) return;
      
      _navigationState = _navigationState.copyWith(
        routePoints: result['points'],
        routeDistance: result['distance']?.toDouble(),
        routeDuration: result['duration']?.toDouble(),
        routeSteps: result['steps'] ?? [],
      );
      
      _lastRouteFetch = now;
      notifyListeners();
    } catch (e) {
      debugPrint("Error fetching route: $e");
    } finally {
      _routeInFlight = false;
    }
  }

  void checkArrival(LatLng userLocation) {
    if (selectedFountain != null && showNavigation) {
      final fountainLocation = LatLng(selectedFountain!.latitude, selectedFountain!.longitude);
      
      // Use MapUtils instead of private method
      if (MapUtils.isWithinDistance(userLocation, fountainLocation, 15.0) && !hasArrivedAtFountain) {
        hasArrivedAtFountain = true;
        notifyListeners();
      }
    }
  }

  void updateFountainStatus(bool isWorking, List<Fountain> fountains) {
    if (selectedFountain != null) {
      final index = fountains.indexWhere((f) => f.name == selectedFountain!.name);
      if (index != -1) {
        fountains[index].isWorking = isWorking;
        selectedFountain = fountains[index]; // Update selected fountain reference
        notifyListeners();
      }
    }
  }

  void deleteFountain(List<Fountain> fountains) {
    if (selectedFountain != null) {
      final index = fountains.indexWhere((f) => f.name == selectedFountain!.name);
      if (index != -1) {
        fountains.removeAt(index);
        selectedFountain = null;
        showFountainSheet = false;
        notifyListeners();
      }
    }
  }

  void updateHeading(double rawHeadingDeg) {
    if (rawHeadingDeg.isNaN || rawHeadingDeg < 0) return;
    _heading = _smoothAngle(_heading, rawHeadingDeg, 0.25);
    notifyListeners();
  }

  double _smoothAngle(double current, double target, double alpha) {
    double diff = (target - current + 540) % 360 - 180;
    return (current + diff * alpha) % 360;
  }

  void closeButtonLabels() {
    if (showButtonLabels) {
      showButtonLabels = false;
      notifyListeners();
    }
  }

  void toggleButtonLabels() {
    showButtonLabels = !showButtonLabels;
    notifyListeners();
  }

  void showFountainDetails(Fountain fountain) {
    selectedFountain = fountain;
    showFountainSheet = true;
    notifyListeners();
  }

  void startAddingFountain() {
    showAddFountain = true;
    isModifyingFountain = false;
    fountainToModify = null;
    closeButtonLabels();
    notifyListeners();
  }

  void startModifyingFountain(Fountain fountain) {
    showFountainSheet = false;
    showAddFountain = true;
    isModifyingFountain = true;
    fountainToModify = fountain;
    notifyListeners();
  }

  void startNavigation() {
    showNavigationOverview = false;
    showNavigation = true;
    _acceptRouteUpdates = true;
    notifyListeners();
  }

  void showNavigationOverviewScreen() {
    showFountainSheet = false;
    showNavigationOverview = true;
    showNearbyFountains = false;
    _acceptRouteUpdates = true;
    notifyListeners();
  }

  void backToFountainSheet() {
    showNavigationOverview = false;
    showFountainSheet = true;
    _acceptRouteUpdates = false;
    _navigationState = _navigationState.clearNavigation();
    notifyListeners();
  }

  void exitNavigation() {
    showNavigation = false;
    showNavigationOverview = false;
    showFountainSheet = true;
    hasArrivedAtFountain = false;
    _acceptRouteUpdates = false;
    _heading = 0.0;
    _navigationState = _navigationState.clearNavigation();
    notifyListeners();
  }

  void completeArrival() {
    hasArrivedAtFountain = false;
    showNavigation = false;
    showFountainSheet = true;
    _acceptRouteUpdates = false;
    _heading = 0.0;
    _navigationState = _navigationState.clearNavigation();
    notifyListeners();
  }

  void cancelAddFountain() {
    showAddFountain = false;
    if (isModifyingFountain) {
      showFountainSheet = true;
    }
    isModifyingFountain = false;
    fountainToModify = null;
    notifyListeners();
  }

  void closeFountainSheet() {
    showFountainSheet = false;
    showNavigationOverview = false;
    _acceptRouteUpdates = false;
    notifyListeners();
  }
}
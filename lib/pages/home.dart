import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';

import '../controllers/home_controller.dart';
import '../widgets/home_page_view.dart';
import '../utils/location_service.dart';
import '../utils/map_utils.dart';
import '../utils/constants.dart';
import '../models/fountain.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
} 

class _HomePageState extends State<HomePage> with TickerProviderStateMixin{
  LatLng? userLocation;
  StreamSubscription<Position>? _positionStream;
  late final AnimatedMapController mapController;
  bool _isMapReady = false;
  bool isTrackingUser = true;

  //Map service settings/keys
  String get styleUrl => MapConstants.styleUrl;
  String get apiKey => MapConstants.apiKey;

  // Compass subscription
  StreamSubscription<dynamic>? _compassSub;

  // List of fountains for test purposes (markers)
  final List<Fountain> fountains = [
    Fountain(name: "McClellan Ranch Preserve", latitude: 37.313072, longitude: -122.063695, isWorking: true),
    Fountain(name: "Jollyman Park Playground", latitude: 37.327872, longitude: -122.012345, isWorking: true),
    Fountain(name: "Cupertino Memorial Park", latitude: 37.322595, longitude: -122.032369, isWorking: false),
    Fountain(name: "Library Field Fountain", latitude: 37.322183, longitude: -122.041483, isWorking: true),
    Fountain(name: "Blackberry Farm Picnic Area", latitude: 37.324512, longitude: -122.025678, isWorking: true),
    Fountain(name: "Apple Park Visitor Center", latitude: 37.334606, longitude: -122.009102, isWorking: true),
  ];
  

  @override
  void initState() {
    super.initState();
    mapController = AnimatedMapController(vsync: this);
    _initializeLocation();
    _startCompass();
  }

  @override
  void dispose() {
    _positionStream?.cancel(); // Cancel the position stream when disposing
    _compassSub?.cancel();
    mapController.dispose();
    super.dispose();
  }

  Future<void> _initializeLocation() async {
    try {
      final location = await LocationService.getCurrentLocation();
      setState(() {
        userLocation = location;
      });
      _startLocationUpdates();
    } catch (e) {
      debugPrint("Error getting location: $e");
    }
  }

  void _startCompass() {
    final controller = Provider.of<HomeController>(context, listen: false);
    _compassSub = FlutterCompass.events?.listen((event) {
      final heading = event.heading;
      if (heading != null && controller.showNavigation) {
        controller.updateHeading(heading);
      }
    });
  }

  void _startLocationUpdates() {
    final controller = Provider.of<HomeController>(context, listen: false);
    
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best, 
        distanceFilter: 1
      ),
    ).listen((Position pos) {
      final newLocation = LatLng(pos.latitude, pos.longitude);
      setState(() {
        userLocation = newLocation;
      });

      if (controller.showNavigation) {
        // Use GPS course as fallback when moving fast
        if (pos.heading >= 0 && pos.speed > 1.0) {
          controller.updateHeading(pos.heading);
        }
        controller.checkArrival(newLocation);
      }

      if (_isMapReady && isTrackingUser && !controller.showAddFountain) {
        if (controller.showNavigation) {
          mapController.animateTo(
            dest: newLocation, //no offset
            zoom: mapController.mapController.camera.zoom,
            rotation: controller.currentHeading,
            duration: const Duration(milliseconds: MapConstants.mapTransitionDuration),
          );
        } else if (!controller.showFountainSheet && !controller.showNavigationOverview) {
          // offset, no rotation
          final offsetLocation = MapUtils.getOffsetLocation(newLocation, mapController.mapController);
          mapController.animateTo(
            dest: offsetLocation,
            zoom: mapController.mapController.camera.zoom,
            duration: const Duration(milliseconds: MapConstants.mapTransitionDuration),
          );
        }
      }

      if (controller.showNavigation || controller.showNavigationOverview) {
        controller.updateRoute(newLocation, controller.selectedFountain!);
      }
    });
  }

  void _onMapInteraction() {
    final controller = Provider.of<HomeController>(context, listen: false);
    if (!controller.showFountainSheet && !controller.showNavigationOverview) {
      setState(() {
        isTrackingUser = false;
      });
    }
  }

  void _onReposition() {
    final controller = Provider.of<HomeController>(context, listen: false);
    
    setState(() {
      isTrackingUser = true;
    });
    
    if (_isMapReady && userLocation != null) {
      if (controller.showNavigation) {
        // no offset + heading (navigation)
        mapController.animateTo(
          dest: userLocation!,
          zoom: MapConstants.defaultZoom,
          rotation: controller.currentHeading,
          duration: const Duration(milliseconds: MapConstants.mapTransitionDuration),
        );
      } else {
        // no noavigation: offset & no heading
        final offsetUserLocation = MapUtils.getOffsetLocationForZoom(userLocation!, MapConstants.defaultZoom);
        mapController.animateTo(
          dest: offsetUserLocation,
          zoom: MapConstants.defaultZoom,
          rotation: 0.0,
          duration: const Duration(milliseconds: MapConstants.mapTransitionDuration),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeController>(
      builder: (context, controller, child) {
        return Scaffold(
          body: userLocation == null
              ? const Center(child: CircularProgressIndicator())
              : HomePageView(
                  userLocation: userLocation!,
                  mapController: mapController,
                  isMapReady: _isMapReady,
                  isTrackingUser: isTrackingUser,
                  fountains: fountains,
                  onMapReady: () => setState(() => _isMapReady = true),
                  onMapInteraction: _onMapInteraction,
                  onReposition: _onReposition,
                  onEnableTracking: () => setState(() => isTrackingUser = true),
                ),
        );
      },
    );
  }
}
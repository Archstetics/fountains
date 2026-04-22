import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../utils/constants.dart';
import 'package:provider/provider.dart';
import '../controllers/home_controller.dart';

class CustomMap extends StatelessWidget{
  final LatLng? center;  // User's location
  final List<Marker> markers;
  final String styleUrl; // Mapbox style URL
  final String apiKey; // Mapbox API key
  final MapController? mapController;
  final List<LatLng> routePoints;
  final VoidCallback? onMapInteraction;
  final VoidCallback? onMapReady;

  const CustomMap({
    super.key,
    required this.center,
    required this.markers,
    required this.styleUrl,
    required this.apiKey,
    this.mapController,
    this.routePoints = const [],
    this.onMapInteraction,
    this.onMapReady,
  });

  @override
  Widget build(BuildContext context) {
    if (center == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Consumer<HomeController>(
      builder: (context, controller, child) {
        return FlutterMap(
          mapController: mapController,
          options: MapOptions(
            initialCenter: center!,
            initialZoom: MapConstants.defaultZoom,
            keepAlive: true,
            interactionOptions: InteractionOptions(
              flags: controller.showAddFountain ? InteractiveFlag.all & ~InteractiveFlag.rotate // every interaction except rotation if showaddfount
                  : InteractiveFlag.all, // otherwise keep all interactions
            ),
            onTap: (_, __) => onMapInteraction?.call(),
            onPositionChanged: (position, hasGesture) {
              if (hasGesture) {
                onMapInteraction?.call();
              }
            },
            onMapReady: () => onMapReady?.call(),
          ),
          children: [
            TileLayer(
              urlTemplate: MapConstants.styleUrl,
              subdomains: const ['a', 'b', 'c', 'd'],
              retinaMode: RetinaMode.isHighDensity(context),
              minZoom: 0,
              maxZoom: 19,
            ),
            
            if (routePoints.isNotEmpty) ...[
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: routePoints,
                    strokeWidth: 8.0,
                    color: const Color.fromARGB(255, 181, 253, 183),
                  ),
                ],
              ),
            ],
            MarkerLayer(
              markers: [
                ...markers, 
              ],
              rotate: true,
            ),
          ],
        );
      }
    );
  }
}
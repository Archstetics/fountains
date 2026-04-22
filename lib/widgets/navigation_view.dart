import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

class NavigationView extends StatefulWidget {
  final List<dynamic> steps; // List of step maps from API
  final List<LatLng> routePoints; // List of LatLng points for the route
  final double totalDistance;
  final double totalDuration;
  final LatLng userLocation;
  final VoidCallback onExit;
  final VoidCallback onReposition;
  final VoidCallback? onMapInteraction;
  final Function(LatLng) onLocationUpdate;

  const NavigationView({
    super.key,
    required this.steps,
    required this.routePoints,
    required this.totalDistance,
    required this.totalDuration,
    required this.userLocation,
    required this.onExit,
    required this.onReposition,
    required this.onLocationUpdate,
    this.onMapInteraction,
  });

  @override
  State<NavigationView> createState() => _NavigationViewState();
}

class _NavigationViewState extends State<NavigationView> {
  int currentStepIndex = 0;
  bool isTrackingUser = true;

  void updateLocation(LatLng newLocation) {
    _updateStepIndex(newLocation);
  }

  void _updateStepIndex(LatLng userLatLng) {
    // bound check
    if (widget.steps.isEmpty || currentStepIndex >= widget.steps.length) {
      return;
    }

    // user iclose to the next step
    for (int i = currentStepIndex + 1; i < widget.steps.length; i++) {
      final step = widget.steps[i];
      if (step['way_points'] != null && step['way_points'].isNotEmpty) {
        final stepLatLng = _getStepLatLng(step);
        final distance = Distance().as(LengthUnit.Meter, userLatLng, stepLatLng);
        if (distance < 20) { // 20 meters threshold
          setState(() {
            currentStepIndex = i;
          });
          break;
        }
      }
    }

     // Additional safety check
    if (currentStepIndex >= widget.steps.length) {
      setState(() {
        currentStepIndex = widget.steps.length - 1;
      });
    }
  }

  //tracking state on reposition pressed
  void _onRepositionPressed() {
    setState(() {
      isTrackingUser = true;
    });
    widget.onReposition();
  }

  LatLng _getStepLatLng(Map step) {
    if (step['way_points'] != null && step['way_points'].isNotEmpty) {
      final idx = step['way_points'][0];
      if (idx >= 0 && idx < widget.routePoints.length) {
        return widget.routePoints[idx];
      }
    }
    return widget.userLocation;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.steps.isEmpty || currentStepIndex >= widget.steps.length) {
      // empty widget if no valid step
      return const SizedBox.shrink();
    }

    final step = widget.steps[currentStepIndex];
    final remainingDistance = widget.steps
        .sublist(currentStepIndex)
        .fold<double>(0, (sum, s) => sum + (s['distance'] as num).toDouble());
    final remainingDuration = widget.steps
        .sublist(currentStepIndex)
        .fold<double>(0, (sum, s) => sum + (s['duration'] as num).toDouble());

    IconData directionIcon;
    switch (step['type']) {
      case 0: directionIcon = Icons.straight; break; // continue
      case 1: directionIcon = Icons.turn_right; break;
      case 2: directionIcon = Icons.turn_left; break;
      case 3: directionIcon = Icons.u_turn_left; break;
      default: directionIcon = Icons.directions; break;
    }

    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 181, 253, 183),
            borderRadius: BorderRadius.circular(15),
          ),
          constraints: const BoxConstraints(maxHeight: 140),
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(directionIcon, color: Colors.black, size: 32),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        step['instruction'],
                        style: const TextStyle(color: Colors.black, fontSize: 20),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.directions_walk, color: Colors.black, size: 20),
                        const SizedBox(width: 4),
                        Text('${(remainingDistance / 1000).toStringAsFixed(2)} km',
                            style: const TextStyle(color: Colors.black)),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(Icons.timer, color: Colors.black, size: 20),
                        const SizedBox(width: 4),
                        Text('${(remainingDuration / 60).ceil()} min',
                            style: const TextStyle(color: Colors.black)),
                      ],
                    ),
                  ],
                ),
                
              ],
            ),
          ),
        ),
        SizedBox(
          height: 10,
        ),
        Align(
                alignment: Alignment.centerRight,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[900],
                    borderRadius: BorderRadius.circular(15),
                  ),
                  height: 55,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: double.infinity,
                        child: TextButton.icon(
                          onPressed: _onRepositionPressed, 
                          icon: const Icon(Icons.location_pin),
                          label: const Text('Reposition'),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: widget.onExit, 
                          label: const Text('Exit'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/fountain.dart';

class NavigationOverview extends StatelessWidget {
  final Fountain fountain;
  final LatLng userLocation;
  final double distanceMeters;
  final int durationSeconds;
  final VoidCallback onStartNavigation;
  final VoidCallback onBack;

  const NavigationOverview({
    super.key,
    required this.fountain,
    required this.userLocation,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.onStartNavigation,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
     // time estimate
    final durationMinutes = (durationSeconds / 60).ceil();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16),
          child: Align(
            alignment: Alignment.topLeft,
            child: InkWell(
              onTap: onBack,
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Icon(Icons.arrow_back, color: Colors.white, size: 22),
              )
            )
          )
        ),  
        Card(
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          color: Colors.grey[900],
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  'Fountain in ${fountain.name}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.directions_walk, color: Colors.white, size: 20,),
                        const SizedBox(width: 5),
                        Text('${(distanceMeters / 1000).toStringAsFixed(2)} km',
                          style: const TextStyle(color: Colors.white, fontSize: 16)),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(Icons.access_time, color: Colors.white, size: 20,),
                        const SizedBox(width: 5),
                        Text('$durationMinutes min',
                          style: const TextStyle(color: Colors.white, fontSize: 16)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        Padding(
          padding: const EdgeInsets.only(bottom: 50, left: 16, right: 16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onStartNavigation,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 181, 253, 183),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.symmetric(vertical: 18),
              ),
              child: const Text(
                'Start',
                style: TextStyle(fontSize: 18, color: Color.fromARGB(255, 0, 0, 0)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map/flutter_map.dart';

class FloatingButtonIsland extends StatelessWidget {
  final bool showButtonLabels;
  final LatLng? userLocation;
  final MapController mapController;
  final VoidCallback onToggleNearbyFountains;
  final VoidCallback onToggleButtonLabels;
  final VoidCallback onReposition;
  final VoidCallback onAddFountain;
  final VoidCallback? onCloseLabels;

  const FloatingButtonIsland({
    super.key,
    required this.showButtonLabels,
    required this.userLocation,
    required this.mapController,
    required this.onToggleNearbyFountains,
    required this.onToggleButtonLabels,
    required this.onReposition,
    required this.onAddFountain,
    this.onCloseLabels
  });

  Widget _buildIslandButton(Widget icon, String label, bool showLabel, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: InkWell(
        onTap: () {
          onPressed();
          onCloseLabels?.call();
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSize( //animation on labels
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                child: AnimatedOpacity(
                  opacity: showLabel ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  child: showLabel
                    ? Padding(
                        padding: const EdgeInsets.only(left: 8.0, right: 24),
                        child: Text(
                          label,
                          style: const TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      )
                    : const SizedBox(width: 0), // Collapsed state
                ),
              ),
              icon, // just use the icon directly
            ],
          ),
        ),
      ),
    );
  }
  

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 50,
      right: 16,
      child: Card(
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        color: const Color.fromARGB(255, 34, 34, 34),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _buildIslandButton(Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color.fromARGB(255, 181, 253, 183),
                    width: 6.0,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Image.asset(
                  'assets/icons/user_avatar.png',
                  width: 20,
                  height: 20,
                  fit: BoxFit.cover,
                ),
                ), "Reposition Map", showButtonLabels, onReposition),
              _buildIslandButton(Icon(Icons.add, color: Colors.white, size: 35), "Add a fountain", showButtonLabels, onAddFountain),
              _buildIslandButton(Icon(Icons.search, color: Colors.white, size: 30), "Fountains near me", showButtonLabels, onToggleNearbyFountains),
            ],
          ),
        ),
      ),
    );
  }
}
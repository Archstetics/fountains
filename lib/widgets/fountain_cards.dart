import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/fountain.dart';
import 'fountain_card_item.dart';

class FountainCards extends StatelessWidget {
  final List<Fountain> fountains;
  final LatLng userLocation;
  final void Function(Fountain) onFountainTap;

  const FountainCards({
    super.key,
    required this.fountains,
    required this.userLocation,
    required this.onFountainTap,
  });

  @override
  Widget build(BuildContext context) {
    final Distance distance = const Distance();

    final closestWorkingFountains = List<Fountain>.from(
      fountains.where((f) => f.isWorking)
      )
      ..sort((a, b) {
        final dA = distance(LatLng(a.latitude, b.longitude), userLocation);
        final dB = distance(LatLng(b.latitude, b.longitude), userLocation);
        return dA.compareTo(dB);
      }); // See later how to limit the number of fountains displayed
    
    return SizedBox(
      height: 280,
      child: ListView.separated(
         scrollDirection: Axis.horizontal,
         padding: const EdgeInsets.only(left: 30),
         itemCount: closestWorkingFountains.length,
         separatorBuilder: (_, __) => const SizedBox(width: 5),
         itemBuilder:
         (context, index) {
           final fountain = closestWorkingFountains[index];
           final double distMeters = distance(
             LatLng(fountain.latitude, fountain.longitude),
             userLocation,
           );
       
           return GestureDetector(
             onTap: () => onFountainTap(fountain),
             child: FountainCardItem(
               fountain: fountain, 
               distMeters: distMeters, 
             )
           );
         },
              ),
    );
  }
}
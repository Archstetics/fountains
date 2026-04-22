import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter/foundation.dart';

class GeocodingService {
  static Future<String> getStreetNameFromCoordinates(LatLng location) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        location.latitude, 
        location.longitude
      );
      
      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        
        String? streetName = placemark.street;
        String? thoroughfare = placemark.thoroughfare;
        String? name = placemark.name;
        
        String selectedName = '';
        
        if (streetName != null && streetName.isNotEmpty) {
          selectedName = streetName;
        } else if (thoroughfare != null && thoroughfare.isNotEmpty) {
          selectedName = thoroughfare;
        } else if (name != null && name.isNotEmpty) {
          selectedName = name;
        }
        
        if (selectedName.isNotEmpty) {
          return _removeStreetNumber(selectedName);
        }
      }
    } catch (e) {
      debugPrint("Error getting location name: $e");
    }
    
    return "Unknown Location";
  }

  // Nuovo metodo per rimuovere il numero civico
  static String _removeStreetNumber(String streetName) {
    // Rimuovi numeri civici dall'inizio della stringa (es. "123 Via Roma" -> "Via Roma")
    streetName = streetName.replaceAll(RegExp(r'^\d+\s*'), '');
    
    // Rimuovi numeri civici alla fine della stringa (es. "Via Roma 123" -> "Via Roma")
    streetName = streetName.replaceAll(RegExp(r'\s*\d+\s*$'), '');
    
    // Rimuovi numeri civici nel mezzo con formato "Via Roma, 123" -> "Via Roma"
    streetName = streetName.replaceAll(RegExp(r',\s*\d+.*$'), '');
    
    // Rimuovi spazi extra
    streetName = streetName.trim();
    
    return streetName;
  }

  static String cleanFountainName(String name) {
    if (name.trim().isEmpty) {
      return "New Fountain";
    }
    
    // Prima rimuovi il numero civico se presente
    name = _removeStreetNumber(name);
    
    // Poi applica la pulizia esistente
    name = name.replaceAll(RegExp(r'\b(Street|St|Avenue|Ave|Road|Rd|Boulevard|Blvd|Drive|Dr|Lane|Ln|Way)\b', caseSensitive: false), '');
    name = name.replaceAll(RegExp(r'\s+'), ' ').trim();
    
    if (name.isEmpty) {
      return "New Fountain";
    }
    
    if (!name.toLowerCase().contains('fountain')) {
      name = "$name Fountain";
    }
    
    name = name.replaceAll(RegExp(r'\bFountain\s+Fountain\b', caseSensitive: false), 'Fountain');
    
    return name.split(' ').map((word) => 
      word.isNotEmpty ? word[0].toUpperCase() + word.substring(1).toLowerCase() : word
    ).join(' ');
  }
}
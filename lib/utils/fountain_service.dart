// Handles Fountains creation and location modification
import 'package:latlong2/latlong.dart';
import '../models/fountain.dart';
import 'geocoding_service.dart';

class FountainService {
  static Future<Fountain> createFountainFromLocation(LatLng location) async {
    String streetName = await GeocodingService.getStreetNameFromCoordinates(location);
    String fountainName = GeocodingService.cleanFountainName(streetName);
    
    return Fountain(
      name: fountainName,
      latitude: location.latitude,
      longitude: location.longitude,
      isWorking: true,
    );
  }

  static Future<Fountain> modifyFountainLocationAndName(Fountain fountain, LatLng newLocation) async {
  try {
    final newStreetName = await GeocodingService.getStreetNameFromCoordinates(newLocation);
    final newName = GeocodingService.cleanFountainName(newStreetName);
    
    return Fountain(
      name: newName,
      latitude: newLocation.latitude,
      longitude: newLocation.longitude,
      isWorking: fountain.isWorking, 
      imageUrl: fountain.imageUrl, // same status and image
    );
  } catch (e) {
    // if geocoding fails, keep original name
    return Fountain(
      name: fountain.name,
      latitude: newLocation.latitude,
      longitude: newLocation.longitude,
      isWorking: fountain.isWorking,
      imageUrl: fountain.imageUrl,
    );
  }
}
}
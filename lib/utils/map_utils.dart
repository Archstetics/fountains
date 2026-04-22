//for offset and crosshair
import 'dart:math';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapUtils {
  static LatLng getOffsetLocation(LatLng center, MapController mapController, {double offsetPixels = -75.0}) {
    final zoom = mapController.camera.zoom;
    
    final metersPerPixel = 156543.03392 * (cos(center.latitude * pi / 180) / pow(2, zoom));
    final offsetMeters = offsetPixels * metersPerPixel;
    final latOffset = offsetMeters / 111320.0;
    
    return LatLng(center.latitude + latOffset, center.longitude);
  }

  static LatLng getOffsetLocationForZoom(LatLng center, double targetZoom, {double offsetPixels = -75.0,}) {
    final metersPerPixel =
        156543.03392 * (cos(center.latitude * pi / 180) / pow(2, targetZoom));
    final offsetMeters = offsetPixels * metersPerPixel;
    final latOffset = offsetMeters / 111320.0;
    return LatLng(center.latitude + latOffset, center.longitude);
  }

  static LatLng getCrosshairLocation(MapController mapController, {double offsetPixels = 100.0}) {
    final currentCenter = mapController.camera.center;
    final zoom = mapController.camera.zoom;
    
    final metersPerPixel = 156543.03392 * (cos(currentCenter.latitude * pi / 180) / pow(2, zoom));
    final offsetMeters = offsetPixels * metersPerPixel;
    final latOffset = offsetMeters / 111320.0;
    
    return LatLng(currentCenter.latitude + latOffset, currentCenter.longitude);
  }

  static double calculateDistance(LatLng point1, LatLng point2) {
    return calculateDistanceFromCoords(
      point1.latitude, 
      point1.longitude, 
      point2.latitude, 
      point2.longitude
    );
  }

  static double calculateDistanceFromCoords(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371000; // Earth radius in meters
    final double lat1Rad = lat1 * (pi / 180);
    final double lat2Rad = lat2 * (pi / 180);
    final double deltaLatRad = (lat2 - lat1) * (pi / 180);
    final double deltaLonRad = (lon2 - lon1) * (pi / 180);

    final double a = (sin(deltaLatRad / 2) * sin(deltaLatRad / 2)) +
        (cos(lat1Rad) * cos(lat2Rad) * sin(deltaLonRad / 2) * sin(deltaLonRad / 2));
    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }

  static bool isWithinDistance(LatLng point1, LatLng point2, double maxDistanceMeters) {
    return calculateDistance(point1, point2) <= maxDistanceMeters;
  }
}
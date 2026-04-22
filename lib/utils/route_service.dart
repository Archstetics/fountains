import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

Future<Map<String, dynamic>> fetchFountainRoute({
  required LatLng start,
  required LatLng end,
  required String apiKey,
}) async {
  final url = 'https://api.openrouteservice.org/v2/directions/foot-walking?api_key=$apiKey&start=${start.longitude},${start.latitude}&end=${end.longitude},${end.latitude}';
  final response = await http.get(Uri.parse(url));
  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    final coords = data['features'][0]['geometry']['coordinates'] as List;
    final points = coords.map<LatLng>((c) => LatLng(c[1], c[0])).toList();
    final segment = data['features'][0]['properties']['segments'][0];
    final distance = segment['distance'] as num; // meters
    final duration = segment['duration'] as num; // seconds
    final steps = segment['steps'] as List;

    return {
      'points': points,
      'distance': distance,
      'duration': duration,
      'steps': steps,
    };
  } else {
    throw Exception('Failed to fetch route: ${response.statusCode}');
  }
}
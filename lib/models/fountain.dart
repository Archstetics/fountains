class Fountain {
  final String name;
  double latitude;
  double longitude;
  bool isWorking;
  String imageUrl;

  Fountain({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.isWorking,
    this.imageUrl = 'assets/images/nasoni.jpg',
  });

  int get markerColor => isWorking ? 0xFF16EE6C : 0xFF888888;
}
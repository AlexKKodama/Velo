class MapboxFeature {
  final String name;
  final double longitude;
  final double latitude;

  const MapboxFeature({
    required this.name,
    required this.longitude,
    required this.latitude,
  });

  factory MapboxFeature.fromJson(Map<String, dynamic> json) {
    final properties = json['properties'] as Map<String, dynamic>;
    final geometry = json['geometry'] as Map<String, dynamic>;
    final coordinates = geometry['coordinates'] as List;

    return MapboxFeature(
      name: properties['name'] as String,
      longitude: (coordinates[0] as num).toDouble(),
      latitude: (coordinates[1] as num).toDouble(),
    );
  }
}

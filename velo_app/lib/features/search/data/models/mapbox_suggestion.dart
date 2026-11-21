class MapboxSuggestion {
  final String name;
  final String mapboxId;
  final String? fullAddress;

  MapboxSuggestion({
    required this.name,
    required this.mapboxId,
    this.fullAddress,
  });

  factory MapboxSuggestion.fromJson(Map<String, dynamic> json) {
    return MapboxSuggestion(
      name: json['name'] as String,
      mapboxId: json['mapbox_id'] as String,
      fullAddress: json['full_address'] as String?,
    );
  }
}

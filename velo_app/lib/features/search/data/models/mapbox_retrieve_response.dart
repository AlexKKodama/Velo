import 'package:velo_app/features/search/data/models/mapbox_feature.dart';

class MapboxRetrieveResponse {
  final List<MapboxFeature> features;

  const MapboxRetrieveResponse({
    required this.features,
  });

  factory MapboxRetrieveResponse.fromJson(Map<String, dynamic> json) {
    return MapboxRetrieveResponse(
      features: (json['features'] as List)
          .map((feature) => MapboxFeature.fromJson(feature))
          .toList(),
    );
  }
}

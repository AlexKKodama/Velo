import 'package:velo_app/features/search/data/models/mapbox_retrieve_response.dart';
import 'package:velo_app/features/search/data/models/mapbox_suggest_response.dart';
import 'package:velo_app/features/search/domain/entities/place.dart';
import 'package:velo_app/features/search/domain/entities/place_suggestion.dart';

class MapboxMapper {
  static List<PlaceSuggestion> toPlaceSuggestion(
    MapboxSuggestResponse response,
  ) {
    return response.suggestions.map((suggestion) {
      return PlaceSuggestion(
        id: suggestion.mapboxId,
        name: suggestion.name,
        address: suggestion.fullAddress,
      );
    }).toList();
  }

  static Place toPlace(MapboxRetrieveResponse response) {
    return Place(
      name: response.features.first.name,
      latitude: response.features.first.latitude,
      longitude: response.features.first.longitude,
    );
  }
}

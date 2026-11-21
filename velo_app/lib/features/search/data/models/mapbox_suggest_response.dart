import 'package:velo_app/features/search/data/models/mapbox_suggestion.dart';

class MapboxSuggestResponse {
  final List<MapboxSuggestion> suggestions;

  MapboxSuggestResponse({
    required this.suggestions,
  });

  factory MapboxSuggestResponse.fromJson(Map<String, dynamic> json) {
    return MapboxSuggestResponse(
      suggestions: (json['suggestions'] as List? ?? [])
          .map(
            (item) => MapboxSuggestion.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }
}

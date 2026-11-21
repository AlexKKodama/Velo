import 'package:velo_app/features/search/domain/entities/place.dart';
import 'package:velo_app/features/search/domain/entities/place_suggestion.dart';

abstract interface class SearchRepository {
  Future<List<PlaceSuggestion>> suggest({
    required String query,
    required String sessionToken,
  });

  Future<Place> retrieve({
    required String suggestionId,
    required String sessionToken,
  });
}

import 'package:velo_app/features/search/domain/entities/place_suggestion.dart';
import 'package:velo_app/features/search/domain/repositories/search_repository.dart';

class SuggestPlaces {
  final SearchRepository repository;

  SuggestPlaces(this.repository);

  Future<List<PlaceSuggestion>> call({
    required String query,
    required String sessionToken,
  }) {
    return repository.suggest(
      query: query,
      sessionToken: sessionToken,
    );
  }
}

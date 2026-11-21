import 'package:velo_app/features/search/data/mapper/mapbox_mapper.dart';
import 'package:velo_app/features/search/data/providers/mapbox_provider.dart';
import 'package:velo_app/features/search/domain/entities/place.dart';
import 'package:velo_app/features/search/domain/entities/place_suggestion.dart';
import 'package:velo_app/features/search/domain/repositories/search_repository.dart';

class SearchAdapter implements SearchRepository {
  final MapboxProvider provider;

  SearchAdapter(this.provider);

  @override
  Future<List<PlaceSuggestion>> suggest({
    required String query,
    required String sessionToken,
  }) async {
    final response = await provider.suggest(
      query: query,
      sessionToken: sessionToken,
    );

    return MapboxMapper.toPlaceSuggestion(response);
  }

  @override
  Future<Place> retrieve({
    required String suggestionId,
    required String sessionToken,
  }) async {
    final response = await provider.retrieve(
      mapboxId: suggestionId,
      sessionToken: sessionToken,
    );

    return MapboxMapper.toPlace(response);
  }
}

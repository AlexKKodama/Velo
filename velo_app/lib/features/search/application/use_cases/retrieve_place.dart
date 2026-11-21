import 'package:velo_app/features/search/domain/entities/place.dart';
import 'package:velo_app/features/search/domain/repositories/search_repository.dart';

class RetrievePlace {
  final SearchRepository repository;

  RetrievePlace(this.repository);

  Future<Place> call({
    required String suggestionId,
    required String sessionToken,
  }) {
    return repository.retrieve(
      suggestionId: suggestionId,
      sessionToken: sessionToken,
    );
  }
}

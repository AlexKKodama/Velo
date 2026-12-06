import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:velo_app/core/di/mapbox_config_dependencies.dart';
import 'package:velo_app/features/search/application/services/search_session_manager.dart';
import 'package:velo_app/features/search/application/use_cases/retrieve_place.dart';
import 'package:velo_app/features/search/application/use_cases/suggest_places.dart';
import 'package:velo_app/features/search/data/adapters/search_adapter.dart';
import 'package:velo_app/features/search/data/providers/mapbox_provider.dart';
import 'package:velo_app/features/search/domain/repositories/search_repository.dart';

final dioProvider = Provider<Dio>((ref) {
  return Dio();
});

final mapboxProvider = Provider<MapboxProvider>((ref) {
  return MapboxProvider(
    dio: ref.watch(dioProvider),
    accessToken: ref.watch(mapboxConfigProvider).accessToken,
  );
});

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  return SearchAdapter(
    ref.watch(mapboxProvider),
  );
});

final suggestPlacesProvider = Provider<SuggestPlaces>((ref) {
  return SuggestPlaces(
    ref.watch(searchRepositoryProvider),
  );
});

final retrievePlaceProvider = Provider<RetrievePlace>((ref) {
  return RetrievePlace(
    ref.watch(searchRepositoryProvider),
  );
});

final searchSessionManagerProvider = Provider<SearchSessionManager> ((ref) {
  return SearchSessionManager();
});

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:velo_app/features/search/di/search_dependencies.dart';
import 'package:velo_app/features/search/domain/entities/place.dart';
import 'package:velo_app/features/search/domain/entities/place_suggestion.dart';

final searchProvider =
    NotifierProvider<SearchNotifier, SearchState>(
  SearchNotifier.new,
);

class SearchState {
  final String query;
  final List<PlaceSuggestion> suggestions;
  final Place? selectedPlace;
  final bool isLoading;
  final bool isRetrieving;
  final String? error;

  const SearchState({
    this.query = '',
    this.suggestions = const [],
    this.selectedPlace,
    this.isLoading = false,
    this.isRetrieving = false,
    this.error,
  });

  SearchState copyWith({
    String? query,
    List<PlaceSuggestion>? suggestions,
    Place? selectedPlace,
    bool? isLoading,
    bool? isRetrieving,
    String? error,
    bool clearError = false,
    bool clearSelectedPlace = false,
  }) {
    return SearchState(
      query: query ?? this.query,
      suggestions: suggestions ?? this.suggestions,
      selectedPlace: clearSelectedPlace
          ? null
          : selectedPlace ?? this.selectedPlace,
      isLoading: isLoading ?? this.isLoading,
      isRetrieving: isRetrieving ?? this.isRetrieving,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class SearchNotifier extends Notifier<SearchState> {
  Timer? _debounce;

  int _requestId = 0;

  @override
  SearchState build() {
    ref.onDispose(() {
      _debounce?.cancel();
      _requestId++;
    });

    return const SearchState();
  }

  void updateQuery(String query) {
    state = state.copyWith(
      query: query,
      suggestions: [],
      clearError: true,
      clearSelectedPlace: true,
      isLoading: false,
    );

    _debounce?.cancel();

    // Invalidates previous request
    final requestId = ++_requestId;

    if (query.trim().isEmpty) {
      ref.read(searchSessionManagerProvider).reset();
      return;
    }

    _debounce = Timer(
      const Duration(milliseconds: 350),
      () => _search(query.trim(), requestId),
    );
  }

  Future<void> _search(String query, int requestId) async {
    state = state.copyWith(isLoading: true);

    try {
      final suggestPlaces = ref.read(suggestPlacesProvider);
      final sessionManager = ref.read(searchSessionManagerProvider);

      final suggestions = await suggestPlaces(
        query: query,
        sessionToken: sessionManager.currentToken,
      );

      // Ignore outdated responses
      if (requestId != _requestId) return;

      state = state.copyWith(
        suggestions: suggestions,
        isLoading: false,
      );
    } catch (e) {
      if (requestId != _requestId) return;

      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> selectSuggestion(
    PlaceSuggestion suggestion,
  ) async {
    _debounce?.cancel();

    final requestId = ++_requestId;

    state = state.copyWith(
      isLoading: false,
      isRetrieving: true,
      suggestions: [],
      clearError: true,
    );

    try {
      final retrievePlace = ref.read(retrievePlaceProvider);
      final sessionManager = ref.read(searchSessionManagerProvider);

      final place = await retrievePlace(
        suggestionId: suggestion.id,
        sessionToken: sessionManager.currentToken,
      );

      if (requestId != _requestId) return;

      state = state.copyWith(
        selectedPlace: place,
        isRetrieving: false,
      );

      sessionManager.complete();
    } catch (e) {
      if (requestId != _requestId) return;

      state = state.copyWith(
        isRetrieving: false,
        error: e.toString(),
      );
    }
  }

  void clearSearch() {
    _debounce?.cancel();
    _requestId++;

    ref.read(searchSessionManagerProvider).reset();

    state = const SearchState();
  }
}

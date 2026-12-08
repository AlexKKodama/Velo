import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:velo_app/features/search/domain/enums/place_selection_type.dart';
import 'package:velo_app/features/search/presentation/providers/search_provider.dart';
import 'package:velo_app/features/search/presentation/widgets/location_search_bar.dart';
import 'package:velo_app/features/search/presentation/widgets/location_suggestion_tile.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({
    super.key,
    this.selectionType = PlaceSelectionType.destination,
  });

  final PlaceSelectionType selectionType;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _destinationController = TextEditingController();
  final _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    _destinationController.addListener(() {
      ref.read(searchProvider.notifier).updateQuery(
        _destinationController.text,
      );
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _searchFocusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _destinationController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchProvider);

    final hint = switch (widget.selectionType) {
      PlaceSelectionType.destination => 'Where to?',
      PlaceSelectionType.origin => 'Choose starting point',
    };

    ref.listen(searchProvider, (previous, next) {
      final place = next.selectedPlace;

      if (previous?.selectedPlace == null && place != null) {
        Navigator.pop(context, place);
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child:  LocationSearchBar(
                controller: _destinationController,
                hint: hint,
                focusNode: _searchFocusNode,
              ),
            ),

            const SizedBox(height: 10),

            if (searchState.isLoading)
              const LinearProgressIndicator(),

            if (searchState.isRetrieving)
              const Center(
                child: CircularProgressIndicator(),
              ),

            if (searchState.error != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  searchState.error!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),

            if (!searchState.isLoading &&
                searchState.suggestions.isNotEmpty)
              ...searchState.suggestions.asMap().entries.map((entry) {
                final index = entry.key;
                final suggestion = entry.value;

                return Column(
                  children: [
                    LocationSuggestionTile(
                      title: suggestion.name,
                      subtitle: suggestion.address ?? '',
                      onTap: () {
                        ref
                            .read(searchProvider.notifier)
                            .selectSuggestion(suggestion);
                      },
                    ),

                    if (index != searchState.suggestions.length - 1)
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: Color(0xFFE0E0E0),
                        indent: 16,
                        endIndent: 16,
                      ),
                  ],
                );
              }),
          ],
        ),
      ),
    );
  }
}

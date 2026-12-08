import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:velo_app/core/models/entities/place.dart';
import 'package:velo_app/features/home/presentation/widgets/destination_search_bar.dart';
import 'package:velo_app/features/location/domain/entities/location.dart';

import 'package:velo_app/features/map/presentation/widgets/app_map.dart';
import 'package:velo_app/features/navigation/presentation/screens/navigation_screen.dart';
import 'package:velo_app/features/search/domain/enums/place_selection_type.dart';
import 'package:velo_app/features/search/presentation/screens/search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.initialCenter,
  });

  final Location initialCenter;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final MapController _mapController;

  @override
  void initState() {
    super.initState();

    _mapController = MapController();
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final options = MapOptions(
      initialCenter: LatLng(
        widget.initialCenter.latitude,
        widget.initialCenter.longitude,
      ),
      initialZoom: 15,
    );
    return Scaffold(
      body: Stack(
        children: [
          AppMap(
            controller: _mapController,
            options: options,
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.topCenter,
                child: DestinationSearchBar(
                  onTap: () async {
                    final destination = await Navigator.push<Place>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SearchScreen(
                          selectionType: PlaceSelectionType.destination,
                        ),
                      ),
                    );

                    if (!context.mounted || destination == null) return;

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NavigationScreen(
                          destination: destination,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart' hide Route;
import 'package:velo_app/core/models/entities/place.dart';
import 'package:velo_app/features/map/presentation/widgets/app_map.dart';
import 'package:velo_app/features/navigation/domain/entities/route.dart';
import 'package:velo_app/features/navigation/domain/enums/navigation_status.dart';
import 'package:velo_app/features/navigation/presentation/providers/navigation_provider.dart';
import 'package:velo_app/features/navigation/presentation/providers/navigation_state.dart';
import 'package:velo_app/features/navigation/presentation/widgets/route_search_bar.dart';
import 'package:velo_app/features/search/domain/enums/place_selection_type.dart';
import 'package:velo_app/features/search/presentation/screens/search_screen.dart';

class NavigationScreen extends ConsumerStatefulWidget {
  const NavigationScreen({
    super.key,
    required this.destination,
  });

  final Place destination;

  @override
  ConsumerState<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends ConsumerState<NavigationScreen> {
  late final MapController _mapController;

  @override
  void initState() {
    super.initState();

    _mapController = MapController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      ref.read(navigationProvider.notifier)
          .initialize(widget.destination);
    });
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final navigationState = ref.watch(navigationProvider);

    ref.listen<NavigationState>(
      navigationProvider,
      (previous, next) {
        if (previous?.route != next.route && next.route != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            _fitRoute(next.route!);
          });
        }
      },
    );

    final route = navigationState.route;

    final destination =
        navigationState.destination ?? widget.destination;

    return Scaffold(
      body: Stack(
        children: [
          AppMap(
            controller: _mapController,
            options: MapOptions(
              initialCenter: LatLng(
                widget.destination.latitude,
                widget.destination.longitude,
              ),
              initialZoom: 14,
            ),
            children: [
              if (route != null) ...[
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: route.points
                          .map(
                            (point) => LatLng(
                              point.latitude,
                              point.longitude
                            ),
                          )
                          .toList(),
                      strokeWidth: 5,
                      color: Colors.blue,
                    ),
                  ],
                ),
              ],

              MarkerLayer(
                markers: [
                  if (navigationState.origin case final origin?)
                    _buildMarker(
                      LatLng(origin.latitude, origin.longitude),
                      Icons.my_location,
                      Colors.blue,
                    ),

                  _buildMarker(
                    LatLng(
                      destination.latitude,
                      destination.longitude,
                    ),
                    Icons.location_on,
                    Colors.red,
                  ),
                ],
              ),
            ],
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.topCenter,
                child: RouteSearchBar(
                  onOriginTap: _onOriginTap,
                  onDestinationTap: _onDestinationTap,
                ),
              ),
            ),
          ),

          if (navigationState.status ==
              NavigationStatus.error)
            Positioned(
              left: 16,
              right: 16,
              bottom: 24,
              child: Card(
                child:  Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    navigationState.errorMessage ??
                        'Unable to calculate route.',
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Marker _buildMarker(
    LatLng point,
    IconData icon,
    Color color,
  ) {
    return Marker(
      point: point,
      width: 48,
      height: 48,
      child: Icon(
        icon,
        color: color,
        size: 36,
      ),
    );
  }

  void _fitRoute(Route route) {
    if (route.points.isEmpty) return;

    final points = route.points
        .map(
          (point) => LatLng(
            point.latitude,
            point.longitude
          ),
        )
        .toList();

    if (points.length == 1) {
      _mapController.move(points.first, 16);
      return;
    }

    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds.fromPoints(points),
        padding: const EdgeInsets.fromLTRB(48, 160, 48, 100),
      ),
    );
  }

  Future<void> _onOriginTap() async {
    final place = await Navigator.push<Place>(
      context,
      MaterialPageRoute(
        builder: (_) => const SearchScreen(
          selectionType: PlaceSelectionType.origin,
        ),
      ),
    );

    if (!mounted || place == null) return;

    ref.read(navigationProvider.notifier).setOrigin(place);
  }

  Future<void> _onDestinationTap() async {
    final place = await Navigator.push<Place>(
      context,
      MaterialPageRoute(
        builder: (_) => const SearchScreen(
          selectionType: PlaceSelectionType.destination,
        ),
      ),
    );

    if (!mounted || place == null) return;

    ref.read(navigationProvider.notifier).setDestination(place);
  }
}

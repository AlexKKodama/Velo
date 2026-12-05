import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:velo_app/core/di/mapbox_config_dependencies.dart';

class AppMap extends ConsumerWidget {
  const AppMap({
    super.key,
    required this.controller,
    this.options = const MapOptions(),
    this.children = const[]
  });

  final MapController controller;
  final MapOptions options;
  final List<Widget> children;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mapboxConfig = ref.watch(MapboxConfigProvider);

    return FlutterMap(
      mapController: controller,
      options: options,
      children: [
        TileLayer(
          urlTemplate: 'https://api.mapbox.com/styles/v1/mapbox/streets-v12/tiles/256/{z}/{x}/{y}@2x?access_token={accessToken}',
          userAgentPackageName: 'com.velo.app',
          additionalOptions: {
            'accessToken': mapboxConfig.accessToken,
          }
        ),
        ...children,
      ]
    );
  }
}

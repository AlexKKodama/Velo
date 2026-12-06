import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:velo_app/core/mapbox_config.dart';

final mapboxConfigProvider = Provider<MapboxConfig>((ref) {
  return MapboxConfig(
    accessToken: const String.fromEnvironment(
      'MAPBOX_ACCESS_TOKEN',
    ),
  );
});

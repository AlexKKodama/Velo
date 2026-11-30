import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:velo_app/features/location/application/uses_cases/get_current_location.dart';
import 'package:velo_app/features/location/application/uses_cases/watch_location.dart';
import 'package:velo_app/features/location/data/repositories/location_repository_impl.dart';
import 'package:velo_app/features/location/data/services/geolocator_location_service.dart';

final geolocatorServiceProvider =
    Provider<GeolocatorLocationService>((ref) {
  return GeolocatorLocationService();
});

final locationRepositoryProvider =
    Provider<LocationRepositoryImpl>((ref) {
  return LocationRepositoryImpl(
    ref.watch(geolocatorServiceProvider),
  );
});

final getCurrentLocationProvider =
    Provider<GetCurrentLocation>((ref) {
  return GetCurrentLocation(
    ref.watch(locationRepositoryProvider),
  );
});

final watchLocationProvider =
    Provider<WatchLocation>((ref) {
  return WatchLocation(
    ref.watch(locationRepositoryProvider),
  );
});

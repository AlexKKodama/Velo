import 'package:geolocator/geolocator.dart';

import 'package:velo_app/features/location/data/services/geolocator_location_service.dart';
import 'package:velo_app/features/location/domain/entities/location.dart';
import 'package:velo_app/features/location/domain/repositories/location_repository.dart';

class LocationRepositoryImpl implements LocationRepository {
  final GeolocatorLocationService service;

  LocationRepositoryImpl(this.service);

  Location _toDomain(Position position) {
    return Location(
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }

  @override
  Future<Location> getCurrentLocation() async {
    final position = await service.getCurrentLocation();
    return _toDomain(position);
  }

  @override
  Stream<Location> watchLocation() {
    return service.getLocationStream().map(_toDomain);
  }
}

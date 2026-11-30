import 'package:velo_app/features/location/domain/entities/location.dart';
import 'package:velo_app/features/location/domain/repositories/location_repository.dart';

class GetCurrentLocation {
  final LocationRepository repository;

  GetCurrentLocation(this.repository);

  Future<Location> call() {
    return repository.getCurrentLocation();
  }
}

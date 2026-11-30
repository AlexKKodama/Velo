import 'package:velo_app/features/location/domain/entities/location.dart';
import 'package:velo_app/features/location/domain/repositories/location_repository.dart';

class WatchLocation {
  final LocationRepository repository;

  WatchLocation(this.repository);

  Stream<Location> call() {
    return repository.watchLocation();
  }
}

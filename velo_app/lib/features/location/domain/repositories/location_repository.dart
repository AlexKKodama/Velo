import 'package:velo_app/features/location/domain/entities/location.dart';

abstract interface class LocationRepository {
  Future<Location> getCurrentLocation();

  Stream<Location> watchLocation();
}

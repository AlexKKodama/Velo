import 'package:velo_app/features/navigation/data/models/route_request_model.dart';
import 'package:velo_app/features/navigation/domain/entities/route_request.dart';

class RouteRequestMapper {
  const RouteRequestMapper();

  RouteRequestModel toModel(RouteRequest request) {
    return RouteRequestModel(
      fromLat: request.origin.latitude,
      fromLon: request.origin.longitude,
      toLat: request.destination.latitude,
      toLon: request.destination.longitude,
    );
  }
}

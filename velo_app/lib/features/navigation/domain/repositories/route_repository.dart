import 'package:velo_app/features/navigation/domain/entities/route.dart';
import 'package:velo_app/features/navigation/domain/entities/route_request.dart';

abstract interface class RouteRepository {
  Future<Route> getRoute(RouteRequest request);
}

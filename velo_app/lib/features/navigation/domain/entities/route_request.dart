import 'package:velo_app/core/models/entities/place.dart';

class RouteRequest {
  final Place origin;
  final Place destination;

  const RouteRequest({
    required this.origin,
    required this.destination,
  });
}

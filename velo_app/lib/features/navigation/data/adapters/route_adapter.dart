import 'package:velo_app/features/navigation/data/mappers/route_mapper.dart';
import 'package:velo_app/features/navigation/data/mappers/route_request_mapper.dart';
import 'package:velo_app/features/navigation/data/providers/route_provider.dart';
import 'package:velo_app/features/navigation/domain/entities/route.dart';
import 'package:velo_app/features/navigation/domain/entities/route_request.dart';
import 'package:velo_app/features/navigation/domain/repositories/route_repository.dart';

class RouteAdapter implements RouteRepository{
  final RouteProvider provider;
  final RouteMapper routeMapper;
  final RouteRequestMapper requestMapper;

  RouteAdapter({
    required this.provider,
    required this.routeMapper,
    required this.requestMapper,
  });

  @override
  Future<Route> getRoute(RouteRequest request) async {
    final requestModel = requestMapper.toModel(request);

    final response = await provider.getRoute(
      request: requestModel,
    );

    return routeMapper.toEntity(response);
  }
}

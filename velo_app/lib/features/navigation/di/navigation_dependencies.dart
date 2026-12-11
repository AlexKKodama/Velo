import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:velo_app/core/di/velo_config_dependencies.dart';
import 'package:velo_app/features/navigation/data/adapters/route_adapter.dart';
import 'package:velo_app/features/navigation/data/mappers/route_mapper.dart';
import 'package:velo_app/features/navigation/data/mappers/route_request_mapper.dart';
import 'package:velo_app/features/navigation/data/providers/route_provider.dart';
import 'package:velo_app/features/navigation/domain/repositories/route_repository.dart';

final routeDioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      baseUrl: ref.watch(veloConfigProvider).veloBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );
});

final routeApiProvider = Provider<RouteProvider>((ref) {
  return RouteProvider(
    dio: ref.watch(routeDioProvider),
  );
});

final routeMapperProvider = Provider<RouteMapper>((ref) {
  return const RouteMapper();
});

final routeRequestMapper = Provider<RouteRequestMapper>((ref) {
  return const RouteRequestMapper();
});

final routeRepositoryProvider = Provider<RouteRepository>((ref) {
  return RouteAdapter(
    provider: ref.watch(routeApiProvider),
    routeMapper: ref.watch(routeMapperProvider),
    requestMapper: ref.watch(routeRequestMapper),
  );
});

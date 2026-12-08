import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:velo_app/core/models/entities/place.dart';
import 'package:velo_app/features/location/di/location_dependencies.dart';
import 'package:velo_app/features/location/domain/entities/location.dart';
import 'package:velo_app/features/navigation/di/navigation_dependencies.dart';
import 'package:velo_app/features/navigation/domain/entities/route_request.dart';
import 'package:velo_app/features/navigation/domain/enums/navigation_status.dart';

import 'navigation_state.dart';


class NavigationNotifier extends Notifier<NavigationState>{
  StreamSubscription<Location>? _locationSubscription;

  @override
  NavigationState build() {
    ref.onDispose(() {
      _locationSubscription?.cancel();
    });

    return const NavigationState();
  }

  Future<void> initialize(Place destination) async {
    await _stopLocationTracking();

    state = NavigationState(
      destination: destination,
      status: NavigationStatus.selectingOrigin,
    );

    try {
      final location = await ref
          .read(getCurrentLocationProvider)
          .call();

      final origin = Place(
        name: 'Current location',
        latitude: location.latitude,
        longitude: location.longitude,
      );

      state = state.copyWith(origin: origin);

      await getRoute();
    } catch (_) {
      state = state.copyWith(
        status: NavigationStatus.selectingOrigin,
      );
    }
  }

  Future<void> setOrigin(Place origin) async {
    state = state.copyWith(
      origin: origin,
      clearRoute: true,
      clearError: true,
      status: NavigationStatus.selectingOrigin,
    );

    if (state.destination != null) {
      await getRoute();
    }
  }

  Future<void> setDestination(Place destination) async {
    state = state.copyWith(
      destination: destination,
      clearRoute: true,
      clearError: true,
      status: NavigationStatus.selectingOrigin,
    );

    if (state.origin != null) {
      await getRoute();
    }
  }

  Future<void> getRoute() async {
    final origin = state.origin;
    final destination = state.destination;

    if (origin == null || destination == null) {
      return;
    }

    state = state.copyWith(
      status: NavigationStatus.loadingRoute,
      clearRoute: true,
      clearError: true,
    );

    try {
      final repository = ref.read(routeRepositoryProvider);

      final route = await repository.getRoute(
        RouteRequest(
          origin: origin,
          destination: destination,
        ),
      );

      state = state.copyWith(
        route: route,
        status: NavigationStatus.previewingRoute,
      );
    } catch (error) {
      state = state.copyWith(
        status: NavigationStatus.error,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> confirmRoute() async {
    if (state.route == null ||
        state.status != NavigationStatus.previewingRoute) {
      return;
    }

    try {
      await _startLocationTracking();

      state = state.copyWith(
        status: NavigationStatus.navigating,
      );
    } catch (error) {
      state = state.copyWith(
        status: NavigationStatus.error,
        errorMessage: 'Could not start location tracking: $error',
      );
    }
  }

  Future<void> _startLocationTracking() async {
    await _stopLocationTracking();

    final watchLocation = ref.read(watchLocationProvider);

    _locationSubscription =  watchLocation().listen(
      (location) {
        state = state.copyWith(
          currentLocation: location,
        );
      },
      onError: (Object error) {
        state = state.copyWith(
          errorMessage: 'Location tracking failed: $error',
        );
      },
    );
  }

  Future<void> _stopLocationTracking() async {
    await _locationSubscription?.cancel();
    _locationSubscription = null;
  }

  Future<void> cancelNavigation() async {
    await _stopLocationTracking();
    state = const NavigationState();
  }
}

final navigationProvider =
    NotifierProvider<NavigationNotifier, NavigationState>(
  NavigationNotifier.new,
);

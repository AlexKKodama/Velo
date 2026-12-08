import 'package:velo_app/core/models/entities/place.dart';
import 'package:velo_app/features/location/domain/entities/location.dart';
import 'package:velo_app/features/navigation/domain/entities/route.dart';
import 'package:velo_app/features/navigation/domain/enums/navigation_status.dart';

class NavigationState {
  final Place? origin;
  final Place? destination;
  final Route? route;
  final Location? currentLocation;
  final NavigationStatus status;
  final String? errorMessage;

  const NavigationState({
    this.origin,
    this.destination,
    this.route,
    this.currentLocation,
    this.status = NavigationStatus.selectingOrigin,
    this.errorMessage,
  });

  NavigationState copyWith({
    Place? origin,
    Place? destination,
    Route? route,
    Location? currentLocation,
    NavigationStatus? status,
    String? errorMessage,
    bool clearOrigin = false,
    bool clearRoute = false,
    bool clearError = false,
    bool clearCurrentLocation = false,
  }) {
    return NavigationState(
      origin: clearOrigin ? null : origin ?? this.origin,
      destination: destination ?? this.destination,
      route: clearRoute ? null : route ?? this.route,
      currentLocation: clearCurrentLocation
          ? null
          : currentLocation ?? this.currentLocation,
      status: status ?? this.status,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

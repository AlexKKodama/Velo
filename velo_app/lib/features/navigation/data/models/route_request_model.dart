class RouteRequestModel {
  final double fromLat;
  final double fromLon;
  final double toLat;
  final double toLon;

  const RouteRequestModel({
    required this.fromLat,
    required this.fromLon,
    required this.toLat,
    required this.toLon,
  });

  Map<String, dynamic> toJson() {
    return {
      'from': {
        'lat': fromLat,
        'lon': fromLon,
      },
      'to': {
        'lat': toLat,
        'lon': toLon,
      },
    };
  }
}

import 'package:velo_app/features/navigation/data/models/route_instruction_model.dart';

class RouteModel {
  final String polyline;
  final double distance;
  final int time;
  final List<RouteInstructionModel> instructions;

  const RouteModel({
    required this.polyline,
    required this.distance,
    required this.time,
    required this.instructions,
  });

  factory RouteModel.fromJson(Map<String, dynamic> json) {
    return RouteModel(
      polyline: json['polyline'] as String,
      distance: (json['distance'] as num).toDouble(),
      time: (json['time'] as num).toInt(),
      instructions: (json['instructions'] as List)
          .map(
            (item) => RouteInstructionModel.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }
}

import 'package:velo_app/features/navigation/domain/entities/route_instruction.dart';
import 'package:velo_app/features/navigation/domain/entities/route_point.dart';

class Route {
  final List<RoutePoint> points;
  final double distance;
  final int duration;
  final List<RouteInstruction> instructions;

  const Route({
    required this.points,
    required this.distance,
    required this.duration,
    required this.instructions,
  });
}

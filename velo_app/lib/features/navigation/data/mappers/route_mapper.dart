import 'package:velo_app/features/navigation/data/models/route_model.dart';
import 'package:velo_app/features/navigation/domain/entities/route.dart';
import 'package:velo_app/features/navigation/domain/entities/route_instruction.dart';
import 'package:velo_app/features/navigation/domain/entities/route_point.dart';

class RouteMapper {
  const RouteMapper();

  Route toEntity(RouteModel model) {
    return Route(
      points: _decodePolyline(model.polyline),
      distance: model.distance,
      duration: model.time,
      instructions: model.instructions.map((instruction) {
        return RouteInstruction(
          text: instruction.text,
          streetName: instruction.streetName,
          distance: instruction.distance,
          startIndex: instruction.startIndex,
          endIndex: instruction.endIndex,
          sign: instruction.sign,
        );
      }).toList(),
    );
  }

  List<RoutePoint> _decodePolyline(
    String encoded, {
    int precision = 5,
  }) {
    final points = <RoutePoint>[];

    var index = 0;
    var latitude = 0;
    var longitude = 0;

    final scale = _powerOfTen(precision);

    while (index < encoded.length) {
      final lat = _decodeValue(encoded, index);
      latitude += lat.value;
      index = lat.nextIndex;

      final lon = _decodeValue(encoded, index);
      longitude += lon.value;
      index = lon.nextIndex;

      points.add(
        RoutePoint(
          latitude: latitude / scale,
          longitude: longitude / scale,
        ),
      );
    }

    return points;
  }

  int _powerOfTen(int precision) {
    var result = 1;

    for (var i = 0; i < precision; i++) {
      result *= 10;
    }

    return result;
  }

  ({int value, int nextIndex}) _decodeValue(
    String encoded,
    int index,
  ) {
    var result = 0;
    var shift = 0;
    var byte = 0;

    do {
      if (index >= encoded.length) {
        throw const FormatException(
          'Invalid encoded polyline',
        );
      }

      byte = encoded.codeUnitAt(index++) - 63;

      if (byte < 0 || byte > 63) {
        throw const FormatException(
          'Invalid polyline character',
        );
      }

      result |= (byte & 0x1f) << shift;
      shift += 5;

      if (shift > 30) {
        throw const FormatException(
          'Invalid polyline value',
        );
      }
    } while (byte >= 0x20);

    final value = (result & 1) != 0
        ? ~(result >> 1)
        : result >> 1;

    return (
      value: value,
      nextIndex: index,
    );
  }
}

class RouteInstructionModel {
  final String text;
  final String streetName;
  final double distance;
  final int startIndex;
  final int endIndex;
  final int sign;

  const RouteInstructionModel({
    required this.text,
    required this.streetName,
    required this.distance,
    required this.startIndex,
    required this.endIndex,
    required this.sign,
  });

  factory RouteInstructionModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final interval = json['interval'] as List;

    return RouteInstructionModel(
      text: json['text'] as String,
      streetName: json['streetName'] as String? ?? '',
      distance: (json['distance'] as num).toDouble(),
      startIndex: (interval[0] as num).toInt(),
      endIndex:  (interval[1] as num).toInt(),
      sign: (json['sign'] as num).toInt(),
    );
  }
}

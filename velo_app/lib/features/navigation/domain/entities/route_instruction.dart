class RouteInstruction {
  final String text;
  final String streetName;
  final double distance;
  final int startIndex;
  final int endIndex;
  final int sign;

  const RouteInstruction({
    required this.text,
    required this.streetName,
    required this.distance,
    required this.startIndex,
    required this.endIndex,
    required this.sign,
  });
}

class PlaceSuggestion {
  final String id;
  final String name;
  final String? address;

  const PlaceSuggestion({
    required this.id,
    required this.name,
    this.address,
  });
}

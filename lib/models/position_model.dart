class PositionModel {
  final String id;
  final String url;
  final String category;
  final String bondLevel;
  final String genderTurn;
  final bool isActive;

  PositionModel({
    required this.id,
    required this.url,
    required this.category,
    required this.bondLevel,
    required this.genderTurn,
    required this.isActive,
  });

  factory PositionModel.fromFirestore(Map<String, dynamic> data, String id) {
    return PositionModel(
      id: id,
      url: data['url'] ?? '',
      category: data['category'] ?? 'General',
      bondLevel: data['bond_level'] ?? '1',
      genderTurn: data['gender_turn'] ?? 'Both',
      isActive: data['is_active'] ?? true,
    );
  }
}

class CropInfo {
  final String id;
  final String name;
  final String season; // Kharif, Rabi, Zaid
  final String soilType;
  final String waterRequirement;
  final String durationDays;
  final String temperatureRange;
  final String description;
  final List<String> bestPractices;
  final List<String> commonPests;

  const CropInfo({
    required this.id,
    required this.name,
    required this.season,
    required this.soilType,
    required this.waterRequirement,
    required this.durationDays,
    required this.temperatureRange,
    required this.description,
    required this.bestPractices,
    required this.commonPests,
  });

  factory CropInfo.fromMap(Map<String, dynamic> map, String id) {
    return CropInfo(
      id: id,
      name: (map['name'] ?? '') as String,
      season: (map['season'] ?? 'Kharif') as String,
      soilType: (map['soilType'] ?? '') as String,
      waterRequirement: (map['waterRequirement'] ?? '') as String,
      durationDays: (map['durationDays'] ?? '') as String,
      temperatureRange: (map['temperatureRange'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      bestPractices: List<String>.from(map['bestPractices'] ?? const []),
      commonPests: List<String>.from(map['commonPests'] ?? const []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'season': season,
      'soilType': soilType,
      'waterRequirement': waterRequirement,
      'durationDays': durationDays,
      'temperatureRange': temperatureRange,
      'description': description,
      'bestPractices': bestPractices,
      'commonPests': commonPests,
    };
  }
}

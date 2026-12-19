class FarmingTip {
  final String id;
  final String title;
  final String category; // Fertilizer, Soil Health, Irrigation, Pest Control
  final String cropTag;
  final String summary;
  final String dosageOrAction;
  final String timing;

  const FarmingTip({
    required this.id,
    required this.title,
    required this.category,
    required this.cropTag,
    required this.summary,
    required this.dosageOrAction,
    required this.timing,
  });

  factory FarmingTip.fromMap(Map<String, dynamic> map, String id) {
    return FarmingTip(
      id: id,
      title: (map['title'] ?? '') as String,
      category: (map['category'] ?? 'Fertilizer') as String,
      cropTag: (map['cropTag'] ?? 'All Crops') as String,
      summary: (map['summary'] ?? '') as String,
      dosageOrAction: (map['dosageOrAction'] ?? '') as String,
      timing: (map['timing'] ?? '') as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'category': category,
      'cropTag': cropTag,
      'summary': summary,
      'dosageOrAction': dosageOrAction,
      'timing': timing,
    };
  }
}

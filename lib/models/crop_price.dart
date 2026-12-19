import 'package:cloud_firestore/cloud_firestore.dart';

class CropPrice {
  final String id;
  final String cropName;
  final String category; // Grain, Vegetable, Fruit, Pulse, Spice
  final String marketName;
  final String district;
  final double minPrice;
  final double maxPrice;
  final double modalPrice;
  final String unit; // e.g., "Quintal", "Kg"
  final double changePercent;
  final DateTime updatedAt;

  const CropPrice({
    required this.id,
    required this.cropName,
    required this.category,
    required this.marketName,
    required this.district,
    required this.minPrice,
    required this.maxPrice,
    required this.modalPrice,
    this.unit = 'Quintal',
    this.changePercent = 0.0,
    required this.updatedAt,
  });

  factory CropPrice.fromMap(Map<String, dynamic> map, String id) {
    return CropPrice(
      id: id,
      cropName: (map['cropName'] ?? '') as String,
      category: (map['category'] ?? 'Grain') as String,
      marketName: (map['marketName'] ?? '') as String,
      district: (map['district'] ?? '') as String,
      minPrice: ((map['minPrice'] ?? 0) as num).toDouble(),
      maxPrice: ((map['maxPrice'] ?? 0) as num).toDouble(),
      modalPrice: ((map['modalPrice'] ?? 0) as num).toDouble(),
      unit: (map['unit'] ?? 'Quintal') as String,
      changePercent: ((map['changePercent'] ?? 0) as num).toDouble(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'cropName': cropName,
      'category': category,
      'marketName': marketName,
      'district': district,
      'minPrice': minPrice,
      'maxPrice': maxPrice,
      'modalPrice': modalPrice,
      'unit': unit,
      'changePercent': changePercent,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String fullName;
  final String email;
  final String phone;
  final String village;
  final String district;
  final String state;
  final double farmSizeAcres;
  final List<String> primaryCrops;
  final String role; // 'farmer' | 'admin'
  final bool isActive;
  final String? fcmToken;
  final DateTime createdAt;

  const UserProfile({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.village,
    required this.district,
    required this.state,
    required this.farmSizeAcres,
    required this.primaryCrops,
    this.role = 'farmer',
    this.isActive = true,
    this.fcmToken,
    required this.createdAt,
  });

  bool get isAdmin =>
      role == 'admin' && email.toLowerCase() == 'admin@agroconnect.com';

  factory UserProfile.fromMap(Map<String, dynamic> map, String uid) {
    return UserProfile(
      uid: uid,
      fullName: (map['fullName'] ?? '') as String,
      email: (map['email'] ?? '') as String,
      phone: (map['phone'] ?? '') as String,
      village: (map['village'] ?? '') as String,
      district: (map['district'] ?? '') as String,
      state: (map['state'] ?? '') as String,
      farmSizeAcres: ((map['farmSizeAcres'] ?? 0) as num).toDouble(),
      primaryCrops: List<String>.from(map['primaryCrops'] ?? const []),
      role: (map['role'] ?? 'farmer') as String,
      isActive: (map['isActive'] ?? true) as bool,
      fcmToken: map['fcmToken'] as String?,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'village': village,
      'district': district,
      'state': state,
      'farmSizeAcres': farmSizeAcres,
      'primaryCrops': primaryCrops,
      'role': role,
      'isActive': isActive,
      'fcmToken': fcmToken,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  UserProfile copyWith({
    String? fullName,
    String? phone,
    String? village,
    String? district,
    String? state,
    double? farmSizeAcres,
    List<String>? primaryCrops,
    String? role,
    bool? isActive,
    String? fcmToken,
  }) {
    return UserProfile(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email,
      phone: phone ?? this.phone,
      village: village ?? this.village,
      district: district ?? this.district,
      state: state ?? this.state,
      farmSizeAcres: farmSizeAcres ?? this.farmSizeAcres,
      primaryCrops: primaryCrops ?? this.primaryCrops,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      fcmToken: fcmToken ?? this.fcmToken,
      createdAt: createdAt,
    );
  }
}

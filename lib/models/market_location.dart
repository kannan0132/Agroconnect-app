class MarketLocation {
  final String id;
  final String name;
  final String address;
  final String district;
  final double latitude;
  final double longitude;
  final String openHours;
  final String phone;
  final List<String> majorCrops;

  const MarketLocation({
    required this.id,
    required this.name,
    required this.address,
    required this.district,
    required this.latitude,
    required this.longitude,
    required this.openHours,
    required this.phone,
    required this.majorCrops,
  });

  factory MarketLocation.fromMap(Map<String, dynamic> map, String id) {
    return MarketLocation(
      id: id,
      name: (map['name'] ?? '') as String,
      address: (map['address'] ?? '') as String,
      district: (map['district'] ?? '') as String,
      latitude: ((map['latitude'] ?? 0) as num).toDouble(),
      longitude: ((map['longitude'] ?? 0) as num).toDouble(),
      openHours: (map['openHours'] ?? '6:00 AM - 6:00 PM') as String,
      phone: (map['phone'] ?? '') as String,
      majorCrops: List<String>.from(map['majorCrops'] ?? const []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'address': address,
      'district': district,
      'latitude': latitude,
      'longitude': longitude,
      'openHours': openHours,
      'phone': phone,
      'majorCrops': majorCrops,
    };
  }
}

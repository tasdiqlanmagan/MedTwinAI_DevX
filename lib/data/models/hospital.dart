// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'dart:convert';

class Hospital {
  final String id;
  final String hospitalName;
  final String type; // e.g. "Xususiy" (Private) or "Davlat" (Public)
  final String region;
  final String address;
  final String phone;
  final String openHours;
  final List<String> availableSpecialties;
  final bool isOpenNow;
  final double latitude;
  final double longitude;
  final double? distanceKm;

  const Hospital({
    required this.id,
    required this.hospitalName,
    required this.type,
    required this.region,
    required this.address,
    required this.phone,
    required this.openHours,
    required this.availableSpecialties,
    required this.isOpenNow,
    required this.latitude,
    required this.longitude,
    this.distanceKm,
  });

  Hospital copyWith({
    double? distanceKm,
  }) {
    return Hospital(
      id: id,
      hospitalName: hospitalName,
      type: type,
      region: region,
      address: address,
      phone: phone,
      openHours: openHours,
      availableSpecialties: availableSpecialties,
      isOpenNow: isOpenNow,
      latitude: latitude,
      longitude: longitude,
      distanceKm: distanceKm ?? this.distanceKm,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hospitalName': hospitalName,
      'type': type,
      'region': region,
      'address': address,
      'phone': phone,
      'openHours': openHours,
      'availableSpecialties': availableSpecialties,
      'isOpenNow': isOpenNow,
      'latitude': latitude,
      'longitude': longitude,
      if (distanceKm != null) 'distanceKm': distanceKm,
    };
  }

  factory Hospital.fromJson(Map<String, dynamic> json) {
    return Hospital(
      id: json['id'] as String? ?? '',
      hospitalName: json['hospitalName'] as String? ?? '',
      type: json['type'] as String? ?? '',
      region: json['region'] as String? ?? '',
      address: json['address'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      openHours: json['openHours'] as String? ?? '',
      availableSpecialties: (json['availableSpecialties'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      isOpenNow: json['isOpenNow'] as bool? ?? false,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory Hospital.fromJsonString(String jsonString) {
    return Hospital.fromJson(jsonDecode(jsonString) as Map<String, dynamic>);
  }
}

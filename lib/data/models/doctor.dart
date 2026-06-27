// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'dart:convert';

class Doctor {
  final String id;
  final String fullName;
  final String specialty;
  final String clinicName;
  final String region;
  final int experienceYears;
  final double rating;
  final bool isOnline;
  final bool chatAvailable;
  final bool videoAvailable;
  final String nextAvailableTime;
  final String? telegramUsername;
  final String? phone;
  final String? videoRoomUrl;

  const Doctor({
    required this.id,
    required this.fullName,
    required this.specialty,
    required this.clinicName,
    required this.region,
    required this.experienceYears,
    required this.rating,
    required this.isOnline,
    required this.chatAvailable,
    required this.videoAvailable,
    required this.nextAvailableTime,
    this.telegramUsername,
    this.phone,
    this.videoRoomUrl,
  });

  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return fullName.isNotEmpty ? fullName[0].toUpperCase() : '?';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'specialty': specialty,
      'clinicName': clinicName,
      'region': region,
      'experienceYears': experienceYears,
      'rating': rating,
      'isOnline': isOnline,
      'chatAvailable': chatAvailable,
      'videoAvailable': videoAvailable,
      'nextAvailableTime': nextAvailableTime,
      'telegramUsername': telegramUsername,
      'phone': phone,
      'videoRoomUrl': videoRoomUrl,
    };
  }

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      id: json['id'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      specialty: json['specialty'] as String? ?? '',
      clinicName: json['clinicName'] as String? ?? '',
      region: json['region'] as String? ?? '',
      experienceYears: json['experienceYears'] as int? ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.0,
      isOnline: json['isOnline'] as bool? ?? false,
      chatAvailable: json['chatAvailable'] as bool? ?? false,
      videoAvailable: json['videoAvailable'] as bool? ?? false,
      nextAvailableTime: json['nextAvailableTime'] as String? ?? '',
      telegramUsername: json['telegramUsername'] as String?,
      phone: json['phone'] as String?,
      videoRoomUrl: json['videoRoomUrl'] as String?,
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory Doctor.fromJsonString(String jsonString) {
    return Doctor.fromJson(jsonDecode(jsonString) as Map<String, dynamic>);
  }
}

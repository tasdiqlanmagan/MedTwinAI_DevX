// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'dart:convert';

class PatientProfile {
  final String fullName;
  final int age;
  final String gender;
  final String region;
  final String? chronicConditions;
  final String? currentMedicines;
  final String? allergies;
  /// Unique patient identifier. Format: MT-YYYY-XXXXXX
  /// Generated once on first profile creation.
  final String? patientId;

  const PatientProfile({
    required this.fullName,
    required this.age,
    required this.gender,
    required this.region,
    this.chronicConditions,
    this.currentMedicines,
    this.allergies,
    this.patientId,
  });

  bool get hasChronicConditions =>
      chronicConditions != null && chronicConditions!.isNotEmpty;
  bool get hasMedicines =>
      currentMedicines != null && currentMedicines!.isNotEmpty;
  bool get hasAllergies => allergies != null && allergies!.isNotEmpty;

  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return fullName.isNotEmpty ? fullName[0].toUpperCase() : '?';
  }

  PatientProfile copyWith({
    String? fullName,
    int? age,
    String? gender,
    String? region,
    String? chronicConditions,
    String? currentMedicines,
    String? allergies,
    String? patientId,
  }) {
    return PatientProfile(
      fullName: fullName ?? this.fullName,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      region: region ?? this.region,
      chronicConditions: chronicConditions ?? this.chronicConditions,
      currentMedicines: currentMedicines ?? this.currentMedicines,
      allergies: allergies ?? this.allergies,
      patientId: patientId ?? this.patientId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'age': age,
      'gender': gender,
      'region': region,
      'chronicConditions': chronicConditions,
      'currentMedicines': currentMedicines,
      'allergies': allergies,
      'patientId': patientId,
    };
  }

  factory PatientProfile.fromJson(Map<String, dynamic> json) {
    return PatientProfile(
      fullName: json['fullName'] as String? ?? '',
      age: json['age'] as int? ?? 0,
      gender: json['gender'] as String? ?? '',
      region: json['region'] as String? ?? '',
      chronicConditions: json['chronicConditions'] as String?,
      currentMedicines: json['currentMedicines'] as String?,
      allergies: json['allergies'] as String?,
      patientId: json['patientId'] as String?,
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory PatientProfile.fromJsonString(String jsonString) {
    return PatientProfile.fromJson(
        jsonDecode(jsonString) as Map<String, dynamic>);
  }
}

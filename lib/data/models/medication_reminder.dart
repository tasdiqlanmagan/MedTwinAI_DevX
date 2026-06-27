// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'dart:convert';

class MedicationReminder {
  final String id;
  final String patientId;
  final String medicineName;
  final String dosage;
  final String? unit; // e.g. "tabletka", "ml", "mg"
  final String? instructions; // e.g. "ovqatdan keyin", "och qoringa"
  final int timesPerDay;
  final List<String> reminderTimes; // list of "HH:mm" strings
  final DateTime startDate;
  final DateTime? endDate;
  final List<int>? daysOfWeek; // 1 = Monday, 7 = Sunday
  final bool isActive;
  final String source; // "manual" or "doctorApproved"
  final String? doctorName;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MedicationReminder({
    required this.id,
    required this.patientId,
    required this.medicineName,
    required this.dosage,
    this.unit,
    this.instructions,
    required this.timesPerDay,
    required this.reminderTimes,
    required this.startDate,
    this.endDate,
    this.daysOfWeek,
    this.isActive = true,
    required this.source,
    this.doctorName,
    required this.createdAt,
    required this.updatedAt,
  });

  MedicationReminder copyWith({
    String? id,
    String? patientId,
    String? medicineName,
    String? dosage,
    String? unit,
    String? instructions,
    int? timesPerDay,
    List<String>? reminderTimes,
    DateTime? startDate,
    DateTime? endDate,
    List<int>? daysOfWeek,
    bool? isActive,
    String? source,
    String? doctorName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MedicationReminder(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      medicineName: medicineName ?? this.medicineName,
      dosage: dosage ?? this.dosage,
      unit: unit ?? this.unit,
      instructions: instructions ?? this.instructions,
      timesPerDay: timesPerDay ?? this.timesPerDay,
      reminderTimes: reminderTimes ?? this.reminderTimes,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      daysOfWeek: daysOfWeek ?? this.daysOfWeek,
      isActive: isActive ?? this.isActive,
      source: source ?? this.source,
      doctorName: doctorName ?? this.doctorName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'medicineName': medicineName,
      'dosage': dosage,
      if (unit != null) 'unit': unit,
      if (instructions != null) 'instructions': instructions,
      'timesPerDay': timesPerDay,
      'reminderTimes': reminderTimes,
      'startDate': startDate.toIso8601String(),
      if (endDate != null) 'endDate': endDate!.toIso8601String(),
      if (daysOfWeek != null) 'daysOfWeek': daysOfWeek,
      'isActive': isActive,
      'source': source,
      if (doctorName != null) 'doctorName': doctorName,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory MedicationReminder.fromJson(Map<String, dynamic> json) {
    return MedicationReminder(
      id: json['id'] as String? ?? '',
      patientId: json['patientId'] as String? ?? '',
      medicineName: json['medicineName'] as String? ?? '',
      dosage: json['dosage'] as String? ?? '',
      unit: json['unit'] as String?,
      instructions: json['instructions'] as String?,
      timesPerDay: json['timesPerDay'] as int? ?? 1,
      reminderTimes: (json['reminderTimes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      startDate: DateTime.tryParse(json['startDate'] as String? ?? '') ?? DateTime.now(),
      endDate: json['endDate'] != null ? DateTime.tryParse(json['endDate'] as String) : null,
      daysOfWeek: (json['daysOfWeek'] as List<dynamic>?)?.map((e) => e as int).toList(),
      isActive: json['isActive'] as bool? ?? true,
      source: json['source'] as String? ?? 'manual',
      doctorName: json['doctorName'] as String?,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory MedicationReminder.fromJsonString(String jsonString) {
    return MedicationReminder.fromJson(jsonDecode(jsonString) as Map<String, dynamic>);
  }
}

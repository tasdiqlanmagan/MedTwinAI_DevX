// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'dart:convert';

enum VisitStatus { waiting, inProgress, completed, referred }

extension VisitStatusExtension on VisitStatus {
  String get label {
    switch (this) {
      case VisitStatus.waiting:
        return 'Kutmoqda';
      case VisitStatus.inProgress:
        return 'Ko\'rikda';
      case VisitStatus.completed:
        return 'Yakunlandi';
      case VisitStatus.referred:
        return 'Yo\'naltirildi';
    }
  }

  String get jsonValue {
    switch (this) {
      case VisitStatus.waiting:
        return 'waiting';
      case VisitStatus.inProgress:
        return 'inProgress';
      case VisitStatus.completed:
        return 'completed';
      case VisitStatus.referred:
        return 'referred';
    }
  }

  static VisitStatus fromJson(String value) {
    switch (value) {
      case 'waiting':
        return VisitStatus.waiting;
      case 'inProgress':
        return VisitStatus.inProgress;
      case 'completed':
        return VisitStatus.completed;
      case 'referred':
        return VisitStatus.referred;
      default:
        return VisitStatus.waiting;
    }
  }
}

/// Represents a patient's visit registration at a clinic.
/// Used by operators/receptionists in the future web dashboard.
/// For the mobile MVP, only the model structure and mock data are used.
class VisitRegistration {
  final String id;
  final String patientId;
  final String visitId;
  final int queueNumber;
  final String fullName;
  final int? birthYear;
  final int? age;
  final String gender;
  final String phoneLast4; // Last 4 digits for disambiguation
  final DateTime registeredAt;
  final String? assignedDoctorId;
  final String? assignedDoctorName;
  final String specialty;
  final String complaintShort;
  final VisitStatus status;
  final String clinicName;
  final String? createdByOperatorId;

  const VisitRegistration({
    required this.id,
    required this.patientId,
    required this.visitId,
    required this.queueNumber,
    required this.fullName,
    this.birthYear,
    this.age,
    required this.gender,
    required this.phoneLast4,
    required this.registeredAt,
    this.assignedDoctorId,
    this.assignedDoctorName,
    required this.specialty,
    required this.complaintShort,
    required this.status,
    required this.clinicName,
    this.createdByOperatorId,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'visitId': visitId,
      'queueNumber': queueNumber,
      'fullName': fullName,
      'birthYear': birthYear,
      'age': age,
      'gender': gender,
      'phoneLast4': phoneLast4,
      'registeredAt': registeredAt.toIso8601String(),
      'assignedDoctorId': assignedDoctorId,
      'assignedDoctorName': assignedDoctorName,
      'specialty': specialty,
      'complaintShort': complaintShort,
      'status': status.jsonValue,
      'clinicName': clinicName,
      'createdByOperatorId': createdByOperatorId,
    };
  }

  factory VisitRegistration.fromJson(Map<String, dynamic> json) {
    return VisitRegistration(
      id: json['id'] as String? ?? '',
      patientId: json['patientId'] as String? ?? '',
      visitId: json['visitId'] as String? ?? '',
      queueNumber: json['queueNumber'] as int? ?? 0,
      fullName: json['fullName'] as String? ?? '',
      birthYear: json['birthYear'] as int?,
      age: json['age'] as int?,
      gender: json['gender'] as String? ?? '',
      phoneLast4: json['phoneLast4'] as String? ?? '0000',
      registeredAt:
          DateTime.tryParse(json['registeredAt'] as String? ?? '') ?? DateTime.now(),
      assignedDoctorId: json['assignedDoctorId'] as String?,
      assignedDoctorName: json['assignedDoctorName'] as String?,
      specialty: json['specialty'] as String? ?? 'Terapevt',
      complaintShort: json['complaintShort'] as String? ?? '',
      status: VisitStatusExtension.fromJson(json['status'] as String? ?? 'waiting'),
      clinicName: json['clinicName'] as String? ?? '',
      createdByOperatorId: json['createdByOperatorId'] as String?,
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory VisitRegistration.fromJsonString(String jsonString) {
    return VisitRegistration.fromJson(
        jsonDecode(jsonString) as Map<String, dynamic>);
  }
}

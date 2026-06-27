// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'dart:convert';
import 'ai_analysis_result.dart';

/// Represents a full doctor visit record.
/// Patient-visible fields are gated by [isApprovedForPatient].
/// Doctor-only fields (aiDoctorAnalysis, structuredLabJson, etc.) must NEVER
/// be shown raw to the patient. Only [doctorApprovedSummary] and related
/// fields are safe to display in the patient app.
class DoctorVisitRecord {
  final String id;
  final String patientId;
  final String visitId;
  final String doctorId;
  final String doctorName;
  final String clinicName;
  final DateTime visitDate;

  // ── Vitals (captured by doctor/nurse) ─────────────────────────────────────
  final String? bloodPressure; // e.g. "130/85"
  final int? pulse;
  final double? glucose; // mmol/L
  final int? spo2; // percentage
  final double? temperature;

  // ── Medical history (from profile or operator) ────────────────────────────
  final bool diabetesHistory;
  final bool hypertensionHistory;
  final String mainComplaint;
  final String? currentMedicines;
  final String? allergies;
  final String? labReportFileUrl;
  final String? structuredLabJson; // DOCTOR ONLY — raw lab JSON

  // ── DOCTOR-ONLY fields (never shown raw to patient) ──────────────────────
  final String? aiDoctorAnalysis;
  final String? aiRiskReasoning;
  final List<String> abnormalValues;
  final List<String> protocolReferences;
  final List<String> suggestedTests;
  final List<String> suggestedSpecialties;
  final String? doctorDecisionSupportNote;

  // ── Patient-visible fields (doctor-approved only) ─────────────────────────
  final String? doctorApprovedSummary;
  final String? doctorFinalRecommendation;
  final List<String> nextSteps;
  final List<String> referredSpecialties;
  final DateTime? followUpDate;
  final String safeStatusMessage;
  final bool isApprovedForPatient;

  // ── Risk & timestamps ─────────────────────────────────────────────────────
  final RiskLevel riskLevel;
  final DateTime createdAt;
  final DateTime updatedAt;

  const DoctorVisitRecord({
    required this.id,
    required this.patientId,
    required this.visitId,
    required this.doctorId,
    required this.doctorName,
    required this.clinicName,
    required this.visitDate,
    this.bloodPressure,
    this.pulse,
    this.glucose,
    this.spo2,
    this.temperature,
    this.diabetesHistory = false,
    this.hypertensionHistory = false,
    required this.mainComplaint,
    this.currentMedicines,
    this.allergies,
    this.labReportFileUrl,
    this.structuredLabJson,
    this.aiDoctorAnalysis,
    this.aiRiskReasoning,
    this.abnormalValues = const [],
    this.protocolReferences = const [],
    this.suggestedTests = const [],
    this.suggestedSpecialties = const [],
    this.doctorDecisionSupportNote,
    this.doctorApprovedSummary,
    this.doctorFinalRecommendation,
    this.nextSteps = const [],
    this.referredSpecialties = const [],
    this.followUpDate,
    this.safeStatusMessage = 'Ko\'rik natijalari shifokor tomonidan ko\'rib chiqilmoqda.',
    this.isApprovedForPatient = false,
    required this.riskLevel,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Returns only the data safe for the patient to see.
  /// Always use this method in the patient app — never expose raw doctor fields.
  Map<String, dynamic> patientSafeView() {
    if (!isApprovedForPatient) {
      return {
        'status': safeStatusMessage,
        'isApproved': false,
      };
    }
    return {
      'isApproved': true,
      'doctorName': doctorName,
      'clinicName': clinicName,
      'visitDate': visitDate.toIso8601String(),
      'approvedSummary': doctorApprovedSummary,
      'finalRecommendation': doctorFinalRecommendation,
      'nextSteps': nextSteps,
      'referredSpecialties': referredSpecialties,
      'followUpDate': followUpDate?.toIso8601String(),
      'safeStatusMessage': safeStatusMessage,
      'riskLevel': riskLevel.jsonValue,
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'visitId': visitId,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'clinicName': clinicName,
      'visitDate': visitDate.toIso8601String(),
      'bloodPressure': bloodPressure,
      'pulse': pulse,
      'glucose': glucose,
      'spo2': spo2,
      'temperature': temperature,
      'diabetesHistory': diabetesHistory,
      'hypertensionHistory': hypertensionHistory,
      'mainComplaint': mainComplaint,
      'currentMedicines': currentMedicines,
      'allergies': allergies,
      'labReportFileUrl': labReportFileUrl,
      // Doctor-only fields stored but not exposed to patient UI
      'structuredLabJson': structuredLabJson,
      'aiDoctorAnalysis': aiDoctorAnalysis,
      'aiRiskReasoning': aiRiskReasoning,
      'abnormalValues': abnormalValues,
      'protocolReferences': protocolReferences,
      'suggestedTests': suggestedTests,
      'suggestedSpecialties': suggestedSpecialties,
      'doctorDecisionSupportNote': doctorDecisionSupportNote,
      // Patient-visible
      'doctorApprovedSummary': doctorApprovedSummary,
      'doctorFinalRecommendation': doctorFinalRecommendation,
      'nextSteps': nextSteps,
      'referredSpecialties': referredSpecialties,
      'followUpDate': followUpDate?.toIso8601String(),
      'safeStatusMessage': safeStatusMessage,
      'isApprovedForPatient': isApprovedForPatient,
      'riskLevel': riskLevel.jsonValue,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory DoctorVisitRecord.fromJson(Map<String, dynamic> json) {
    return DoctorVisitRecord(
      id: json['id'] as String? ?? '',
      patientId: json['patientId'] as String? ?? '',
      visitId: json['visitId'] as String? ?? '',
      doctorId: json['doctorId'] as String? ?? '',
      doctorName: json['doctorName'] as String? ?? '',
      clinicName: json['clinicName'] as String? ?? '',
      visitDate: DateTime.tryParse(json['visitDate'] as String? ?? '') ?? DateTime.now(),
      bloodPressure: json['bloodPressure'] as String?,
      pulse: json['pulse'] as int?,
      glucose: (json['glucose'] as num?)?.toDouble(),
      spo2: json['spo2'] as int?,
      temperature: (json['temperature'] as num?)?.toDouble(),
      diabetesHistory: json['diabetesHistory'] as bool? ?? false,
      hypertensionHistory: json['hypertensionHistory'] as bool? ?? false,
      mainComplaint: json['mainComplaint'] as String? ?? '',
      currentMedicines: json['currentMedicines'] as String?,
      allergies: json['allergies'] as String?,
      labReportFileUrl: json['labReportFileUrl'] as String?,
      structuredLabJson: json['structuredLabJson'] as String?,
      aiDoctorAnalysis: json['aiDoctorAnalysis'] as String?,
      aiRiskReasoning: json['aiRiskReasoning'] as String?,
      abnormalValues: List<String>.from(json['abnormalValues'] as List? ?? []),
      protocolReferences: List<String>.from(json['protocolReferences'] as List? ?? []),
      suggestedTests: List<String>.from(json['suggestedTests'] as List? ?? []),
      suggestedSpecialties: List<String>.from(json['suggestedSpecialties'] as List? ?? []),
      doctorDecisionSupportNote: json['doctorDecisionSupportNote'] as String?,
      doctorApprovedSummary: json['doctorApprovedSummary'] as String?,
      doctorFinalRecommendation: json['doctorFinalRecommendation'] as String?,
      nextSteps: List<String>.from(json['nextSteps'] as List? ?? []),
      referredSpecialties: List<String>.from(json['referredSpecialties'] as List? ?? []),
      followUpDate: json['followUpDate'] != null
          ? DateTime.tryParse(json['followUpDate'] as String)
          : null,
      safeStatusMessage: json['safeStatusMessage'] as String? ??
          'Ko\'rik natijalari shifokor tomonidan ko\'rib chiqilmoqda.',
      isApprovedForPatient: json['isApprovedForPatient'] as bool? ?? false,
      riskLevel: RiskLevelExtension.fromJson(json['riskLevel'] as String? ?? 'green'),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory DoctorVisitRecord.fromJsonString(String jsonString) {
    return DoctorVisitRecord.fromJson(
        jsonDecode(jsonString) as Map<String, dynamic>);
  }
}

// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'dart:convert';

enum RiskLevel { green, yellow, red }

extension RiskLevelExtension on RiskLevel {
  String get label {
    switch (this) {
      case RiskLevel.green:
        return 'Kuzatuv yetarli';
      case RiskLevel.yellow:
        return 'Shifokor ko\'rigi tavsiya qilinadi';
      case RiskLevel.red:
        return 'Kechiktirmasdan tibbiy yordamga murojaat qiling';
    }
  }

  String get emoji {
    switch (this) {
      case RiskLevel.green:
        return '🟢';
      case RiskLevel.yellow:
        return '🟡';
      case RiskLevel.red:
        return '🔴';
    }
  }

  String get colorHex {
    switch (this) {
      case RiskLevel.green:
        return '#2E7D32';
      case RiskLevel.yellow:
        return '#F57F17';
      case RiskLevel.red:
        return '#C62828';
    }
  }

  String get jsonValue {
    switch (this) {
      case RiskLevel.green:
        return 'green';
      case RiskLevel.yellow:
        return 'yellow';
      case RiskLevel.red:
        return 'red';
    }
  }

  static RiskLevel fromJson(String value) {
    switch (value) {
      case 'green':
        return RiskLevel.green;
      case 'yellow':
        return RiskLevel.yellow;
      case 'red':
        return RiskLevel.red;
      default:
        return RiskLevel.green;
    }
  }
}

class AiAnalysisResult {
  final String originalText;
  final String summary;
  final RiskLevel riskLevel;
  final List<String> warningSigns;
  final List<String> followUpQuestions;
  final List<String> recommendedSpecialties;
  final List<String> preparationChecklist;
  final List<String> doctorNotes;
  final DateTime createdAt;

  const AiAnalysisResult({
    required this.originalText,
    required this.summary,
    required this.riskLevel,
    required this.warningSigns,
    required this.followUpQuestions,
    required this.recommendedSpecialties,
    required this.preparationChecklist,
    required this.doctorNotes,
    required this.createdAt,
  });

  String get primarySpecialty =>
      recommendedSpecialties.isNotEmpty ? recommendedSpecialties.first : 'Terapevt';

  Map<String, dynamic> toJson() {
    return {
      'originalText': originalText,
      'summary': summary,
      'riskLevel': riskLevel.jsonValue,
      'warningSigns': warningSigns,
      'followUpQuestions': followUpQuestions,
      'recommendedSpecialties': recommendedSpecialties,
      'preparationChecklist': preparationChecklist,
      'doctorNotes': doctorNotes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory AiAnalysisResult.fromJson(Map<String, dynamic> json) {
    return AiAnalysisResult(
      originalText: json['originalText'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      riskLevel: RiskLevelExtension.fromJson(json['riskLevel'] as String? ?? 'green'),
      warningSigns: List<String>.from(json['warningSigns'] as List? ?? []),
      followUpQuestions:
          List<String>.from(json['followUpQuestions'] as List? ?? []),
      recommendedSpecialties:
          List<String>.from(json['recommendedSpecialties'] as List? ?? []),
      preparationChecklist:
          List<String>.from(json['preparationChecklist'] as List? ?? []),
      doctorNotes: List<String>.from(json['doctorNotes'] as List? ?? []),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory AiAnalysisResult.fromJsonString(String jsonString) {
    return AiAnalysisResult.fromJson(
        jsonDecode(jsonString) as Map<String, dynamic>);
  }
}

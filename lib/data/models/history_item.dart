// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'dart:convert';
import 'ai_analysis_result.dart';

class HistoryItem {
  final String id;
  final String symptomText;
  final RiskLevel riskLevel;
  final String primarySpecialty;
  final String summary;
  final DateTime createdAt;

  const HistoryItem({
    required this.id,
    required this.symptomText,
    required this.riskLevel,
    required this.primarySpecialty,
    required this.summary,
    required this.createdAt,
  });

  factory HistoryItem.fromAnalysis(AiAnalysisResult result) {
    return HistoryItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      symptomText: result.originalText,
      riskLevel: result.riskLevel,
      primarySpecialty: result.primarySpecialty,
      summary: result.summary,
      createdAt: result.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'symptomText': symptomText,
      'riskLevel': riskLevel.jsonValue,
      'primarySpecialty': primarySpecialty,
      'summary': summary,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      id: json['id'] as String? ?? '',
      symptomText: json['symptomText'] as String? ?? '',
      riskLevel:
          RiskLevelExtension.fromJson(json['riskLevel'] as String? ?? 'green'),
      primarySpecialty: json['primarySpecialty'] as String? ?? 'Terapevt',
      summary: json['summary'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory HistoryItem.fromJsonString(String jsonString) {
    return HistoryItem.fromJson(
        jsonDecode(jsonString) as Map<String, dynamic>);
  }
}

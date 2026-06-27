// Loyiha DevX jamoasi tomonidan tuzildi!!!
import '../../data/models/ai_analysis_result.dart';
import '../../data/models/patient_profile.dart';

/// Abstract interface for the AI assistant service.
/// Two implementations:
///   - [MockAiAssistantService] — works offline with rule-based logic
///   - [RemoteAiAssistantService] — placeholder for MedGemma / HuggingFace API
abstract class AiAssistantService {
  /// Analyzes symptom text and returns a structured result.
  /// [symptomText] — raw user input in Uzbek
  /// [profile]     — optional patient profile for context-aware responses
  Future<AiAnalysisResult> analyzeSymptoms({
    required String symptomText,
    PatientProfile? profile,
  });

  /// Generates context-aware follow-up questions based on the initial text.
  /// Returns a list of questions in Uzbek.
  Future<List<String>> generateFollowUp({
    required String symptomText,
    PatientProfile? profile,
  });
}

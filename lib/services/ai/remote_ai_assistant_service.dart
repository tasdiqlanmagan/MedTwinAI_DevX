// Loyiha DevX jamoasi tomonidan tuzildi!!!
import '../../data/models/ai_analysis_result.dart';
import '../../data/models/patient_profile.dart';
import 'ai_assistant_service.dart';

/// Placeholder for future MedGemma 1.5 4B / Hugging Face API integration.
/// Replace [_apiEndpoint] and [_apiKey] with real values when ready.
class RemoteAiAssistantService implements AiAssistantService {
  final String _apiEndpoint;
  final String _apiKey;

  const RemoteAiAssistantService({
    String apiEndpoint = 'https://api.example.com/medtwin/analyze',
    String apiKey = '',
  })  : _apiEndpoint = apiEndpoint,
        _apiKey = apiKey;

  @override
  Future<AiAnalysisResult> analyzeSymptoms({
    required String symptomText,
    PatientProfile? profile,
  }) async {
    // TODO: Implement MedGemma 1.5 4B or Hugging Face API call
    // Example structure:
    //
    // final response = await http.post(
    //   Uri.parse(_apiEndpoint),
    //   headers: {
    //     'Authorization': 'Bearer $_apiKey',
    //     'Content-Type': 'application/json',
    //   },
    //   body: jsonEncode({
    //     'symptom_text': symptomText,
    //     'patient_age': profile?.age,
    //     'patient_gender': profile?.gender,
    //     'chronic_conditions': profile?.chronicConditions,
    //     'current_medicines': profile?.currentMedicines,
    //     'language': 'uz',
    //     'safe_mode': true,  // Never produce diagnosis
    //   }),
    // );
    //
    // if (response.statusCode == 200) {
    //   final data = jsonDecode(response.body);
    //   return AiAnalysisResult.fromJson(data);
    // } else {
    //   throw Exception('API error: ${response.statusCode}');
    // }

    throw UnimplementedError(
      'RemoteAiAssistantService is not yet implemented. '
      'Use MockAiAssistantService for offline mode.',
    );
  }

  @override
  Future<List<String>> generateFollowUp({
    required String symptomText,
    PatientProfile? profile,
  }) async {
    // TODO: Implement follow-up question generation via API
    throw UnimplementedError(
      'RemoteAiAssistantService.generateFollowUp is not yet implemented.',
    );
  }
}

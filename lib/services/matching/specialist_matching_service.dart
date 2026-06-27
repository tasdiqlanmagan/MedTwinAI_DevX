// Loyiha DevX jamoasi tomonidan tuzildi!!!
import '../../data/models/ai_analysis_result.dart';
import '../../data/models/doctor.dart';
import '../../data/mock/mock_doctors.dart';

/// Filters mock doctors based on recommended specialties from [AiAnalysisResult].
/// Falls back to Terapevt list if no doctors found for requested specialties.
class SpecialistMatchingService {
  const SpecialistMatchingService();

  List<Doctor> match(AiAnalysisResult result) {
    return matchBySpecialties(result.recommendedSpecialties);
  }

  List<Doctor> matchBySpecialties(List<String> specialties) {
    if (specialties.isEmpty) {
      return MockDoctors.terapevts();
    }

    final matched = MockDoctors.bySpecialties(specialties);

    if (matched.isEmpty) {
      // Fallback: show Terapevt
      return MockDoctors.terapevts();
    }

    return matched;
  }

  /// Returns all available specialties from mock data
  List<String> availableSpecialties() {
    return MockDoctors.all.map((d) => d.specialty).toSet().toList()..sort();
  }
}

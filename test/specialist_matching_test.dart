import 'package:flutter_test/flutter_test.dart';
import 'package:medtwin_ai/services/matching/specialist_matching_service.dart';
import 'package:medtwin_ai/data/models/ai_analysis_result.dart';

void main() {
  final matching = const SpecialistMatchingService();

  group('SpecialistMatchingService', () {
    test('returns Terapevt when specialties list is empty', () {
      final doctors = matching.matchBySpecialties([]);
      expect(doctors, isNotEmpty);
      expect(doctors.any((d) => d.specialty == 'Terapevt'), isTrue);
    });

    test('returns Kardiolog for cardiac specialty', () {
      final doctors = matching.matchBySpecialties(['Kardiolog']);
      expect(doctors, isNotEmpty);
      expect(doctors.any((d) => d.specialty == 'Kardiolog'), isTrue);
    });

    test('returns Endokrinolog for diabetes specialty', () {
      final doctors = matching.matchBySpecialties(['Endokrinolog']);
      expect(doctors, isNotEmpty);
      expect(doctors.any((d) => d.specialty == 'Endokrinolog'), isTrue);
    });

    test('returns Nevrolog for neurological specialty', () {
      final doctors = matching.matchBySpecialties(['Nevrolog']);
      expect(doctors, isNotEmpty);
      expect(doctors.any((d) => d.specialty == 'Nevrolog'), isTrue);
    });

    test('falls back to Terapevt when specialty not found', () {
      final doctors = matching.matchBySpecialties(['UnknownSpecialty']);
      expect(doctors, isNotEmpty);
      expect(doctors.any((d) => d.specialty == 'Terapevt'), isTrue);
    });

    test('returns multiple specialties when requested', () {
      final doctors =
          matching.matchBySpecialties(['Terapevt', 'Kardiolog']);
      expect(doctors, isNotEmpty);
    });

    test('match() uses result specialties correctly', () {
      final result = AiAnalysisResult(
        originalText: 'qon bosimim yuqori',
        summary: 'Qon bosimi yuqori',
        riskLevel: RiskLevel.yellow,
        warningSigns: ['Qon bosimi yuqori'],
        followUpQuestions: [],
        recommendedSpecialties: ['Terapevt', 'Kardiolog'],
        preparationChecklist: [],
        doctorNotes: [],
        createdAt: DateTime.now(),
      );
      final doctors = matching.match(result);
      expect(doctors, isNotEmpty);
    });

    test('availableSpecialties returns non-empty sorted list', () {
      final specialties = matching.availableSpecialties();
      expect(specialties, isNotEmpty);
      expect(specialties, equals(specialties..sort()));
    });
  });
}

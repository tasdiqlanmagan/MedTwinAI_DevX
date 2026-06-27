import 'package:flutter_test/flutter_test.dart';
import 'package:medtwin_ai/core/utils/medical_safety_guard.dart';

void main() {
  group('MedicalSafetyGuard', () {
    test('validateSafeMedicalText returns true for safe text', () {
      const safeText =
          'Siz yozgan belgilar asosida kardiolog ko\'rigiga murojaat qilish tavsiya qilinadi.';
      expect(MedicalSafetyGuard.validateSafeMedicalText(safeText), isTrue);
    });

    test('validateSafeMedicalText returns false for banned phrase', () {
      const dangerousText = 'Tahlil natijalariga ko\'ra sizda diabet bor.';
      expect(MedicalSafetyGuard.validateSafeMedicalText(dangerousText), isFalse);
    });

    test('validateSafeMedicalText returns false for saraton phrase', () {
      const dangerousText = 'Bu belgilar sizda saraton bor ekanligini ko\'rsatadi.';
      expect(MedicalSafetyGuard.validateSafeMedicalText(dangerousText), isFalse);
    });

    test('validateSafeMedicalText returns false for yurak kasalligi phrase', () {
      const dangerousText = 'Sizda yurak kasalligi bor, darhol kasalxonaga boring.';
      expect(MedicalSafetyGuard.validateSafeMedicalText(dangerousText), isFalse);
    });

    test('sanitizeAiText replaces banned phrase with safe wording', () {
      const input = 'Tahlillar ko\'rsatdiki sizda diabet bor va davolash kerak.';
      final sanitized = MedicalSafetyGuard.sanitizeAiText(input);
      expect(sanitized.contains('sizda diabet bor'), isFalse);
      expect(
          sanitized.contains('shifokor ko\'rigini talab qilishi mumkin'), isTrue);
    });

    test('sanitizeAiText leaves safe text unchanged', () {
      const input = 'Belgilaringiz asosida shifokor ko\'rigiga borishingiz tavsiya qilinadi.';
      final sanitized = MedicalSafetyGuard.sanitizeAiText(input);
      expect(sanitized, equals(input));
    });

    test('sanitizeAiText handles case-insensitive replacement', () {
      const input = 'Ko\'rsatkichlar shuni ko\'rsatadiki Sizda Diabet Bor.';
      final sanitized = MedicalSafetyGuard.sanitizeAiText(input);
      expect(sanitized.toLowerCase().contains('sizda diabet bor'), isFalse);
    });

    test('chatDisclaimer is not empty', () {
      expect(MedicalSafetyGuard.chatDisclaimer, isNotEmpty);
    });

    test('mainDisclaimer is not empty', () {
      expect(MedicalSafetyGuard.mainDisclaimer, isNotEmpty);
    });

    test('redRiskSafeText does not contain diagnosis language', () {
      expect(
          MedicalSafetyGuard.validateSafeMedicalText(
              MedicalSafetyGuard.redRiskSafeText),
          isTrue);
    });
  });
}

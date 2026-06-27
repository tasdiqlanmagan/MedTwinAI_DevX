// Loyiha DevX jamoasi tomonidan tuzildi!!!
/// MedicalSafetyGuard — a utility that ensures no diagnosis-like text
/// reaches the patient app.
///
/// All AI-generated text shown to patients MUST pass through
/// [sanitizeAiText] before display.
///
/// Doctor-facing analysis (web dashboard) bypasses this guard.
class MedicalSafetyGuard {
  MedicalSafetyGuard._();

  // ── Banned diagnosis phrases ───────────────────────────────────────────────
  /// Phrases that must NEVER appear in patient-facing AI output.
  static const List<String> bannedDiagnosisPhrases = [
    'sizda diabet bor',
    'sizda saraton bor',
    'sizda yurak kasalligi bor',
    'siz yurak kasalisiz',
    'sizda gipertenziya bor',
    'sizda astma bor',
    'sizda buyrak kasalligi bor',
    'aniq tashxis',
    'tashxis qo\'yildi',
    'sizda falon kasallik bor',
    'sizda falon kasallik aniq',
    'kasalligingiz',
    'xastaligingiz',
    'sizning kasalligingiz',
    'sizda qandli diabet',
    'sizda onkologiya',
    'you have diabetes',
    'you have cancer',
    'you have heart disease',
    'diagnosis confirmed',
    'confirmed diagnosis',
  ];

  // ── Safe replacement wording ───────────────────────────────────────────────
  /// Safe wording to replace any banned diagnosis phrases.
  static const String _safeFallback =
      'Bu belgilar shifokor ko\'rigini talab qilishi mumkin';

  /// Replaces all banned phrases in [text] with safe medical wording.
  /// Should be called before rendering any AI-generated text to the patient.
  static String sanitizeAiText(String text) {
    var sanitized = text;
    for (final phrase in bannedDiagnosisPhrases) {
      if (sanitized.toLowerCase().contains(phrase.toLowerCase())) {
        // Replace the offending segment with safe wording
        final pattern = RegExp(
          RegExp.escape(phrase),
          caseSensitive: false,
        );
        sanitized = sanitized.replaceAll(pattern, _safeFallback);
      }
    }
    return sanitized;
  }

  /// Returns [true] if the text is safe for patient display.
  /// Returns [false] if it contains any banned diagnosis language.
  static bool validateSafeMedicalText(String text) {
    final lower = text.toLowerCase();
    return !bannedDiagnosisPhrases.any(
      (phrase) => lower.contains(phrase.toLowerCase()),
    );
  }

  /// Returns the standard chat disclaimer.
  static const String chatDisclaimer =
      'Men tashxis qo\'ymayman. Siz yozgan belgilarni tartiblashga yordam beraman.';

  /// Returns the main safety disclaimer.
  static const String mainDisclaimer =
      'MedTwin AI tashxis qo\'ymaydi. Yakuniy tashxis va davolash qarorini faqat shifokor qabul qiladi.';

  /// Returns the red risk safe wording.
  static const String redRiskSafeText =
      'Bu belgilar shoshilinch tibbiy baholashni talab qilishi mumkin. '
      'Iltimos, kechiktirmasdan tibbiy yordamga murojaat qiling.';

  /// Returns the pending doctor approval message.
  static const String pendingApprovalText =
      'Ko\'rik natijalari shifokor tomonidan ko\'rib chiqilmoqda.';
}

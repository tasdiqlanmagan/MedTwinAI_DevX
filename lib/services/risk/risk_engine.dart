// Loyiha DevX jamoasi tomonidan tuzildi!!!
import '../../data/models/ai_analysis_result.dart';
import '../../data/models/patient_profile.dart';

class RiskResult {
  final RiskLevel riskLevel;
  final List<String> warningSigns;

  const RiskResult({
    required this.riskLevel,
    required this.warningSigns,
  });
}

/// Deterministic rule-based risk engine.
/// Input:  symptom text + optional patient profile
/// Output: [RiskResult] with riskLevel and list of warning signs
class RiskEngine {
  RiskResult evaluate(String symptomText, {PatientProfile? profile}) {
    final lower = symptomText.toLowerCase();
    final warningSigns = <String>[];

    // ── RED triggers (immediate medical attention needed) ──────────────────
    bool isRed = false;

    if (_containsAny(lower, [
      'ko\'krak og\'rig\'i',
      'ko\'krak og\'riq',
      'yurak og\'riq',
      'ko\'krakda og\'riq',
    ])) {
      isRed = true;
      warningSigns.add('Ko\'krak og\'rig\'i aniqlandi');
    }

    if (_containsAny(lower, [
      'nafas olishim qiyin',
      'nafas ololmayapman',
      'nafas qisilish',
      'bo\'g\'ilish',
      'hansirab',
    ])) {
      isRed = true;
      warningSigns.add('Nafas olish qiyinligi aniqlandi');
    }

    if (_containsAny(lower, [
      'hushini yo\'qotdi',
      'hush ketdi',
      'hushsiz',
      'behush',
      'yiqildi',
      'yiqilib',
    ])) {
      isRed = true;
      warningSigns.add('Hushini yo\'qotish holati aniqlandi');
    }

    if (_containsAny(lower, [
      'falaj',
      'bir tomonlama zaiflik',
      'qo\'l harakatsiz',
      'oyoq harakatsiz',
      'nutq buzildi',
    ])) {
      isRed = true;
      warningSigns.add('Bir tomonlama zaiflik yoki falaj aniqlandi');
    }

    if (_containsAny(lower, ['180/120', '190/', '200/'])) {
      isRed = true;
      warningSigns.add('Juda yuqori qon bosimi (≥180/120) aniqlandi');
    }

    if (_isBpVeryHigh(lower)) {
      isRed = true;
      warningSigns.add('Kritik darajada yuqori qon bosimi aniqlandi');
    }

    if (_isSpO2Low(lower)) {
      isRed = true;
      warningSigns.add('SpO2 darajasi kritik past (92% dan past)');
    }

    if (_containsAny(lower, [
      'qattiq qon ketish',
      'juda ko\'p qon',
      'tez qon ketish',
    ])) {
      isRed = true;
      warningSigns.add('Kuchli qon ketish aniqlandi');
    }

    if (_containsAny(lower, [
      'anafil', 'tomoq shishi', 'nafas to\'xta',
      'allergik shok',
    ])) {
      isRed = true;
      warningSigns.add('Kuchli allergik reaksiya aniqlandi');
    }

    if (isRed) {
      return RiskResult(riskLevel: RiskLevel.red, warningSigns: warningSigns);
    }

    // ── YELLOW triggers ────────────────────────────────────────────────────
    bool isYellow = false;

    if (_isBpHigh(lower)) {
      isYellow = true;
      warningSigns.add('Yuqori qon bosimi aniqlandi (≥140/90)');
    }

    if (_containsAny(lower, [
      'qand yuqori', 'glyukoza yuqori', 'shakar yuqori',
      'giperglikemiya',
    ])) {
      isYellow = true;
      warningSigns.add('Yuqori qon shakar ko\'rsatkichi aniqlandi');
    }

    if (_containsAny(lower, [
      'bosh og\'rig\'i uzoq', 'bosh og\'riq kuchli',
      'doimiy bosh og\'riq', 'bosh og\'riq bir necha kun',
    ])) {
      isYellow = true;
      warningSigns.add('Uzoq davom etayotgan bosh og\'rig\'i');
    }

    if (_containsAny(lower, ['holsizlik', 'charchash', 'toliqqanlik']) &&
        profile != null &&
        profile.hasChronicConditions) {
      isYellow = true;
      warningSigns.add('Surunkali kasallik fonida holsizlik');
    }

    if (_containsAny(lower, ['isitma', 'harorat', '37', '38', '39']) &&
        !_containsAny(lower, [
          'nafas ololmayapman', 'nafas qisilish', 'bo\'g\'ilish'
        ])) {
      isYellow = true;
      warningSigns.add('Ko\'tarilgan tana harorati aniqlandi');
    }

    if (_containsAny(lower, ['150/95', '155/', '160/100', '165/', '170/'])) {
      isYellow = true;
      warningSigns.add('Qon bosimi me\'yordan yuqori (150-179 oralig\'ida)');
    }

    if (isYellow) {
      return RiskResult(
          riskLevel: RiskLevel.yellow, warningSigns: warningSigns);
    }

    // ── GREEN (mild / general) ─────────────────────────────────────────────
    if (warningSigns.isEmpty) {
      warningSigns.add('Hozircha xavfli belgi aniqlanmadi');
    }
    return RiskResult(riskLevel: RiskLevel.green, warningSigns: warningSigns);
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  bool _containsAny(String text, List<String> keywords) {
    return keywords.any((k) => text.contains(k));
  }

  bool _isBpHigh(String lower) {
    // Detect patterns like 140/90, 145/95, 150/100 etc (not 180+)
    final bpPattern = RegExp(r'(1[4-7]\d)/(\d{2,3})');
    final match = bpPattern.firstMatch(lower);
    if (match != null) {
      final systolic = int.tryParse(match.group(1) ?? '') ?? 0;
      final diastolic = int.tryParse(match.group(2) ?? '') ?? 0;
      return (systolic >= 140 && systolic < 180) || diastolic >= 90;
    }
    return false;
  }

  bool _isBpVeryHigh(String lower) {
    final bpPattern = RegExp(r'(1[89]\d|2\d\d)/(\d{2,3})');
    final match = bpPattern.firstMatch(lower);
    if (match != null) {
      final systolic = int.tryParse(match.group(1) ?? '') ?? 0;
      return systolic >= 180;
    }
    return false;
  }

  bool _isSpO2Low(String lower) {
    // Match SpO2 values below 92
    final spo2Pattern = RegExp(r'spo2\s*[=:]\s*(\d+)|(\d+)\s*%?\s*kislorod');
    final match = spo2Pattern.firstMatch(lower);
    if (match != null) {
      final val =
          int.tryParse(match.group(1) ?? match.group(2) ?? '') ?? 100;
      return val < 92;
    }
    // Check explicit mentions
    if (_containsAny(lower, ['spo2 91', 'spo2 90', 'spo2 89', 'spo2 88', 'spo2 85'])) {
      return true;
    }
    return false;
  }
}

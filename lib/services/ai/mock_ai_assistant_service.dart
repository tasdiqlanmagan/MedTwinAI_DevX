// Loyiha DevX jamoasi tomonidan tuzildi!!!
import '../../data/models/ai_analysis_result.dart';
import '../../data/models/patient_profile.dart';
import '../risk/risk_engine.dart';
import 'ai_assistant_service.dart';

/// Rule-based offline AI assistant for Uzbek medical keywords.
/// Detects 6 medical categories + general fallback.
/// Safe by design: never produces a final diagnosis.
class MockAiAssistantService implements AiAssistantService {
  final RiskEngine _riskEngine;

  MockAiAssistantService({RiskEngine? riskEngine})
      : _riskEngine = riskEngine ?? RiskEngine();

  @override
  Future<AiAnalysisResult> analyzeSymptoms({
    required String symptomText,
    PatientProfile? profile,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1500));

    final lower = symptomText.toLowerCase();
    final category = _detectCategory(lower);
    final riskResult = _riskEngine.evaluate(symptomText, profile: profile);

    return AiAnalysisResult(
      originalText: symptomText,
      summary: _buildSummary(category, riskResult.riskLevel),
      riskLevel: riskResult.riskLevel,
      warningSigns: riskResult.warningSigns,
      followUpQuestions: _buildFollowUpQuestions(category, lower),
      recommendedSpecialties: _specialtiesFor(category),
      preparationChecklist: _buildChecklist(category),
      doctorNotes: _buildDoctorNotes(symptomText, profile),
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<List<String>> generateFollowUp({
    required String symptomText,
    PatientProfile? profile,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final category = _detectCategory(symptomText.toLowerCase());
    return _buildFollowUpQuestions(category, symptomText.toLowerCase());
  }

  // ── Category Detection ────────────────────────────────────────────────────

  _MedCategory _detectCategory(String lower) {
    // Priority: cardiac chest pain first
    if (_has(lower, [
      "ko'krak og'rig'i", "ko'krak og'riq", "yurak og'riq", "ko'krakda og'riq"
    ])) {
      return _MedCategory.cardiac;
    }

    // Blood pressure / heart
    if (_has(lower, [
      'bosim', 'qon bosimi', 'qon-bosim',
      '150/95', '160/100', '180/120', '140/90',
      'yurak', "ko'krak", 'puls', 'aritmiya'
    ])) {
      return _MedCategory.cardiac;
    }

    // Diabetes / glucose
    if (_has(lower, [
      'glyukoza', 'qand', 'diabet', 'chanqash', 'siydik',
      'qandli', 'insulin', 'gipoglikemiya'
    ])) {
      return _MedCategory.diabetes;
    }

    // Neurology
    if (_has(lower, [
      "bosh og'rig'i", "bosh og'riq", 'bosh aylanishi', 'uyushish',
      'hush', 'falaj', "ko'rish buzilishi", 'nutq', 'titroq',
      'muvozanat', "bosh og'r"
    ])) {
      return _MedCategory.neurology;
    }

    // Respiratory
    if (_has(lower, [
      "yo'tal", 'nafas', 'nafas qisishi', 'isitma', 'spo2',
      'kislorod', 'bronxit', 'astma', "o'pka", 'hansirab'
    ])) {
      return _MedCategory.respiratory;
    }

    // Skin
    if (_has(lower, [
      'toshma', 'qichishish', 'teri', 'allergiya', 'urtikaria',
      'shish', 'qizarish', 'yaralar', 'ekzema'
    ])) {
      return _MedCategory.skin;
    }

    // Stomach / digestion
    if (_has(lower, [
      'qorin', 'oshqozon', "ko'ngil aynishi", 'ich ketishi',
      'qabziyat', "og'riq qorin", 'diarreya', 'ishtaha',
      "ko'ngil", 'aynish', 'qusish'
    ])) {
      return _MedCategory.digestive;
    }

    return _MedCategory.general;
  }

  bool _has(String text, List<String> keywords) =>
      keywords.any((k) => text.contains(k));

  // ── Specialties ───────────────────────────────────────────────────────────

  List<String> _specialtiesFor(_MedCategory cat) {
    switch (cat) {
      case _MedCategory.cardiac:
        return ['Terapevt', 'Kardiolog'];
      case _MedCategory.diabetes:
        return ['Endokrinolog', 'Terapevt'];
      case _MedCategory.neurology:
        return ['Nevrolog', 'Terapevt'];
      case _MedCategory.respiratory:
        return ['Terapevt', 'Pulmonolog'];
      case _MedCategory.skin:
        return ['Dermatolog', 'Allergolog'];
      case _MedCategory.digestive:
        return ['Terapevt', 'Gastroenterolog'];
      case _MedCategory.general:
        return ['Terapevt'];
    }
  }

  // ── Response Builders ─────────────────────────────────────────────────────

  String _buildSummary(_MedCategory cat, RiskLevel riskLevel) {
    const prefix =
        "Men tashxis qo'ymayman, lekin siz yozgan belgilarni tartiblab beraman.\n\n";
    switch (cat) {
      case _MedCategory.cardiac:
        return "${prefix}Siz yozgan belgilar qon bosimi yoki yurak-qon tomir tizimi bilan bog'liq xavf ehtimolini ko'rsatadi. Bu yakuniy tashxis emas — faqat shifokor aniq xulosa bera oladi.";
      case _MedCategory.diabetes:
        return "${prefix}Siz yozgan belgilar qon shakar darajasi yoki endokrin tizim bilan bog'liq bo'lishi mumkin. Bu yakuniy tashxis emas — faqat shifokor aniq xulosa bera oladi.";
      case _MedCategory.neurology:
        return "${prefix}Siz yozgan belgilar asab tizimi bilan bog'liq bo'lishi mumkin. Bu yakuniy tashxis emas — faqat shifokor aniq xulosa bera oladi.";
      case _MedCategory.respiratory:
        return "${prefix}Siz yozgan belgilar nafas olish tizimi bilan bog'liq bo'lishi mumkin. Bu yakuniy tashxis emas — faqat shifokor aniq xulosa bera oladi.";
      case _MedCategory.skin:
        return "${prefix}Siz yozgan belgilar teri yoki allergik reaksiya bilan bog'liq bo'lishi mumkin. Bu yakuniy tashxis emas — faqat shifokor aniq xulosa bera oladi.";
      case _MedCategory.digestive:
        return "${prefix}Siz yozgan belgilar hazm qilish tizimi bilan bog'liq bo'lishi mumkin. Bu yakuniy tashxis emas — faqat shifokor aniq xulosa bera oladi.";
      case _MedCategory.general:
        return "${prefix}Siz yozgan belgilar umumiy holsizlik yoki boshqa sabablar bilan bog'liq bo'lishi mumkin. Shifokor ko'rigi tavsiya qilinadi.";
    }
  }

  List<String> _buildFollowUpQuestions(_MedCategory cat, String lower) {
    final common = [
      'Bu holat qachondan beri davom etyapti?',
      'Qanday dorilar ichyapsiz?',
      "Oldin ham shunga o'xshash holat bo'lganmi?",
    ];
    switch (cat) {
      case _MedCategory.cardiac:
        return [
          "Qon bosimingiz qachon o'lchandi? Raqamlar qanday edi?",
          "Ko'krak og'rig'i yoki nafas qisishi bormi?",
          "Oldin ham qon bosimingiz yuqori bo'lganmi?",
          ...common,
        ];
      case _MedCategory.diabetes:
        return [
          'Qon shakar darajangizni oxirgi marta qachon tekshirdingiz?',
          'Tez-tez siydik chiqish bormi?',
          'Oyoqlarda uyushish yoki achishish bormi?',
          ...common,
        ];
      case _MedCategory.neurology:
        return [
          "Bosh og'rig'i qayerda boshlanadi — chapda, o'ngda yoki to'liq?",
          "Ko'rishingizda o'zgarish bormi?",
          "Qo'l yoki oyoqda zaiflik bormi?",
          "Bosh aylanishi yoki muvozanat yo'qolishi bormi?",
          ...common,
        ];
      case _MedCategory.respiratory:
        return [
          'Haroratlaringiz qancha?',
          'Nafas olish qachon qiyinlashdi?',
          "Yo'tal quru yoki balg'amli?",
          'Kislorod darajangizni o\'lchadingizmi (SpO2)?',
          ...common,
        ];
      case _MedCategory.skin:
        return [
          "Toshma qachon paydo bo'ldi?",
          "Yangi oziq-ovqat yoki dori iste'mol qildingizmi?",
          'Qichishish bormi? Shish bormi?',
          "Avval allergiya bo'lganmi?",
          ...common,
        ];
      case _MedCategory.digestive:
        return [
          "Qorin og'rig'i qaysi joyda?",
          "So'nggi paytda nima yedingiz?",
          "Qon ko'rindimi (qusishda yoki ichda)?",
          'Haroratlaringiz bormi?',
          ...common,
        ];
      case _MedCategory.general:
        return [
          'Haroratlaringiz qancha?',
          'Uyqu holatingiz qanday?',
          'Ishtahangiz bormi?',
          ...common,
        ];
    }
  }

  List<String> _buildChecklist(_MedCategory cat) {
    final common = [
      "Shikoyat qachondan boshlanganini yozib qo'ying",
      "Qabul qilayotgan dorilar ro'yxatini tayyorlang",
      'Oldingi analiz javoblarini olib boring',
    ];
    switch (cat) {
      case _MedCategory.cardiac:
        return [
          "Oxirgi qon bosimi o'lchovlarini yozib boring",
          "EKG natijalaringiz bo'lsa olib boring",
          ...common,
          "Yurak bilan bog'liq oldingi muammolarni sanab qo'ying",
        ];
      case _MedCategory.diabetes:
        return [
          'Qon shakar darajasi natijalarini yozib boring',
          "Insulinograf yoki glikemiya jurnali bo'lsa olib boring",
          ...common,
          "So'nggi 3 oylik HbA1c natijasini olib boring",
        ];
      case _MedCategory.neurology:
        return [
          "Bosh og'rig'ining joyi va xarakterini tasvirlab boring",
          "MRI yoki CT natijalaringiz bo'lsa olib boring",
          ...common,
          'Stressli holatlar yoki uyqu buzilishini qayd qiling',
        ];
      case _MedCategory.respiratory:
        return [
          'Harorat dinamikasini kuzatib yozing',
          "SpO2 o'lchovlarini yozib boring (bo'lsa)",
          "Rentgen yoki CT natijalaringiz bo'lsa olib boring",
          ...common,
        ];
      case _MedCategory.skin:
        return [
          "Toshma yoki o'zgarishlarning suratini oling",
          "Yangi ishlatgan mahsulotlar ro'yxatini tayyorlang",
          ...common,
          "Allergiya tarixini yozib qo'ying",
        ];
      case _MedCategory.digestive:
        return [
          'Axlat va qusish tavsifini yozib boring',
          "So'nggi 48 soatlik ovqat ro'yxatini eslang",
          "Og'riqning kuchayish vaqtini belgilang",
          ...common,
        ];
      case _MedCategory.general:
        return [
          'Umumiy ahvol dinamikasini yozib boring',
          ...common,
          "Vitamin yoki qo'shimchalar iste'mol qilayotgan bo'lsangiz qayd eting",
        ];
    }
  }

  List<String> _buildDoctorNotes(
      String symptomText, PatientProfile? profile) {
    final notes = <String>[
      'Bemor o\'z so\'zi bilan: "$symptomText"',
    ];
    if (profile != null) {
      notes.add('Yosh: ${profile.age}, Jinsi: ${profile.gender}');
      if (profile.hasChronicConditions) {
        notes.add('Surunkali kasalliklar: ${profile.chronicConditions}');
      }
      if (profile.hasMedicines) {
        notes.add("Qabul qiladigan dorilar: ${profile.currentMedicines}");
      }
      if (profile.hasAllergies) {
        notes.add('Allergiya: ${profile.allergies}');
      }
    }
    return notes;
  }
}

// ── Category enum ─────────────────────────────────────────────────────────────

enum _MedCategory {
  cardiac,
  diabetes,
  neurology,
  respiratory,
  skin,
  digestive,
  general,
}

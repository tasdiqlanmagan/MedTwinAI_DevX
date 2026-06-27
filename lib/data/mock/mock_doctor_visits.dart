// Loyiha DevX jamoasi tomonidan tuzildi!!!
import '../models/doctor_visit_record.dart';
import '../models/ai_analysis_result.dart';

/// Mock doctor visit records for MVP demonstration.
///
/// In production these come from the doctor web dashboard
/// after the doctor has reviewed and approved the data.
class MockDoctorVisits {
  MockDoctorVisits._();

  static List<DoctorVisitRecord> forPatient(String patientId) {
    return [
      // ── Visit 1: Approved — Cardiology ────────────────────────────────────
      DoctorVisitRecord(
        id: 'visit-001',
        patientId: patientId,
        visitId: 'VID-2026-001',
        doctorId: 'doc-kardiolog-001',
        doctorName: 'Dr. Shavkat Yusupov',
        clinicName: 'Toshkent Kardiologiya Markazi',
        visitDate: DateTime.now().subtract(const Duration(days: 14)),
        bloodPressure: '145/92',
        pulse: 88,
        glucose: null,
        spo2: 97,
        temperature: 36.7,
        diabetesHistory: false,
        hypertensionHistory: true,
        mainComplaint: 'Bosh og\'rig\'i va qon bosimi yuqori',
        currentMedicines: 'Enalapril 5mg, Aspirin 100mg',
        allergies: null,
        // DOCTOR-ONLY (never shown to patient)
        structuredLabJson: '{"systolic":145,"diastolic":92,"pulse":88}',
        aiDoctorAnalysis: 'Bemorning qon bosimi 145/92 mmHg. Gipertenziya 2-daraja belgilari.',
        aiRiskReasoning: 'Yuqori qon bosimi uchun Enalapril dozasini oshirish kerak bo\'lishi mumkin.',
        abnormalValues: ['Qon bosimi: 145/92 (norm: <130/80)'],
        protocolReferences: ['WHO Hypertension Guidelines 2023'],
        suggestedTests: ['EKG', 'Qon biokimyosi', 'Siydik tahlili'],
        suggestedSpecialties: ['Kardiolog', 'Nefrolog'],
        doctorDecisionSupportNote: 'Enalapril dozasini 10mg ga oshirish va 2 haftadan keyin nazorat.',
        // PATIENT-VISIBLE (approved by doctor)
        isApprovedForPatient: true,
        doctorApprovedSummary:
            'Shifokor ko\'rigida qon bosimingiz me\'yordan yuqori ekanligi aniqlandi. '
            'Davolash rejasi tuzildi.',
        doctorFinalRecommendation:
            'Shifokor tomonidan dori dozasi moslashtirildi. '
            'Nazorat uchun 2 haftadan keyin qayta ko\'rikka kelish tavsiya qilinadi.',
        nextSteps: [
          'Har kuni ertalab qon bosimingizni o\'lchab yozing',
          'Dorilarni vaqtida qabul qiling',
          '2 haftadan keyin kardiolog ko\'rigiga keling',
          'Tuz iste\'molini kamaytiring',
        ],
        referredSpecialties: ['Kardiolog'],
        followUpDate: DateTime.now().add(const Duration(days: 0)),
        safeStatusMessage: 'Shifokor tomonidan tasdiqlangan tavsiya mavjud.',
        riskLevel: RiskLevel.yellow,
        createdAt: DateTime.now().subtract(const Duration(days: 14)),
        updatedAt: DateTime.now().subtract(const Duration(days: 12)),
      ),

      // ── Visit 2: Pending approval — General ───────────────────────────────
      DoctorVisitRecord(
        id: 'visit-002',
        patientId: patientId,
        visitId: 'VID-2026-002',
        doctorId: 'doc-terapevt-001',
        doctorName: 'Dr. Malika Rahimova',
        clinicName: '1-sonli Shahar Ko\'p Tarmoqli Klinikasi',
        visitDate: DateTime.now().subtract(const Duration(days: 3)),
        bloodPressure: '135/88',
        pulse: 82,
        glucose: 5.4,
        spo2: 98,
        temperature: 37.1,
        diabetesHistory: false,
        hypertensionHistory: true,
        mainComplaint: 'Holsizlik va bosh og\'rig\'i',
        currentMedicines: 'Enalapril 10mg',
        allergies: null,
        // Doctor-only fields not shown to patient
        aiDoctorAnalysis: null,
        aiRiskReasoning: null,
        abnormalValues: [],
        protocolReferences: [],
        suggestedTests: ['UAC', 'Biokimyo'],
        suggestedSpecialties: ['Terapevt'],
        doctorDecisionSupportNote: null,
        // NOT yet approved for patient
        isApprovedForPatient: false,
        safeStatusMessage: 'Ko\'rik natijalari shifokor tomonidan ko\'rib chiqilmoqda.',
        riskLevel: RiskLevel.green,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        updatedAt: DateTime.now().subtract(const Duration(days: 3)),
      ),

      // ── Visit 3: Approved — Referred ──────────────────────────────────────
      DoctorVisitRecord(
        id: 'visit-003',
        patientId: patientId,
        visitId: 'VID-2026-003',
        doctorId: 'doc-endokrinolog-001',
        doctorName: 'Dr. Nilufar Xasanova',
        clinicName: 'Endokrinologiya Ixtisoslashtirilgan Markazi',
        visitDate: DateTime.now().subtract(const Duration(days: 30)),
        bloodPressure: '130/85',
        pulse: 76,
        glucose: 7.8,
        spo2: 98,
        temperature: 36.5,
        diabetesHistory: false,
        hypertensionHistory: false,
        mainComplaint: 'Chanqash va tez-tez siydikka borish',
        currentMedicines: null,
        allergies: null,
        // Doctor-only
        structuredLabJson: '{"glucose_fasting":7.8,"hba1c":6.2}',
        aiDoctorAnalysis: 'Glukoza ko\'rsatkichi me\'yordan yuqori. Prediabet belgilari.',
        aiRiskReasoning: 'HbA1c 6.2% — prediabet zonasi. Endokrinolog kuzatuvi zarur.',
        abnormalValues: ['Glukoza: 7.8 mmol/L (norm: <6.1)', 'HbA1c: 6.2% (norm: <5.7%)'],
        protocolReferences: ['ADA Diabetes Standards 2024'],
        suggestedTests: ['HbA1c takroriy', 'Oral glyukoza tolerantlik testi'],
        suggestedSpecialties: ['Endokrinolog'],
        doctorDecisionSupportNote: 'Prediabet holati. Hayot tarzi o\'zgartirishlar tavsiya qilindi.',
        // Patient-visible
        isApprovedForPatient: true,
        doctorApprovedSummary:
            'Ko\'rik natijalariga asosan qon qandingiz me\'yordan biroz yuqori. '
            'Endokrinolog kuzatuvi tavsiya qilinmoqda.',
        doctorFinalRecommendation:
            'Hayot tarzini o\'zgartirish: ko\'proq harakat qilish, shakar iste\'molini kamaytirish. '
            '3 oydan keyin takroriy analiz.',
        nextSteps: [
          'Shirinliklarni kam iste\'mol qiling',
          'Kuniga 30 daqiqa piyoda yuring',
          'Qon qandini 1 oyda bir marta tekshiring',
          '3 oy ichida endokrinologga qayta boring',
        ],
        referredSpecialties: ['Endokrinolog'],
        followUpDate: DateTime.now().add(const Duration(days: 60)),
        safeStatusMessage: 'Shifokor tavsiyalari tasdiqlandi.',
        riskLevel: RiskLevel.yellow,
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
        updatedAt: DateTime.now().subtract(const Duration(days: 28)),
      ),
    ];
  }

  /// Returns the latest approved visit for a patient, or null.
  static DoctorVisitRecord? latestApproved(String patientId) {
    final visits = forPatient(patientId);
    try {
      return visits.firstWhere((v) => v.isApprovedForPatient);
    } catch (_) {
      return null;
    }
  }
}

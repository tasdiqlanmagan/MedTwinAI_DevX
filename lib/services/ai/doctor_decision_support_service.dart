// Loyiha DevX jamoasi tomonidan tuzildi!!!
/// Doctor Decision Support Service — PLACEHOLDER
///
/// This service provides short clinical decision support notes for doctors
/// based on AI analysis of patient symptoms, vitals, and lab results.
///
/// OUTPUT IS DOCTOR-ONLY — must never be shown raw to patients.
///
/// Integration steps (future web dashboard only):
///   1. Receive structured patient data (vitals + lab JSON + symptom text)
///   2. Query PubMed/Bert retrieval service for relevant guidelines
///   3. Use MedGemma to generate a short clinical note for the doctor
///   4. Store as [DoctorVisitRecord.doctorDecisionSupportNote]
///   5. Doctor reviews, edits, and approves before patient sees anything
///
/// ⚠️ IMPORTANT: This output is DOCTOR-FACING ONLY.
class DoctorDecisionSupportService {
  DoctorDecisionSupportService._();

  // TODO(future): Integrate MedGemma for clinical note generation
  // TODO(future): Add PubMedBERT retrieval for protocol lookup
  // TODO(future): Implement structured output (risky findings, tests, referrals)
  // TODO(future): Add doctor review/approval workflow before patient exposure

  /// Generates a short clinical decision support note for the doctor.
  /// Returns a [DoctorSupportNote] with safe/risky findings and suggestions.
  Future<DoctorSupportNote> generateNote({
    required String patientId,
    required String symptomText,
    String? structuredLabJson,
    String? bloodPressure,
    int? pulse,
    double? glucose,
    int? spo2,
  }) async {
    // TODO(future): Replace with real MedGemma + PubMedBERT pipeline
    return DoctorSupportNote(
      riskySigns: [],
      suggestedTests: [],
      suggestedReferrals: [],
      clinicalNote: 'Doctor decision support integration pending.',
      generatedAt: DateTime.now(),
    );
  }
}

/// A structured doctor-only clinical support note.
/// Never display this directly to patients.
class DoctorSupportNote {
  final List<String> riskySigns;
  final List<String> suggestedTests;
  final List<String> suggestedReferrals;
  final String clinicalNote;
  final DateTime generatedAt;

  const DoctorSupportNote({
    required this.riskySigns,
    required this.suggestedTests,
    required this.suggestedReferrals,
    required this.clinicalNote,
    required this.generatedAt,
  });
}

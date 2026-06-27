// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/doctor_visit_record.dart';

/// Displays all patient-visible vitals and clinical info from a [DoctorVisitRecord].
///
/// SAFETY RULE: This widget ONLY renders fields that are safe for patient view:
///   - doctor-entered measurements (BP, pulse, glucose, SpO2, temp)
///   - clinical history (diabetes, hypertension)
///   - main complaint, medicines, allergies
///   - visit meta (date, doctor name, clinic)
///   - doctor-approved summary, next steps, referrals, follow-up
///
/// It NEVER renders:
///   - aiDoctorAnalysis
///   - aiRiskReasoning
///   - structuredLabJson
///   - abnormalValues
///   - protocolReferences
///   - suggestedTests (raw AI output)
///   - doctorDecisionSupportNote
class VisitVitalsCard extends StatelessWidget {
  final DoctorVisitRecord visit;

  /// If true, shows a compact summary (for Home screen Digital Twin).
  /// If false, shows the full expanded card (for Profile screen).
  final bool compact;

  const VisitVitalsCard({
    super.key,
    required this.visit,
    this.compact = false,
  });

  static const String _missing = 'Ma\'lumot hali kiritilmagan';
  static const String _notAvailable = 'Ko\'rsatkich mavjud emas';
  static const String _aiSafetyNote =
      'AI tahlili shifokorga yordamchi ma\'lumot sifatida beriladi. '
      'Bemor ilovasida faqat shifokor tasdiqlagan ma\'lumotlar ko\'rsatiladi.';
  static const String _pendingText =
      'Ko\'rik natijalari shifokor tomonidan ko\'rib chiqilmoqda.';

  @override
  Widget build(BuildContext context) {
    // If NOT approved, always show only pending message
    if (!visit.isApprovedForPatient) {
      return _buildPendingCard();
    }

    return compact ? _buildCompactCard() : _buildFullCard();
  }

  // ── Pending (not approved) ─────────────────────────────────────────────────

  Widget _buildPendingCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.accentBlue,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.hourglass_top_rounded,
                size: 20, color: AppTheme.primaryBlue),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _pendingText,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryBlue,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  _aiSafetyNote,
                  style: TextStyle(
                    fontSize: 10,
                    color: AppTheme.textHint,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Compact (Home screen Digital Twin) ────────────────────────────────────

  Widget _buildCompactCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: AppTheme.premiumShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryBlue.withOpacity(0.08),
                  AppTheme.background,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.monitor_heart_outlined,
                      size: 18, color: AppTheme.primaryBlue),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Digital Twin — Oxirgi ko\'rik',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.softGreenBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Tasdiqlangan ✓',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.softGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Visit meta row
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Row(
              children: [
                const Icon(Icons.person_outlined,
                    size: 13, color: AppTheme.textHint),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${visit.doctorName} · ${visit.clinicName}',
                    style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textHint,
                        fontWeight: FontWeight.w500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  _fmt(visit.visitDate),
                  style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textHint,
                      fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),

          // Vitals grid (compact 2-column)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _vitalChip(Icons.favorite_border_rounded,
                    visit.bloodPressure ?? _notAvailable, 'Qon bosimi',
                    Colors.redAccent),
                _vitalChip(Icons.monitor_heart_outlined,
                    visit.pulse != null ? '${visit.pulse} bpm' : _notAvailable,
                    'Puls', Colors.orange),
                _vitalChip(Icons.water_drop_outlined,
                    visit.glucose != null
                        ? '${visit.glucose} mmol/L'
                        : _notAvailable,
                    'Glyukoza', const Color(0xFF7B61FF)),
                _vitalChip(Icons.air_outlined,
                    visit.spo2 != null ? '${visit.spo2}%' : _notAvailable,
                    'SpO₂', AppTheme.primaryBlue),
                _vitalChip(Icons.thermostat_outlined,
                    visit.temperature != null
                        ? '${visit.temperature}°C'
                        : _notAvailable,
                    'Harorat', AppTheme.riskYellow),
              ],
            ),
          ),

          // Doctor-approved summary (short)
          if (visit.doctorApprovedSummary != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.softGreenBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.verified_outlined,
                        size: 14, color: AppTheme.softGreen),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        visit.doctorApprovedSummary!,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.softGreen,
                          height: 1.4,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            const SizedBox(height: 14),
        ],
      ),
    );
  }

  // ── Full (Profile screen) ──────────────────────────────────────────────────

  Widget _buildFullCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Visit meta ────────────────────────────────────────────────────────
        _sectionLabel(Icons.person_outlined, AppTheme.primaryBlue,
            '${visit.doctorName} · ${visit.clinicName}  •  ${_fmt(visit.visitDate)}'),

        const SizedBox(height: 14),

        // ── Vitals block ──────────────────────────────────────────────────────
        _sectionTitle('Tibbiy ko\'rsatkichlar'),
        const SizedBox(height: 10),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 2.4,
          children: [
            _vitalTile(Icons.favorite_border_rounded, 'Qon bosimi',
                visit.bloodPressure ?? _notAvailable, Colors.redAccent),
            _vitalTile(Icons.monitor_heart_outlined, 'Puls',
                visit.pulse != null ? '${visit.pulse} bpm' : _notAvailable,
                Colors.orange),
            _vitalTile(Icons.water_drop_outlined, 'Glyukoza',
                visit.glucose != null
                    ? '${visit.glucose} mmol/L'
                    : _notAvailable,
                const Color(0xFF7B61FF)),
            _vitalTile(Icons.air_outlined, 'SpO₂',
                visit.spo2 != null ? '${visit.spo2}%' : _notAvailable,
                AppTheme.primaryBlue),
            _vitalTile(Icons.thermostat_outlined, 'Tana harorati',
                visit.temperature != null
                    ? '${visit.temperature}°C'
                    : _notAvailable,
                AppTheme.riskYellow),
          ],
        ),

        const SizedBox(height: 16),

        // ── Clinical history ──────────────────────────────────────────────────
        _sectionTitle('Klinik ma\'lumotlar'),
        const SizedBox(height: 10),
        _infoRow(Icons.medical_information_outlined, 'Asosiy shikoyat',
            visit.mainComplaint.isEmpty ? _missing : visit.mainComplaint),
        _divider(),
        _infoRow(Icons.medication_outlined, 'Qabul qilinayotgan dorilar',
            visit.currentMedicines ?? _missing),
        _divider(),
        _infoRow(Icons.warning_amber_outlined, 'Allergiyalar',
            visit.allergies ?? _missing),
        _divider(),
        _boolRow(Icons.bloodtype_outlined, 'Qandli diabet tarixi',
            visit.diabetesHistory),
        _divider(),
        _boolRow(Icons.monitor_heart_outlined, 'Gipertenziya tarixi',
            visit.hypertensionHistory),

        const SizedBox(height: 16),

        // ── Doctor-approved recommendation ────────────────────────────────────
        if (visit.doctorApprovedSummary != null ||
            visit.doctorFinalRecommendation != null) ...[
          _sectionTitle('Shifokor xulosasi'),
          const SizedBox(height: 10),
          if (visit.doctorApprovedSummary != null)
            _approvedBlock(visit.doctorApprovedSummary!),
          if (visit.doctorFinalRecommendation != null) ...[
            const SizedBox(height: 8),
            _recommendBlock(visit.doctorFinalRecommendation!),
          ],
          const SizedBox(height: 14),
        ],

        // ── Next steps ────────────────────────────────────────────────────────
        if (visit.nextSteps.isNotEmpty) ...[
          _sectionTitle('Keyingi qadamlar'),
          const SizedBox(height: 10),
          ...visit.nextSteps.map((s) => _stepRow(s)),
          const SizedBox(height: 14),
        ],

        // ── Referred specialists ──────────────────────────────────────────────
        if (visit.referredSpecialties.isNotEmpty) ...[
          _sectionTitle('Yo\'naltirilgan mutaxassislar'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: visit.referredSpecialties
                .map((s) => _specialtyChip(s))
                .toList(),
          ),
          const SizedBox(height: 14),
        ],

        // ── Follow-up date ────────────────────────────────────────────────────
        if (visit.followUpDate != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.riskYellowBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.event_rounded,
                    size: 16, color: AppTheme.riskYellow),
                const SizedBox(width: 8),
                Text(
                  'Navbatdagi ko\'rik: ${_fmt(visit.followUpDate!)}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.riskYellow,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // ── AI safety note ────────────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.surfaceVariant,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.borderLight),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.shield_outlined,
                  size: 14, color: AppTheme.textHint),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  _aiSafetyNote,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.textHint,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  Widget _vitalChip(
      IconData icon, String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label,
                  style: TextStyle(
                      fontSize: 9,
                      color: color.withOpacity(0.7),
                      fontWeight: FontWeight.w600)),
              Text(value,
                  style: TextStyle(
                      fontSize: 12,
                      color: color,
                      fontWeight: FontWeight.w800)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _vitalTile(
      IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label,
                    style: TextStyle(
                        fontSize: 9,
                        color: color.withOpacity(0.7),
                        fontWeight: FontWeight.w600)),
                Text(value,
                    style: TextStyle(
                        fontSize: 12,
                        color: value == _notAvailable
                            ? AppTheme.textHint
                            : color,
                        fontWeight: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppTheme.textHint),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 10,
                        color: AppTheme.textHint,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(value,
                    style: TextStyle(
                        fontSize: 13,
                        color: value == _missing
                            ? AppTheme.textHint
                            : AppTheme.textPrimary,
                        fontWeight: value == _missing
                            ? FontWeight.w400
                            : FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _boolRow(IconData icon, String label, bool value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppTheme.textHint),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label,
                style: const TextStyle(
                    fontSize: 13, color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w600)),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: value ? AppTheme.riskRedBg : AppTheme.softGreenBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              value ? 'Ha' : 'Yo\'q',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: value ? AppTheme.riskRed : AppTheme.softGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _approvedBlock(String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.softGreenBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.verified_outlined,
              size: 16, color: AppTheme.softGreen),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.softGreen,
                    height: 1.5,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _recommendBlock(String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.accentBlue,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(text,
          style: const TextStyle(
              fontSize: 13,
              color: AppTheme.primaryBlue,
              height: 1.5,
              fontWeight: FontWeight.w600)),
    );
  }

  Widget _stepRow(String step) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_outline_rounded,
              size: 16, color: AppTheme.softGreen),
          const SizedBox(width: 8),
          Expanded(
            child: Text(step,
                style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textPrimary,
                    height: 1.4)),
          ),
        ],
      ),
    );
  }

  Widget _specialtyChip(String label) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.accentBlue,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.2)),
      ),
      child: Text(label,
          style: const TextStyle(
              fontSize: 12,
              color: AppTheme.primaryBlue,
              fontWeight: FontWeight.w700)),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(title,
        style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary));
  }

  Widget _sectionLabel(IconData icon, Color color, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text,
              style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textHint,
                  fontWeight: FontWeight.w500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }

  Widget _divider() =>
      const Divider(height: 1, thickness: 0.5, color: AppTheme.divider);

  String _fmt(DateTime dt) =>
      '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year}';
}

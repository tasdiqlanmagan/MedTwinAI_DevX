// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/ai_analysis_result.dart';
import '../../data/models/doctor.dart';
import '../../services/matching/specialist_matching_service.dart';
import '../widgets/risk_badge.dart';
import '../widgets/safety_disclaimer.dart';
import '../widgets/doctor_card.dart';
import '../specialists/specialists_screen.dart';
import '../doctor_chat/doctor_chat_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class RiskResultScreen extends StatelessWidget {
  final AiAnalysisResult result;

  const RiskResultScreen({super.key, required this.result});

  List<Doctor> get _doctors {
    return const SpecialistMatchingService().match(result);
  }

  @override
  Widget build(BuildContext context) {
    final isRed = result.riskLevel == RiskLevel.red;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tahlil natijalari'),
        actions: [
          IconButton(
            icon: const Icon(Icons.people_alt_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SpecialistsScreen(
                    specialties: result.recommendedSpecialties,
                  ),
                ),
              );
            },
            tooltip: 'Shifokorlar',
          ),
        ],
      ),
      body: ListView(
        children: [
          // Red risk: emergency banner at top
          if (isRed) _buildEmergencyBanner(),

          const SizedBox(height: 16),

          // Risk badge (large)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: RiskBadge(riskLevel: result.riskLevel, large: true),
          ),

          const SizedBox(height: 16),

          // Summary
          SectionCard(
            title: 'Belgilar xulosasi',
            icon: Icons.summarize_outlined,
            items: [result.summary],
          ),

          // Warning signs
          if (result.warningSigns.isNotEmpty)
            SectionCard(
              title: 'E\'tiborga olingan belgilar',
              icon: Icons.warning_amber_rounded,
              items: result.warningSigns,
              iconColor: result.riskLevel == RiskLevel.red
                  ? AppTheme.riskRed
                  : AppTheme.riskYellow,
            ),

          // Recommended specialties
          SectionCard(
            title: 'Tavsiya etilgan mutaxassislar',
            icon: Icons.medical_services_outlined,
            items: result.recommendedSpecialties,
            iconColor: AppTheme.softGreen,
          ),

          // Preparation checklist (interactive)
          if (result.preparationChecklist.isNotEmpty)
            ChecklistCard(
              title: 'Shifokorga tayyorlanish',
              items: result.preparationChecklist,
            ),

          // Follow-up questions
          if (result.followUpQuestions.isNotEmpty)
            SectionCard(
              title: 'Qo\'shimcha savollar',
              icon: Icons.help_outline_rounded,
              items: result.followUpQuestions,
              iconColor: AppTheme.primaryBlue,
            ),

          // Doctor notes
          if (result.doctorNotes.isNotEmpty)
            SectionCard(
              title: 'Shifokorga aytish kerak bo\'lgan ma\'lumotlar',
              icon: Icons.note_alt_outlined,
              items: result.doctorNotes,
              iconColor: AppTheme.textSecondary,
            ),

          // Safety disclaimer
          SafetyDisclaimer(text: AppConstants.mainDisclaimer),

          const SizedBox(height: 16),

          // Top recommended doctors
          if (_doctors.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Tavsiya etilgan shifokorlar',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => SpecialistsScreen(
                          specialties: result.recommendedSpecialties,
                        ),
                      ),
                    ),
                    child: const Text('Barchasi'),
                  ),
                ],
              ),
            ),
            ...(_doctors.take(3).map(
                  (doc) => DoctorCard(
                    doctor: doc,
                    onChat: () => _openChat(context, doc),
                    onVideo: () => _openVideo(context, doc),
                    onAppointment: () => _showAppointmentDialog(context, doc),
                  ),
                )),
            const SizedBox(height: 8),
          ],

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildEmergencyBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.riskRedBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.riskRed.withOpacity(0.25), width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.emergency_rounded,
              color: AppTheme.riskRed, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Shoshilinch tibbiy yordam kerak bo\'lishi mumkin',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.riskRed,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppConstants.redRiskDisclaimer,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.riskRed.withOpacity(0.8),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _callEmergency(),
                        icon: const Icon(Icons.call, size: 16),
                        label: const Text('103 - Tez yordam'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.riskRed,
                          side: const BorderSide(color: AppTheme.riskRed),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _callEmergency() async {
    final uri = Uri.parse('tel:103');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _openChat(BuildContext context, Doctor doctor) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DoctorChatScreen(doctor: doctor, isRecommended: true),
      ),
    );
  }

  Future<void> _openVideo(BuildContext context, Doctor doctor) async {
    if (doctor.videoRoomUrl == null) return;
    final uri = Uri.parse(doctor.videoRoomUrl!);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showAppointmentDialog(BuildContext context, Doctor doctor) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('So\'rov yuborildi ✓'),
        content: Text(
          '${doctor.fullName} shifokoriga qabul so\'rovi yuborildi.\n\n'
          'Shifokor tasdiqlagandan keyin sizga xabar beriladi.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Yaxshi'),
          ),
        ],
      ),
    );
  }
}

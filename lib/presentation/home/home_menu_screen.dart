// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../data/local/local_storage_service.dart';
import '../../data/models/patient_profile.dart';
import '../../data/models/history_item.dart';
import '../../data/models/doctor_visit_record.dart';
import '../../data/mock/mock_doctor_visits.dart';
import '../widgets/animated_list_item.dart';
import '../widgets/risk_badge.dart';
import '../widgets/app_card.dart';
import '../widgets/safety_banner.dart';
import '../widgets/section_header.dart';
import '../widgets/visit_vitals_card.dart';
import '../medications/medication_reminders_screen.dart';


class HomeMenuScreen extends StatefulWidget {
  final ValueChanged<int> onNavigate;

  const HomeMenuScreen({super.key, required this.onNavigate});

  @override
  State<HomeMenuScreen> createState() => _HomeMenuScreenState();
}

class _HomeMenuScreenState extends State<HomeMenuScreen> {
  PatientProfile? _profile;
  HistoryItem? _lastAnalysis;
  DoctorVisitRecord? _latestApprovedVisit;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final profile = await LocalStorageService.instance.getPatientProfile();
    final history = await LocalStorageService.instance.getHistory();
    // Load mock doctor visits for the patient
    DoctorVisitRecord? approvedVisit;
    if (profile?.patientId != null) {
      final visits = MockDoctorVisits.forPatient(profile!.patientId!);
      approvedVisit = LocalStorageService.instance.getLatestApprovedVisit(visits);
    } else {
      // Fallback: use a demo visit for first-time users
      final demoVisits = MockDoctorVisits.forPatient('MT-DEMO');
      approvedVisit = LocalStorageService.instance.getLatestApprovedVisit(demoVisits);
    }
    if (mounted) {
      setState(() {
        _profile = profile;
        if (history.isNotEmpty) {
          _lastAnalysis = history.first;
        }
        _latestApprovedVisit = approvedVisit;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final patientName = _profile?.fullName ?? 'Bemor';

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.primaryBlue.withOpacity(0.06),
              AppTheme.background,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _loadData,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildHeader(),
                ),
                const SizedBox(height: 16),
                AnimatedListItem(
                  index: 0,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _buildWelcomeCard(patientName),
                  ),
                ),
                const SizedBox(height: 12),
                AnimatedListItem(
                  index: 1,
                  child: SafetyBanner(
                    text: AppConstants.mainDisclaimer,
                  ),
                ),
                // ── Digital Twin section ─────────────────────────────────
                AnimatedListItem(
                  index: 2,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _buildDigitalTwinSection(),
                  ),
                ),
                const SizedBox(height: 20),
                const SectionHeader(title: 'Tezkor xizmatlar'),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildQuickActionsGrid(),
                ),
                const SizedBox(height: 24),
                 if (_lastAnalysis != null) ...[
                   const SectionHeader(title: 'Oxirgi tahlil natijasi'),
                   const SizedBox(height: 8),
                   AnimatedListItem(
                     index: 4,
                     child: _buildRecentAnalysisCard(),
                   ),
                   const SizedBox(height: 20),
                 ],
                 AnimatedListItem(
                   index: 5,
                   child: Padding(
                     padding: const EdgeInsets.symmetric(horizontal: 16),
                     child: _buildMedicationQuickCard(),
                   ),
                 ),
                 const SizedBox(height: 20),
                 AnimatedListItem(
                   index: 6,
                   child: _buildHealthTipCard(),
                 ),
                  const SizedBox(height: 120),
                ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primaryBlue, AppTheme.primaryBlueLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryBlue.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.medical_services_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'MedTwin AI',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  'Tibbiy yordamchi v${AppConstants.appVersion}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        IconButton(
          onPressed: () => widget.onNavigate(4), // Go to Profile
          icon: CircleAvatar(
            backgroundColor: AppTheme.primaryBlue.withOpacity(0.1),
            child: const Icon(Icons.person_rounded, color: AppTheme.primaryBlue),
          ),
        ),
      ],
    );
  }

  Widget _buildDigitalTwinSection() {
    if (_latestApprovedVisit == null) {
      // No visits yet — show a soft empty state
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.borderLight),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.monitor_heart_outlined,
                  size: 20, color: AppTheme.primaryBlue),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Digital Twin — Ko\'rsatkichlar',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Hali shifokor tasdiqlagan ko\'rik mavjud emas. Shifokor ko\'rigidan so\'ng bu yerda barcha tibbiy ko\'rsatkichlar ko\'rinadi.',
                    style: TextStyle(
                      fontSize: 11,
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Digital Twin — Oxirgi ko\'rik'),
        const SizedBox(height: 8),
        VisitVitalsCard(visit: _latestApprovedVisit!, compact: true),
      ],
    );
  }

  Widget _buildWelcomeCard(String name) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue,
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [AppTheme.primaryBlue, AppTheme.primaryBlueDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: AppTheme.activeShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Salom, $name! 👋',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _profile?.gender == 'Erkak' ? 'Erkak' : 'Ayol',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'MedTwin AI sizga belgilarni saralash va shifokor qabuliga tayyorlanishda yordam beradi.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsGrid() {
    final actions = [
      _QuickAction(
        icon: Icons.chat_bubble_outline_rounded,
        title: 'Semptom Chat',
        subtitle: 'AI bilan suhbat',
        color: const Color(0xFFE8F0FE),
        iconColor: AppTheme.primaryBlue,
        onTap: () => widget.onNavigate(1), // Chat tab
      ),
      _QuickAction(
        icon: Icons.people_alt_outlined,
        title: 'Mutaxassislar',
        subtitle: 'Konsultatsiya',
        color: const Color(0xFFEBFBEE),
        iconColor: AppTheme.softGreen,
        onTap: () => widget.onNavigate(2), // Specialists tab
      ),
      _QuickAction(
        icon: Icons.local_hospital_outlined,
        title: 'Shifoxonalar',
        subtitle: 'Klinikalar',
        color: const Color(0xFFF3F0FF),
        iconColor: Colors.deepPurple,
        onTap: () => widget.onNavigate(3), // Hospitals tab
      ),
      _QuickAction(
        icon: Icons.person_outline_rounded,
        title: 'Mening profilim',
        subtitle: 'Tahrirlash',
        color: const Color(0xFFFFF4E6),
        iconColor: Colors.orange,
        onTap: () => widget.onNavigate(4), // Profile tab
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 1.35,
      ),
      itemCount: actions.length,
      itemBuilder: (_, i) {
        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            onTap: actions[i].onTap,
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.borderLight),
                boxShadow: AppTheme.premiumShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: actions[i].color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      actions[i].icon,
                      color: actions[i].iconColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    actions[i].title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    actions[i].subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecentAnalysisCard() {
    final item = _lastAnalysis!;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tahlil sanasi: ${_formatDate(item.createdAt)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textHint,
                  fontWeight: FontWeight.w600,
                ),
              ),
              RiskBadge(riskLevel: item.riskLevel),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item.symptomText,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.medical_services_outlined,
                  size: 16, color: AppTheme.primaryBlue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Yo\'naltirilgan mutaxassis: ${item.primarySpecialty}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationQuickCard() {
    return AppCard(
      color: Colors.white,
      hasBorder: true,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const MedicationRemindersScreen(autoOpenAddForm: true),
            ),
          );
        },
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.add_alarm_rounded,
                  color: AppTheme.primaryBlue,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dori eslatmasi qo\'shish ⏰',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Qabul qilish vaqtlarini o\'rnatish va eslatmalar olish',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: AppTheme.textHint,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHealthTipCard() {

    return AppCard(
      color: AppTheme.surfaceVariant,
      hasBorder: true,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.lightbulb_outline_rounded,
              color: AppTheme.primaryBlue,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kun maslahati 💡',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Shifokor ko\'rigiga borishdan oldin barcha belgilaringizni va dori vositalaringiz ro\'yxatini tayyorlab oling.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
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

  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year}';
  }
}

class _QuickAction {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color iconColor;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.iconColor,
    required this.onTap,
  });
}

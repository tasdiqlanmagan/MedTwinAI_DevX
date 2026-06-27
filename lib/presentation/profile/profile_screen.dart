// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/patient_profile.dart';
import '../../data/models/user_account.dart';
import '../../data/models/history_item.dart';
import '../../data/models/ai_analysis_result.dart';
import '../../data/models/doctor_visit_record.dart';
import '../../data/local/local_storage_service.dart';
import '../../data/mock/mock_doctor_visits.dart';
import '../widgets/animated_card.dart';
import '../widgets/patient_id_card.dart';
import '../widgets/risk_badge.dart';
import '../widgets/safety_banner.dart';
import '../widgets/app_buttons.dart';
import '../history/history_screen.dart';
import '../widgets/visit_vitals_card.dart';
import '../medications/medication_reminders_screen.dart';


class ProfileScreen extends StatefulWidget {
  final bool isEditing; // Preserved for compatibility

  const ProfileScreen({super.key, this.isEditing = false});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _chronicController = TextEditingController();
  final _medicinesController = TextEditingController();
  final _allergiesController = TextEditingController();

  String _selectedGender = AppConstants.genders.first;
  String _selectedRegion = AppConstants.regions.first;
  bool _isSaving = false;
  bool _isLoading = true;

  // Local modes
  bool _isEditingLocal = false;
  bool _isFirstTime = false;
  PatientProfile? _profile;
  UserAccount? _account;
  bool _isSelf = true;
  List<HistoryItem> _history = [];
  List<DoctorVisitRecord> _doctorVisits = [];

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final profile = await LocalStorageService.instance.getPatientProfile();
    final account = LocalStorageService.instance.getUserAccount();
    final history = await LocalStorageService.instance.getHistory();
    if (mounted) {
      if (profile != null) {
        final patientId = profile.patientId ?? LocalStorageService.instance.getPatientId();
        final visits = patientId != null
            ? MockDoctorVisits.forPatient(patientId)
            : <DoctorVisitRecord>[];
        setState(() {
          _profile = profile;
          _account = account;
          _history = history;
          _doctorVisits = visits;
          _nameController.text = profile.fullName;
          _ageController.text = profile.age.toString();
          _selectedGender = AppConstants.genders.contains(profile.gender)
              ? profile.gender
              : AppConstants.genders.first;
          _selectedRegion = AppConstants.regions.contains(profile.region)
              ? profile.region
              : AppConstants.regions.first;
          _chronicController.text = profile.chronicConditions ?? '';
          _medicinesController.text = profile.currentMedicines ?? '';
          _allergiesController.text = profile.allergies ?? '';
          _isEditingLocal = false;
          _isFirstTime = false;
          _isLoading = false;
        });
      } else {
        setState(() {
          _account = account;
          _isEditingLocal = true;
          _isFirstTime = true;
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _chronicController.dispose();
    _medicinesController.dispose();
    _allergiesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    // Generate patient ID if not yet assigned
    String? patientId = _profile?.patientId ?? LocalStorageService.instance.getPatientId();
    if (patientId == null) {
      patientId = LocalStorageService.instance.generatePatientId();
      await LocalStorageService.instance.savePatientId(patientId);
    }

    final profile = PatientProfile(
      fullName: _nameController.text.trim(),
      age: int.parse(_ageController.text.trim()),
      gender: _selectedGender,
      region: _selectedRegion,
      chronicConditions: _chronicController.text.trim().isEmpty
          ? null
          : _chronicController.text.trim(),
      currentMedicines: _medicinesController.text.trim().isEmpty
          ? null
          : _medicinesController.text.trim(),
      allergies: _allergiesController.text.trim().isEmpty
          ? null
          : _allergiesController.text.trim(),
      patientId: patientId,
    );

    await LocalStorageService.instance.savePatientProfile(profile);

    if (!mounted) return;
    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profil ma\'lumotlari saqlandi ✓'),
        backgroundColor: AppTheme.softGreen,
      ),
    );

    if (_isFirstTime) {
      Navigator.of(context).pushReplacementNamed('/home');
    } else {
      _loadProfileData();
    }
  }

  void _showSafetyInfo() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      backgroundColor: Colors.white,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppTheme.borderLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Row(
                  children: [
                    Icon(Icons.shield_outlined, color: AppTheme.primaryBlue, size: 24),
                    SizedBox(width: 10),
                    Text(
                      'MedTwin AI Xavfsizligi',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
                _bulletPoint(Icons.check_circle_outline_rounded,
                    'Ilova hech qachon sizga yakuniy diagnoz qo\'ymaydi.'),
                const SizedBox(height: 12),
                _bulletPoint(Icons.check_circle_outline_rounded,
                    'Shikoyatlaringizni tartiblab, shifokor qabuliga tayyorlaydi.'),
                const SizedBox(height: 12),
                _bulletPoint(Icons.check_circle_outline_rounded,
                    'Xavfli holat aniqlansa, shoshilinch yordam olishni eslatadi.'),
                const SizedBox(height: 12),
                _bulletPoint(Icons.check_circle_outline_rounded,
                    'Barcha shaxsiy va tibbiy ma\'lumotlaringiz maxfiy saqlanadi.'),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Tushunarli'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _bulletPoint(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppTheme.softGreen),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Tizimdan chiqish'),
        content: const Text('Hisobingizdan chiqmoqchimisiz? Profil ma\'lumotlaringiz o\'chiriladi.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Bekor qilish'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.riskRed),
            child: const Text('Chiqish'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await LocalStorageService.instance.logout();
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/onboarding', (route) => false);
      }
    }
  }

  Future<void> _resetApp() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Tizimni qayta sozlash'),
        content: const Text(
            'Barcha shaxsiy ma\'lumotlar va tahlil tarixi butunlay o\'chiriladi. Davom etasizmi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Bekor qilish'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.riskRed),
            child: const Text('O\'chirish'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await LocalStorageService.instance.clearAll();
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/onboarding', (route) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditingLocal
            ? (_isFirstTime ? 'Profil yaratish' : 'Profilni tahrirlash')
            : 'Mening profilim'),
        leading: _isEditingLocal && !_isFirstTime
            ? BackButton(onPressed: () => setState(() => _isEditingLocal = false))
            : null,
      ),
      body: _isEditingLocal ? _buildForm() : _buildDashboard(),
    );
  }

  Widget _buildDashboard() {
    final initials = _profile?.initials ?? 'MT';
    final patientId = _profile?.patientId ?? LocalStorageService.instance.getPatientId();
    final approvedVisit = _doctorVisits
        .where((v) => v.isApprovedForPatient)
        .isNotEmpty
        ? _doctorVisits.firstWhere((v) => v.isApprovedForPatient)
        : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      children: [
        // ── Patient Header Card ───────────────────────────────────────────
        AnimatedCard(
          index: 0,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppTheme.borderLight),
              boxShadow: AppTheme.premiumShadow,
            ),
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.primaryBlue, AppTheme.primaryBlueLight],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryBlue.withOpacity(0.2),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  _profile?.fullName ?? 'Bemor',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_profile?.age} yosh • ${_profile?.gender}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.location_on_outlined,
                        size: 14, color: AppTheme.primaryBlue),
                    const SizedBox(width: 4),
                    Text(
                      _profile?.region ?? 'Hudud',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (_account != null)
                  _account!.isDemo
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.softGreenBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'Demo rejim',
                            style: TextStyle(
                              color: AppTheme.softGreen,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _account!.phoneOrEmail.contains('@')
                                  ? Icons.alternate_email_rounded
                                  : Icons.phone_android_rounded,
                              size: 14,
                              color: AppTheme.textHint,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _account!.phoneOrEmail,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppTheme.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => setState(() => _isEditingLocal = true),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Profilni tahrirlash'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // ── Patient ID Card ───────────────────────────────────────────────
        if (patientId != null) ...[  
          AnimatedCard(
            index: 1,
            child: PatientIdCard(patientId: patientId),
          ),
          const SizedBox(height: 20),
        ],

        // ── Doctor-Approved Results ───────────────────────────────────────
        AnimatedCard(
          index: 2,
          child: _buildApprovedResultsCard(approvedVisit),
        ),
        const SizedBox(height: 20),

        // ── All Doctor Visits Timeline ──────────────────────────────────────
        if (_doctorVisits.isNotEmpty) ...[  
          AnimatedCard(
            index: 3,
            child: _buildVisitsTimelineCard(),
          ),
          const SizedBox(height: 20),
        ],
        // ── Oldingi Tahlillar (History) ───────────────────────────────────
        AnimatedCard(
          index: 3,
          child: _buildHistoryCard(),
        ),
        const SizedBox(height: 20),

        // ── Medical Details Card ──────────────────────────────────────────
        AnimatedCard(
          index: 4,
          child: _buildMedicalDetailsCard(),
        ),
        const SizedBox(height: 20),

        // ── Settings Card ─────────────────────────────────────────────────
        AnimatedCard(
          index: 5,
          child: _buildSettingsCard(),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  // ── Doctor-Approved Results Card ───────────────────────────────────────────

  // ── Doctor-Approved Results Card (uses VisitVitalsCard) ───────────────────

  Widget _buildApprovedResultsCard(DoctorVisitRecord? approvedVisit) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: AppTheme.premiumShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.softGreenBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.verified_outlined,
                    size: 18, color: AppTheme.softGreen),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Shifokor tomonidan tasdiqlangan natijalar',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (approvedVisit == null)
            // No approved visit → VisitVitalsCard handles the pending state
            const _PendingVisitPlaceholder()
          else
            // Approved → VisitVitalsCard in full mode (all patient-safe vitals)
            VisitVitalsCard(visit: approvedVisit, compact: false),
        ],
      ),
    );
  }

  // ── Visits Timeline Card ───────────────────────────────────────────────────

  Widget _buildVisitsTimelineCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: AppTheme.premiumShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.accentBlue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.calendar_month_outlined,
                    size: 18, color: AppTheme.primaryBlue),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Shifokor ko\'riklari',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ..._doctorVisits.asMap().entries.map((entry) {
            final i = entry.key;
            final visit = entry.value;
            final isLast = i == _doctorVisits.length - 1;
            return _visitTimelineItem(visit, isLast);
          }),
        ],
      ),
    );
  }

  Widget _visitTimelineItem(DoctorVisitRecord visit, bool isLast) {
    final isApproved = visit.isApprovedForPatient;
    final Color lineColor =
        isApproved ? AppTheme.softGreen : AppTheme.textHint;
    final Color dotColor =
        isApproved ? AppTheme.softGreen : AppTheme.textHint;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline line + dot
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                        color: dotColor.withOpacity(0.3),
                        blurRadius: 4)
                  ],
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    color: lineColor.withOpacity(0.25),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          // Visit card
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color:
                      isApproved ? AppTheme.softGreenBg : AppTheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isApproved
                        ? AppTheme.softGreen.withOpacity(0.2)
                        : AppTheme.borderLight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${visit.doctorName}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: isApproved
                                ? AppTheme.softGreen.withOpacity(0.15)
                                : AppTheme.textHint.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            isApproved ? 'Tasdiqlangan ✓' : 'Ko\'rib chiqilmoqda',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: isApproved
                                  ? AppTheme.softGreen
                                  : AppTheme.textHint,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${visit.clinicName}  ·  ${_formatDate(visit.visitDate)}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textHint,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (isApproved && visit.doctorApprovedSummary != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        visit.doctorApprovedSummary!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ] else if (!isApproved) ...[
                      const SizedBox(height: 6),
                      const Text(
                        'Ko\'rik natijalari shifokor tomonidan ko\'rib chiqilmoqda.',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppTheme.textHint,
                          fontStyle: FontStyle.italic,
                          height: 1.4,
                        ),
                      ),
                    ],
                    // Patient-visible vitals row (compact)
                    if (isApproved) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (visit.bloodPressure != null)
                            _miniVital('❤️', visit.bloodPressure!),
                          if (visit.pulse != null)
                            _miniVital('💓', '${visit.pulse} bpm'),
                          if (visit.glucose != null)
                            _miniVital('💧', '${visit.glucose} mmol/L'),
                          if (visit.spo2 != null)
                            _miniVital('🌬️', '${visit.spo2}%'),
                          if (visit.temperature != null)
                            _miniVital('🌡️', '${visit.temperature}°C'),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniVital(String emoji, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Text(
        '$emoji $value',
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: AppTheme.textPrimary,
        ),
      ),
    );
  }

  // ── History Card ────────────────────────────────────────────────────────────

  Widget _buildHistoryCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: AppTheme.premiumShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.accentBlue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.history_rounded,
                    size: 18, color: AppTheme.primaryBlue),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Oldingi tahlillar',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => const HistoryScreen()),
                ),
                child: const Text(
                  'Hammasi',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.primaryBlue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_history.isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.surfaceVariant,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Icon(Icons.chat_bubble_outline_rounded,
                      size: 18, color: AppTheme.textHint),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Hali tahlil qilinmagan. Chat orqali birinchi shikoyatingizni yuboring.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.textHint,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            ..._history.take(3).map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceVariant,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _riskColor(item.riskLevel),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.summary.length > 60
                                    ? '${item.summary.substring(0, 60)}...'
                                    : item.summary,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _formatDate(item.createdAt),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.textHint,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios_rounded,
                            size: 12, color: AppTheme.textHint),
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }

  Color _riskColor(RiskLevel riskLevel) {
    switch (riskLevel) {
      case RiskLevel.red:
        return AppTheme.riskRed;
      case RiskLevel.yellow:
        return AppTheme.riskYellow;
      case RiskLevel.green:
        return AppTheme.riskGreen;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  Widget _buildMedicalDetailsCard() {

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: AppTheme.premiumShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tibbiy ma\'lumotlar',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _medicalItemRow(
            Icons.monitor_heart_outlined,
            'Surunkali kasalliklar',
            _profile?.chronicConditions ?? 'Kiritilmagan',
            Colors.redAccent,
          ),
          const SizedBox(height: 14),
          _medicalItemRow(
            Icons.medication_outlined,
            'Qabul qilayotgan dorilar',
            _profile?.currentMedicines ?? 'Kiritilmagan',
            Colors.orange,
          ),
          const SizedBox(height: 14),
          _medicalItemRow(
            Icons.warning_amber_outlined,
            'Allergiyalar',
            _profile?.allergies ?? 'Kiritilmagan',
            Colors.amber,
          ),
        ],
      ),
    );
  }

  Widget _medicalItemRow(IconData icon, String label, String value, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textHint,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: AppTheme.premiumShadow,
      ),
      child: Column(
        children: [
          _settingsTile(
            icon: Icons.history_rounded,
            title: 'Tahlillar tarixi',
            iconColor: AppTheme.primaryBlue,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HistoryScreen()),
              );
            },
          ),
          const Divider(height: 1, indent: 20, endIndent: 20),
          _settingsTile(
            icon: Icons.add_alarm_rounded,
            title: 'Dori eslatmalari',
            iconColor: Colors.orange,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MedicationRemindersScreen()),
              );
            },
          ),
          const Divider(height: 1, indent: 20, endIndent: 20),

          _settingsTile(
            icon: Icons.shield_outlined,
            title: 'Ilova xavfsizligi',
            iconColor: AppTheme.softGreen,
            onTap: _showSafetyInfo,
          ),
          const Divider(height: 1, indent: 20, endIndent: 20),
          _settingsTile(
            icon: Icons.info_outline_rounded,
            title: 'MedTwin AI haqida',
            iconColor: Colors.deepPurple,
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'MedTwin AI',
                applicationVersion: AppConstants.appVersion,
                applicationIcon: const Icon(Icons.medical_services_rounded,
                    color: AppTheme.primaryBlue, size: 36),
                children: const [
                  Text(
                    'MedTwin AI — bu shaxsiy mobil tibbiy yordamchi ilovadir. U bemorlar shikoyatini AI yordamida saralaydi, xavf darajasini tahlil qiladi va mos tibbiy mutaxassislarni tavsiya qiladi.',
                  ),
                ],
              );
            },
          ),
          const Divider(height: 1, indent: 20, endIndent: 20),
          _settingsTile(
            icon: Icons.logout_rounded,
            title: 'Tizimdan chiqish',
            iconColor: AppTheme.riskYellow,
            onTap: _logout,
          ),
          const Divider(height: 1, indent: 20, endIndent: 20),
          _settingsTile(
            icon: Icons.delete_forever_outlined,
            title: 'Tizimni qayta sozlash',
            iconColor: AppTheme.riskRed,
            onTap: _resetApp,
          ),
        ],
      ),
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required String title,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: iconColor),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppTheme.textPrimary,
        ),
      ),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
      onTap: onTap,
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Styled gradient Header
          _buildFormHeader(),
          const SizedBox(height: 24),
          // Usage selector row
          _buildUsageSelector(),
          const SizedBox(height: 24),
          // Basic fields card
          _buildFormSection('Asosiy ma\'lumotlar', [
            _buildLabel('To‘liq ism-familiya'),
            const SizedBox(height: 6),
            _buildTextField(
              id: 'field_full_name',
              controller: _nameController,
              label: '',
              icon: Icons.person_outline_rounded,
              hint: 'Ism-familiyangizni kiriting',
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Ismingizni kiriting' : null,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Yosh'),
                      const SizedBox(height: 6),
                      _buildTextField(
                        id: 'field_age',
                        controller: _ageController,
                        label: '',
                        icon: Icons.cake_outlined,
                        hint: 'Masalan: 35',
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          final age = int.tryParse(v ?? '');
                          if (age == null || age < 1 || age > 120) {
                            return 'To\'g\'ri yosh kiriting (1-120)';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Jinsi'),
                      const SizedBox(height: 6),
                      _buildDropdown<String>(
                        id: 'field_gender',
                        label: '',
                        icon: Icons.wc_outlined,
                        value: _selectedGender,
                        items: AppConstants.genders,
                        onChanged: (v) => setState(() => _selectedGender = v!),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _buildLabel('Viloyat / Shahar'),
            const SizedBox(height: 6),
            _buildDropdown<String>(
              id: 'field_region',
              label: '',
              icon: Icons.location_city_outlined,
              value: _selectedRegion,
              items: AppConstants.regions,
              onChanged: (v) => setState(() => _selectedRegion = v!),
            ),
          ]),
          const SizedBox(height: 20),
          // Optional medical fields card
          _buildFormSection('Tibbiy ma\'lumotlar — ixtiyoriy', [
            const Text(
              'Bilmasangiz yoki mavjud bo‘lmasa, bo‘sh qoldirishingiz mumkin.',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textHint,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 14),
            _buildLabel('Surunkali kasalliklar', isOptional: true),
            const SizedBox(height: 6),
            _buildTextField(
              id: 'field_chronic',
              controller: _chronicController,
              label: '',
              icon: Icons.monitor_heart_outlined,
              hint: 'Masalan: qon bosimi, diabet, astma yoki yo‘q',
              maxLines: 2,
            ),
            const SizedBox(height: 14),
            _buildLabel('Qabul qilayotgan dorilar', isOptional: true),
            const SizedBox(height: 6),
            _buildTextField(
              id: 'field_medicines',
              controller: _medicinesController,
              label: '',
              icon: Icons.medication_outlined,
              hint: 'Masalan: Enalapril, Metformin yoki yo‘q',
              maxLines: 2,
            ),
            const SizedBox(height: 14),
            _buildLabel('Allergiyalar', isOptional: true),
            const SizedBox(height: 6),
            _buildTextField(
              id: 'field_allergies',
              controller: _allergiesController,
              label: '',
              icon: Icons.warning_amber_rounded,
              hint: 'Masalan: penitsillin, chang, ovqat yoki yo‘q',
              maxLines: 2,
            ),
          ]),
          const SizedBox(height: 20),
          // Safety Banner Card
          const SafetyBanner(
            text: 'MedTwin AI tashxis qo‘ymaydi. Yakuniy tashxis va davolash qarorini faqat shifokor qabul qiladi.',
            compact: false,
          ),
          const SizedBox(height: 20),
          // Redesigned Save button
          SizedBox(
            width: double.infinity,
            child: AppPrimaryButton(
              label: _isFirstTime ? 'Saqlash va davom etish' : 'Saqlash',
              isLoading: _isSaving,
              onPressed: _save,
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildFormHeader() {
    final titleText = _isFirstTime ? 'Profil yaratish' : 'Profilni tahrirlash';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE8F0FE), Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: AppTheme.premiumShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primaryBlue, AppTheme.primaryBlueLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.assignment_ind_outlined,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titleText,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Ma’lumotlaringiz AI yordamchiga sizni yaxshiroq yo‘naltirishga yordam beradi',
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

  Widget _buildUsageSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Kim uchun foydalanilyapti?',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildSelectableModeCard(
                label: 'O‘zim uchun',
                icon: Icons.person_rounded,
                selected: _isSelf,
                onTap: () => setState(() => _isSelf = true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSelectableModeCard(
                label: 'Yaqinim uchun',
                icon: Icons.people_outline_rounded,
                selected: !_isSelf,
                onTap: () => setState(() => _isSelf = false),
              ),
            ),
          ],
        ),
        if (!_isSelf) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppTheme.accentBlue.withOpacity(0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.2)),
            ),
            child: Row(
              children: const [
                Icon(Icons.info_outline_rounded, size: 18, color: AppTheme.primaryBlue),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Yaqiningizning holatini yozishingiz mumkin. Tibbiy ko‘rsatkichlar majburiy emas.',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryBlue,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSelectableModeCard({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryBlue : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppTheme.primaryBlue : AppTheme.borderLight,
            width: 1.5,
          ),
          boxShadow: selected ? AppTheme.activeShadow : AppTheme.premiumShadow,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: selected ? Colors.white : AppTheme.primaryBlue,
              size: 24,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text, {bool isOptional = false}) {
    return Row(
      children: [
        Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
          ),
        ),
        if (isOptional) ...[
          const SizedBox(width: 6),
          const Text(
            '(ixtiyoriy)',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppTheme.textHint,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFormSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: AppTheme.textHint,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.borderLight),
            boxShadow: AppTheme.premiumShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String id,
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      key: Key(id),
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppTheme.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hint,
        labelText: label.isEmpty ? null : label,
        prefixIcon: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppTheme.accentBlue,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 16, color: AppTheme.primaryBlue),
          ),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppTheme.borderLight, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppTheme.borderLight, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppTheme.primaryBlue, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppTheme.riskRed, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppTheme.riskRed, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildDropdown<T>({
    required String id,
    required String label,
    required IconData icon,
    required T value,
    required List<T> items,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      key: Key(id),
      value: value,
      onChanged: onChanged,
      isExpanded: true,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppTheme.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label.isEmpty ? null : label,
        prefixIcon: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppTheme.accentBlue,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 16, color: AppTheme.primaryBlue),
          ),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppTheme.borderLight, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppTheme.borderLight, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppTheme.primaryBlue, width: 1.5),
        ),
      ),
      items: items
          .map(
            (item) => DropdownMenuItem<T>(
              value: item,
              child: Text(
                item.toString(),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(),
    );
  }
}

// ── _PendingVisitPlaceholder ───────────────────────────────────────────────
/// Shown when no doctor-approved visit exists yet.
class _PendingVisitPlaceholder extends StatelessWidget {
  const _PendingVisitPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.accentBlue,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        children: [
          Icon(Icons.hourglass_empty_rounded,
              size: 18, color: AppTheme.primaryBlue),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hozircha shifokor tomonidan tasdiqlangan ko\'rik mavjud emas.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.primaryBlue,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'AI tahlili shifokorga yordamchi ma\'lumot sifatida beriladi. '
                  'Bemor ilovasida faqat shifokor tasdiqlagan ma\'lumotlar ko\'rsatiladi.',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.primaryBlue,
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
}

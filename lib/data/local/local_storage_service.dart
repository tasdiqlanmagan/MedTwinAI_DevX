// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/patient_profile.dart';
import '../models/history_item.dart';
import '../models/user_account.dart';
import '../models/ai_analysis_result.dart';
import '../models/doctor_visit_record.dart';
import '../models/medication_reminder.dart';
import '../../core/constants/app_constants.dart';


class LocalStorageService {
  static LocalStorageService? _instance;
  late SharedPreferences _prefs;

  LocalStorageService._();

  static LocalStorageService get instance {
    _instance ??= LocalStorageService._();
    return _instance!;
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ── Keys ───────────────────────────────────────────────────────────────────
  static const String keyUserAccount = 'user_account_data';
  static const String keyIsLoggedIn = 'auth_is_logged_in';
  static const String keyIsDemoMode = 'auth_is_demo_mode';

  // ── Onboarding ─────────────────────────────────────────────────────────────

  Future<bool> isOnboardingDone() async {
    return _prefs.getBool(AppConstants.keyOnboardingDone) ?? false;
  }

  Future<void> setOnboardingDone() async {
    await _prefs.setBool(AppConstants.keyOnboardingDone, true);
  }

  // ── Authentication State ───────────────────────────────────────────────────

  bool isLoggedIn() {
    return _prefs.getBool(keyIsLoggedIn) ?? false;
  }

  bool isDemoMode() {
    return _prefs.getBool(keyIsDemoMode) ?? false;
  }

  Future<void> saveLoginState(bool loggedIn, {bool isDemo = false}) async {
    await _prefs.setBool(keyIsLoggedIn, loggedIn);
    await _prefs.setBool(keyIsDemoMode, isDemo);
  }

  Future<void> saveUserAccount(UserAccount account) async {
    await _prefs.setString(keyUserAccount, account.toJsonString());
  }

  UserAccount? getUserAccount() {
    final json = _prefs.getString(keyUserAccount);
    if (json == null) return null;
    try {
      return UserAccount.fromJsonString(json);
    } catch (_) {
      return null;
    }
  }

  Future<void> logout() async {
    await _prefs.remove(keyIsLoggedIn);
    await _prefs.remove(keyIsDemoMode);
    await _prefs.remove(keyUserAccount);
    await _prefs.remove(AppConstants.keyPatientProfile);
    // Note: We keep the history logs and onboarding done flags so they don't see onboarding again
  }

  // ── Patient Profile ────────────────────────────────────────────────────────

  Future<PatientProfile?> getPatientProfile() async {
    final json = _prefs.getString(AppConstants.keyPatientProfile);
    if (json == null) return null;
    try {
      return PatientProfile.fromJsonString(json);
    } catch (_) {
      return null;
    }
  }

  Future<void> savePatientProfile(PatientProfile profile) async {
    await _prefs.setString(
        AppConstants.keyPatientProfile, profile.toJsonString());
  }

  Future<void> clearPatientProfile() async {
    await _prefs.remove(AppConstants.keyPatientProfile);
  }

  // ── History ────────────────────────────────────────────────────────────────

  Future<List<HistoryItem>> getHistory() async {
    final jsonString = _prefs.getString(AppConstants.keyHistoryList);
    if (jsonString == null) return [];
    try {
      final List<dynamic> list =
          jsonDecode(jsonString) as List<dynamic>;
      return list
          .map((e) => HistoryItem.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (_) {
      return [];
    }
  }

  Future<void> saveHistoryItem(HistoryItem item) async {
    final existing = await getHistory();
    existing.insert(0, item);
    final trimmed = existing.take(50).toList();
    final jsonString =
        jsonEncode(trimmed.map((e) => e.toJson()).toList());
    await _prefs.setString(AppConstants.keyHistoryList, jsonString);
  }

  Future<void> clearHistory() async {
    await _prefs.remove(AppConstants.keyHistoryList);
  }

  Future<void> clearAll() async {
    await _prefs.clear();
  }

  // ── Patient ID ─────────────────────────────────────────────────────────────

  /// Generates a unique Patient ID in the format MT-YYYY-XXXXXX.
  String generatePatientId() {
    final year = DateTime.now().year;
    final rng = Random.secure();
    final number = rng.nextInt(900000) + 100000; // 6-digit number
    return 'MT-$year-$number';
  }

  Future<void> savePatientId(String id) async {
    await _prefs.setString(AppConstants.keyPatientId, id);
  }

  String? getPatientId() {
    return _prefs.getString(AppConstants.keyPatientId);
  }

  // ── Latest Analysis ────────────────────────────────────────────────────────

  Future<void> saveLatestAnalysis(AiAnalysisResult result) async {
    await _prefs.setString(AppConstants.keyLatestAnalysis, result.toJsonString());
  }

  AiAnalysisResult? getLatestAnalysis() {
    final json = _prefs.getString(AppConstants.keyLatestAnalysis);
    if (json == null) return null;
    try {
      return AiAnalysisResult.fromJsonString(json);
    } catch (_) {
      return null;
    }
  }

  // ── Doctor Visit Records ───────────────────────────────────────────────────

  Future<void> saveDoctorVisits(List<DoctorVisitRecord> visits) async {
    final jsonList = visits.map((v) => v.toJson()).toList();
    await _prefs.setString(AppConstants.keyDoctorVisits, jsonEncode(jsonList));
  }

  Future<List<DoctorVisitRecord>> getDoctorVisits() async {
    final json = _prefs.getString(AppConstants.keyDoctorVisits);
    if (json == null) return [];
    try {
      final list = jsonDecode(json) as List<dynamic>;
      return list
          .map((e) => DoctorVisitRecord.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.visitDate.compareTo(a.visitDate));
    } catch (_) {
      return [];
    }
  }

  DoctorVisitRecord? getLatestApprovedVisit(List<DoctorVisitRecord> visits) {
    try {
      return visits.firstWhere((v) => v.isApprovedForPatient);
    } catch (_) {
      return null;
    }
  }

  // ── Medication Reminders ───────────────────────────────────────────────────
  static const String keyMedicationReminders = 'medication_reminders_list';

  Future<List<MedicationReminder>> getMedicationReminders() async {
    final jsonString = _prefs.getString(keyMedicationReminders);
    if (jsonString == null) return [];
    try {
      final List<dynamic> list = jsonDecode(jsonString) as List<dynamic>;
      return list
          .map((e) => MedicationReminder.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (_) {
      return [];
    }
  }

  Future<void> saveMedicationReminders(List<MedicationReminder> reminders) async {
    final jsonString = jsonEncode(reminders.map((e) => e.toJson()).toList());
    await _prefs.setString(keyMedicationReminders, jsonString);
  }

  Future<void> addMedicationReminder(MedicationReminder reminder) async {
    final existing = await getMedicationReminders();
    existing.add(reminder);
    await saveMedicationReminders(existing);
  }

  Future<void> updateMedicationReminder(MedicationReminder reminder) async {
    final existing = await getMedicationReminders();
    final index = existing.indexWhere((r) => r.id == reminder.id);
    if (index != -1) {
      existing[index] = reminder;
      await saveMedicationReminders(existing);
    }
  }

  Future<void> deleteMedicationReminder(String id) async {
    final existing = await getMedicationReminders();
    existing.removeWhere((r) => r.id == id);
    await saveMedicationReminders(existing);
  }
}


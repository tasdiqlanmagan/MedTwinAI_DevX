// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data/local/local_storage_service.dart';
import 'services/medication_reminder_service.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize local storage
  await LocalStorageService.instance.init();

  // Initialize medication reminders service
  await MedicationReminderService.instance.init();
  await MedicationReminderService.instance.rescheduleAllActiveReminders();

  runApp(const MedTwinApp());
}

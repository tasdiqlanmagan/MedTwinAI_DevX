// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';

import 'presentation/onboarding/onboarding_screen.dart';
import 'presentation/profile/profile_screen.dart';
import 'presentation/home/home_screen.dart';

class MedTwinApp extends StatelessWidget {
  const MedTwinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MedTwin AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      initialRoute: '/onboarding',
      routes: {
        '/onboarding': (_) => const OnboardingScreen(),
        '/profile': (_) => const ProfileScreen(),
        '/home': (_) => const HomeScreen(),
      },
    );
  }
}

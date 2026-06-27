// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../chat/chat_screen.dart';
import '../specialists/specialists_screen.dart';
import '../hospitals/hospitals_screen.dart';
import '../profile/profile_screen.dart';
import '../widgets/custom_bottom_nav_bar.dart';
import 'home_menu_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeMenuScreen(
        onNavigate: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
      const ChatScreen(),
      const SpecialistsScreen(),
      const HospitalsScreen(),
      const ProfileScreen(),
    ];
  }

  final List<CustomBottomNavBarItem> _navItems = const [
    CustomBottomNavBarItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Bosh sahifa',
    ),
    CustomBottomNavBarItem(
      icon: Icons.chat_bubble_outline_rounded,
      activeIcon: Icons.chat_bubble_rounded,
      label: 'Chat',
    ),
    CustomBottomNavBarItem(
      icon: Icons.people_alt_outlined,
      activeIcon: Icons.people_alt_rounded,
      label: 'Mutaxassislar',
    ),
    CustomBottomNavBarItem(
      icon: Icons.local_hospital_outlined,
      activeIcon: Icons.local_hospital_rounded,
      label: 'Shifoxonalar',
    ),
    CustomBottomNavBarItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Profil',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        color: AppTheme.background, // Matches app background so bar floats perfectly
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: CustomFloatingBottomNavBar(
              currentIndex: _currentIndex,
              items: _navItems,
              onTap: (i) => setState(() => _currentIndex = i),
            ),
          ),
        ),
      ),
    );
  }
}

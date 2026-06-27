// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../data/local/local_storage_service.dart';
import '../../data/models/user_account.dart';
import '../widgets/register_sheet.dart';
import '../widgets/safety_disclaimer.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailPhoneController = TextEditingController();
  final _passwordController = TextEditingController();

  late final AnimationController _logoController;
  late final AnimationController _cardController;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _cardSlide;

  bool _isPasswordVisible = false;
  bool _isLoadingLogin = false;
  bool _isLoadingDemo = false;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _cardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _logoScale = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOutBack),
    );

    _logoFade = CurvedAnimation(parent: _logoController, curve: Curves.easeIn);

    _cardSlide = Tween<double>(begin: 400.0, end: 0.0).animate(
      CurvedAnimation(parent: _cardController, curve: Curves.easeOutCubic),
    );

    _logoController.forward();
    Future.delayed(const Duration(milliseconds: 200), () => _cardController.forward());

    _checkExistingLogin();
  }

  Future<void> _checkExistingLogin() async {
    await Future.delayed(Duration.zero);
    final isAuth = LocalStorageService.instance.isLoggedIn();
    final isDemo = LocalStorageService.instance.isDemoMode();

    if (isAuth || isDemo) {
      final profile = await LocalStorageService.instance.getPatientProfile();
      if (!mounted) return;
      if (profile != null) {
        Navigator.of(context).pushReplacementNamed('/home');
      } else {
        Navigator.of(context).pushReplacementNamed('/profile');
      }
    }
  }

  @override
  void dispose() {
    _emailPhoneController.dispose();
    _passwordController.dispose();
    _logoController.dispose();
    _cardController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoadingLogin = true);

    // Simulate backend call
    await Future.delayed(const Duration(milliseconds: 1200));

    final account = UserAccount(
      fullName: 'Demo Foydalanuvchi',
      phoneOrEmail: _emailPhoneController.text.trim(),
      isDemo: false,
      createdAt: DateTime.now(),
    );

    await LocalStorageService.instance.saveUserAccount(account);
    await LocalStorageService.instance.saveLoginState(true, isDemo: false);

    if (mounted) {
      setState(() => _isLoadingLogin = false);
      _proceedFlow();
    }
  }

  Future<void> _handleDemo() async {
    setState(() => _isLoadingDemo = true);

    await Future.delayed(const Duration(milliseconds: 800));

    final account = UserAccount(
      fullName: 'Mehmon Foydalanuvchi',
      phoneOrEmail: 'demo_mode',
      isDemo: true,
      createdAt: DateTime.now(),
    );

    await LocalStorageService.instance.saveUserAccount(account);
    await LocalStorageService.instance.saveLoginState(true, isDemo: true);

    if (mounted) {
      setState(() => _isLoadingDemo = false);
      _proceedFlow();
    }
  }

  Future<void> _proceedFlow() async {
    final profile = await LocalStorageService.instance.getPatientProfile();
    if (!mounted) return;
    if (profile != null) {
      Navigator.of(context).pushReplacementNamed('/home');
    } else {
      Navigator.of(context).pushReplacementNamed('/profile');
    }
  }

  void _openRegister() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => RegisterSheet(
        onRegisterSuccess: (account) {
          _proceedFlow();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8F0FE), Color(0xFFF7F9FC)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Spacer(flex: 1),
                        // Logo section
                        ScaleTransition(
                          scale: _logoScale,
                          child: FadeTransition(
                            opacity: _logoFade,
                            child: _buildLogoSection(),
                          ),
                        ),
                        const Spacer(flex: 1),
                        // Animated Login Card
                        AnimatedBuilder(
                          animation: _cardController,
                          builder: (context, child) {
                            return Transform.translate(
                              offset: Offset(0, _cardSlide.value),
                              child: child,
                            );
                          },
                          child: _buildLoginCard(),
                        ),
                        // Safety disclaimer card at bottom
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          child: SafetyDisclaimer(
                            text: AppConstants.mainDisclaimer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildLogoSection() {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.primaryBlue, AppTheme.primaryBlueLight],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryBlue.withOpacity(0.2),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Center(
            child: Icon(
              Icons.medical_services_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'MedTwin AI',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 28,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Text(
            AppConstants.welcomeSubtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: AppTheme.premiumShadow,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Xush kelibsiz',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Davom etish uchun ma’lumotlaringizni kiriting yoki demo rejimda boshlang.',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            // Phone or Email Field
            TextFormField(
              controller: _emailPhoneController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Telefon raqam yoki email',
                prefixIcon: Icon(Icons.alternate_email_rounded, color: AppTheme.primaryBlue),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Telefon yoki email kiriting'
                  : null,
            ),
            const SizedBox(height: 14),
            // Password Field
            TextFormField(
              controller: _passwordController,
              obscureText: !_isPasswordVisible,
              decoration: InputDecoration(
                labelText: 'Parol',
                prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppTheme.primaryBlue),
                suffixIcon: IconButton(
                  icon: Icon(
                    _isPasswordVisible
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: AppTheme.textHint,
                  ),
                  onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                ),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Parol kiriting';
                if (v.length < 6) return 'Parol kamida 6 ta belgidan iborat bo‘lsin';
                return null;
              },
            ),
            const SizedBox(height: 24),
            // Login button
            ElevatedButton(
              onPressed: _isLoadingLogin || _isLoadingDemo ? null : _handleLogin,
              child: _isLoadingLogin
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : const Text('Kirish'),
            ),
            const SizedBox(height: 14),
            // Register & Demo actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isLoadingLogin || _isLoadingDemo ? null : _openRegister,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('Ro‘yxatdan o‘tish'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isLoadingLogin || _isLoadingDemo ? null : _handleDemo,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      side: const BorderSide(color: AppTheme.softGreen, width: 1.5),
                      foregroundColor: AppTheme.softGreen,
                    ),
                    child: _isLoadingDemo
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: AppTheme.softGreen,
                              strokeWidth: 2.0,
                            ),
                          )
                        : const Text('Demo rejim'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

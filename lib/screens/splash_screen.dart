import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../providers/app_provider.dart';
import 'onboarding_screen.dart';
import 'main_screen.dart';
import 'admin/admin_dashboard.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _logoController;
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;

  @override
  void initState() {
    super.initState();
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _logoScale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOutBack),
    );
    _logoOpacity = Tween<double>(begin: 0, end: 1).animate(_logoController);
    _logoController.forward();
    _navigate();
  }

  Future<void> _navigate() async {
    final provider = Provider.of<AppProvider>(context, listen: false);

    int timeout = 0;
    while (!provider.isInitialized && timeout < 50) {
      await Future.delayed(const Duration(milliseconds: 100));
      timeout++;
    }

    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    if (provider.initializationError != null &&
        provider.initializationError!.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to fully connect to backend. Check Firebase setup and internet.',
          ),
        ),
      );
    }

    final Widget destination;
    if (provider.isLoggedIn) {
      destination = provider.isAdmin
          ? const AdminDashboard()
          : const MainScreen();
    } else {
      destination = const OnboardingScreen();
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => destination),
    );
  }

  @override
  void dispose() {
    _logoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          const Spacer(flex: 2),
          FadeTransition(
            opacity: _logoOpacity,
            child: ScaleTransition(
              scale: _logoScale,
              child: Image.asset(
                'assets/Logo/Logo.png',
                width: 120,
                height: 120,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.storefront_rounded,
                  size: 80,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          const Spacer(flex: 3),
          const Padding(
            padding: EdgeInsets.fromLTRB(48, 0, 48, 48),
            child: LinearProgressIndicator(
              backgroundColor: AppColors.surfaceGrey,
              valueColor: AlwaysStoppedAnimation(AppColors.primary),
              minHeight: 4,
              borderRadius: BorderRadius.all(Radius.circular(4)),
            ),
          ),
        ],
      ),
    );
  }
}

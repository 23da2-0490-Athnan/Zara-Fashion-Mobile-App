import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../widgets/gold_button.dart';
import 'auth/sign_in_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingPage> _pages = [
    OnboardingPage(
      imagePath: 'assets/onboarding/onboarding_1.png',
      title: 'Welcome to ZARA',
      subtitle:
          'Your one-stop destination for effortless and enjoyable shopping',
    ),
    OnboardingPage(
      imagePath: 'assets/onboarding/onboarding_2.png',
      title: 'Shop Everything You Love',
      subtitle:
          'Discover top-quality products at the best prices with a seamless experience',
    ),
    OnboardingPage(
      imagePath: 'assets/onboarding/onboarding_3.png',
      title: 'Fast & Reliable Delivery',
      subtitle:
          'Get your favorite items delivered to your doorstep, anytime, anywhere',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _goToSignIn();
    }
  }

  void _goToSignIn() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const SignInScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _goToSignIn,
                child: Text(
                  'Skip',
                  style: AppTextStyles.body(color: AppColors.textMuted),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemCount: _pages.length,
                itemBuilder: (_, i) => _OnboardingPageView(page: _pages[i]),
              ),
            ),
            SmoothPageIndicator(
              controller: _pageController,
              count: _pages.length,
              effect: const ExpandingDotsEffect(
                activeDotColor: AppColors.primary,
                dotColor: AppColors.border,
                dotHeight: 8,
                dotWidth: 8,
                spacing: 6,
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: GoldButton(
                label: _currentPage == _pages.length - 1 ? 'Get Started' : 'Next',
                onPressed: _nextPage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPageView extends StatelessWidget {
  final OnboardingPage page;

  const _OnboardingPageView({required this.page});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: page.imagePath.isNotEmpty
                  ? Image.asset(page.imagePath, fit: BoxFit.contain)
                  : Icon(
                      Icons.shopping_bag_outlined,
                      size: 120,
                      color: AppColors.primary.withValues(alpha: 0.3),
                    ),
            ),
          ),
          Text(
            page.title,
            style: AppTextStyles.heading1(color: AppColors.textDark),
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
          const SizedBox(height: 12),
          Text(
            page.subtitle,
            style: AppTextStyles.body(color: AppColors.textMuted),
            textAlign: TextAlign.center,
            maxLines: 3,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class OnboardingPage {
  final String imagePath;
  final String title;
  final String subtitle;

  OnboardingPage({
    required this.imagePath,
    required this.title,
    required this.subtitle,
  });
}

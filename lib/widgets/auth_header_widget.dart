import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../utils/theme.dart';

class AuthHeaderWidget extends StatelessWidget {
  final String? title;
  final String? subtitle;

  const AuthHeaderWidget({super.key, this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 260,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
      ),
      child: Stack(
        children: [
          Positioned(
            bottom: -40,
            left: -20,
            child: CustomPaint(
              size: const Size(200, 120),
              painter: _CurvePainter(),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Image.asset(
                    'assets/Logo/Logo.png',
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Text(
                      'Z',
                      style: AppTextStyles.heading1(color: AppColors.primary),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  AppConstants.appName,
                  style: AppTextStyles.heading2(color: AppColors.white),
                ),
                if (title != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    title!,
                    style: AppTextStyles.caption(color: AppColors.surfaceBlue),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CurvePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primaryLight.withValues(alpha: 0.4)
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, size.height)
      ..quadraticBezierTo(size.width * 0.5, 0, size.width, size.height * 0.5)
      ..lineTo(size.width, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/routing/app_shell.dart';
import '../../core/theme/app_colors.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned(
            right: -60,
            bottom: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.successGreen.withValues(alpha: 0.16),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  const SizedBox(
                    width: 96,
                    height: 76,
                    child: CustomPaint(painter: _LendLedgerLogoPainter()),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'LendLedger',
                    style: textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryNavy,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Manage Your Lending Business\nwith Confidence',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyLarge?.copyWith(
                      color: AppColors.primaryText,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 150,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          height: 110,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(55),
                            gradient: LinearGradient(
                              colors: [
                                AppColors.secondaryBlue.withValues(alpha: 0.12),
                                AppColors.successGreen.withValues(alpha: 0.12),
                              ],
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.handshake_rounded,
                          size: 88,
                          color: AppColors.primaryNavy,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _FeatureRow(label: 'Track Loans & Payments'),
                  const SizedBox(height: 14),
                  const _FeatureRow(label: 'Manage Borrowers'),
                  const SizedBox(height: 14),
                  const _FeatureRow(label: 'View Reports'),
                  const Spacer(flex: 2),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => const AppShell()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryNavy,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _GoogleGIcon(),
                          SizedBox(width: 12),
                          Text(
                            'Continue with Google',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Privacy Policy  |  Terms & Conditions',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.primaryNavy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Help & Support',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.primaryNavy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.check_circle_rounded,
          color: AppColors.successGreen,
          size: 24,
        ),
        const SizedBox(width: 14),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.primaryText,
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }
}

class _GoogleGIcon extends StatelessWidget {
  const _GoogleGIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: const Text(
        'G',
        style: TextStyle(
          color: Color(0xFF4285F4),
          fontWeight: FontWeight.w800,
          fontSize: 16,
        ),
      ),
    );
  }
}

class _LendLedgerLogoPainter extends CustomPainter {
  const _LendLedgerLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final barPaint = Paint()..color = AppColors.primaryNavy;
    final w = size.width;
    final h = size.height;

    // Three ascending bars
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.22, h * 0.50, w * 0.12, h * 0.24),
        const Radius.circular(3),
      ),
      barPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.42, h * 0.38, w * 0.12, h * 0.36),
        const Radius.circular(3),
      ),
      barPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.62, h * 0.24, w * 0.12, h * 0.50),
        const Radius.circular(3),
      ),
      barPaint,
    );

    // Upward trend line
    final linePaint = Paint()
      ..color = AppColors.primaryNavy
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(w * 0.18, h * 0.42)
      ..lineTo(w * 0.42, h * 0.22)
      ..lineTo(w * 0.52, h * 0.26)
      ..lineTo(w * 0.76, h * 0.08);
    canvas.drawPath(path, linePaint);

    // Green curved swoosh underneath
    final arcPaint = Paint()
      ..color = AppColors.successGreen
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromLTWH(w * 0.12, h * 0.64, w * 0.76, h * 0.24),
      0.1,
      math.pi - 0.2,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

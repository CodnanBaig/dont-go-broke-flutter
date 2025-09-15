import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class BackgroundGradientWidget extends StatefulWidget {
  const BackgroundGradientWidget({Key? key}) : super(key: key);

  @override
  State<BackgroundGradientWidget> createState() =>
      _BackgroundGradientWidgetState();
}

class _BackgroundGradientWidgetState extends State<BackgroundGradientWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _gradientAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );

    _gradientAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _animationController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _gradientAnimation,
      builder: (context, child) {
        return Container(
          width: 100.w,
          height: 100.h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(
                  AppTheme.lightTheme.colorScheme.secondary,
                  AppTheme.lightTheme.colorScheme.primary,
                  _gradientAnimation.value,
                )!,
                Color.lerp(
                  AppTheme.lightTheme.colorScheme.primary,
                  AppTheme.lightTheme.colorScheme.secondary,
                  _gradientAnimation.value,
                )!,
                AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.8),
              ],
              stops: [
                0.0,
                0.6 + (_gradientAnimation.value * 0.2),
                1.0,
              ],
            ),
          ),
          child: Stack(
            children: [
              // Animated circles for depth
              Positioned(
                top: -10.h,
                right: -15.w,
                child: Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white
                        .withValues(alpha: 0.1 * _gradientAnimation.value),
                  ),
                ),
              ),
              Positioned(
                bottom: -20.h,
                left: -20.w,
                child: Container(
                  width: 60.w,
                  height: 60.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(
                        alpha: 0.05 * (1 - _gradientAnimation.value)),
                  ),
                ),
              ),
              // Subtle pattern overlay
              Positioned.fill(
                child: CustomPaint(
                  painter: PatternPainter(
                    opacity: 0.03 * _gradientAnimation.value,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class PatternPainter extends CustomPainter {
  final double opacity;

  PatternPainter({required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: opacity)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    const spacing = 50.0;

    // Draw diagonal lines pattern
    for (double i = -size.height; i < size.width + size.height; i += spacing) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i + size.height, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is PatternPainter && oldDelegate.opacity != opacity;
  }
}

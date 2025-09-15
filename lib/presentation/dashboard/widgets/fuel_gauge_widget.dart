import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class FuelGaugeWidget extends StatefulWidget {
  final double currentBalance;
  final double totalSalary;
  final int daysRemaining;

  const FuelGaugeWidget({
    Key? key,
    required this.currentBalance,
    required this.totalSalary,
    required this.daysRemaining,
  }) : super(key: key);

  @override
  State<FuelGaugeWidget> createState() => _FuelGaugeWidgetState();
}

class _FuelGaugeWidgetState extends State<FuelGaugeWidget>
    with TickerProviderStateMixin {
  late AnimationController _liquidController;
  late AnimationController _gaugeController;
  late Animation<double> _liquidAnimation;
  late Animation<double> _gaugeAnimation;

  @override
  void initState() {
    super.initState();
    _liquidController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _gaugeController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _liquidAnimation = Tween<double>(
      begin: 0.0,
      end: widget.currentBalance / widget.totalSalary,
    ).animate(CurvedAnimation(
      parent: _liquidController,
      curve: Curves.easeInOut,
    ));

    _gaugeAnimation = Tween<double>(
      begin: 0.0,
      end: widget.currentBalance / widget.totalSalary,
    ).animate(CurvedAnimation(
      parent: _gaugeController,
      curve: Curves.elasticOut,
    ));

    _liquidController.forward();
    _gaugeController.forward();
  }

  @override
  void dispose() {
    _liquidController.dispose();
    _gaugeController.dispose();
    super.dispose();
  }

  Color _getFuelColor(double percentage) {
    if (percentage > 0.5) {
      return AppTheme.lightTheme.colorScheme.secondary;
    } else if (percentage > 0.25) {
      return AppTheme.lightTheme.colorScheme.tertiary;
    } else {
      return AppTheme.lightTheme.colorScheme.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80.w,
      height: 35.h,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          Text(
            'Fuel Level',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 2.h),
          Container(
            width: 60.w,
            height: 25.h,
            child: AnimatedBuilder(
              animation: _liquidAnimation,
              builder: (context, child) {
                final percentage = _liquidAnimation.value;
                return CustomPaint(
                  size: Size(60.w, 25.h),
                  painter: FuelGaugePainter(
                    fuelLevel: percentage,
                    fuelColor: _getFuelColor(percentage),
                    backgroundColor: AppTheme.lightTheme.colorScheme.outline,
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 2.h),
          AnimatedBuilder(
            animation: _gaugeAnimation,
            builder: (context, child) {
              final percentage = (_gaugeAnimation.value * 100).toInt();
              return Text(
                '$percentage%',
                style: AppTheme.lightTheme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: _getFuelColor(_gaugeAnimation.value),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class FuelGaugePainter extends CustomPainter {
  final double fuelLevel;
  final Color fuelColor;
  final Color backgroundColor;

  FuelGaugePainter({
    required this.fuelLevel,
    required this.fuelColor,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..strokeWidth = 2;

    // Draw tank outline
    paint.color = backgroundColor;
    paint.style = PaintingStyle.stroke;
    final tankRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.2, size.height * 0.1, size.width * 0.6,
          size.height * 0.8),
      const Radius.circular(20),
    );
    canvas.drawRRect(tankRect, paint);

    // Draw fuel level
    if (fuelLevel > 0) {
      paint.color = fuelColor;
      paint.style = PaintingStyle.fill;

      final fuelHeight = (size.height * 0.8) * fuelLevel;
      final fuelRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.2 + 2,
          size.height * 0.9 - fuelHeight,
          size.width * 0.6 - 4,
          fuelHeight,
        ),
        const Radius.circular(18),
      );
      canvas.drawRRect(fuelRect, paint);

      // Add liquid wave effect
      paint.color = fuelColor.withValues(alpha: 0.7);
      final wavePath = Path();
      final waveHeight = 8;
      final waveLength = size.width * 0.6 / 4;

      wavePath.moveTo(size.width * 0.2 + 2, size.height * 0.9 - fuelHeight);

      for (double x = 0; x <= size.width * 0.6 - 4; x += 1) {
        final y = size.height * 0.9 -
            fuelHeight +
            math.sin((x / waveLength) * 2 * math.pi) * waveHeight;
        wavePath.lineTo(size.width * 0.2 + 2 + x, y);
      }

      wavePath.lineTo(
          size.width * 0.8 - 2, size.height * 0.9 - fuelHeight + 20);
      wavePath.lineTo(
          size.width * 0.2 + 2, size.height * 0.9 - fuelHeight + 20);
      wavePath.close();

      canvas.drawPath(wavePath, paint);
    }

    // Draw fuel cap
    paint.color = backgroundColor;
    paint.style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.45, size.height * 0.05, size.width * 0.1,
            size.height * 0.08),
        const Radius.circular(5),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

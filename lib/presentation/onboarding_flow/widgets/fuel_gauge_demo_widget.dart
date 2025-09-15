import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class FuelGaugeDemoWidget extends StatefulWidget {
  const FuelGaugeDemoWidget({Key? key}) : super(key: key);

  @override
  State<FuelGaugeDemoWidget> createState() => _FuelGaugeDemoWidgetState();
}

class _FuelGaugeDemoWidgetState extends State<FuelGaugeDemoWidget>
    with TickerProviderStateMixin {
  late AnimationController _fillController;
  late AnimationController _drainController;
  late Animation<double> _fillAnimation;
  late Animation<double> _drainAnimation;

  bool _isAnimating = false;
  double _currentLevel = 0.0;

  @override
  void initState() {
    super.initState();
    _fillController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _drainController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );

    _fillAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fillController, curve: Curves.easeInOut),
    );

    _drainAnimation = Tween<double>(begin: 1.0, end: 0.3).animate(
      CurvedAnimation(parent: _drainController, curve: Curves.easeInOut),
    );

    _fillAnimation.addListener(() {
      setState(() {
        _currentLevel = _fillAnimation.value;
      });
    });

    _drainAnimation.addListener(() {
      setState(() {
        _currentLevel = _drainAnimation.value;
      });
    });

    _startDemo();
  }

  void _startDemo() async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      setState(() => _isAnimating = true);
      await _fillController.forward();
      await Future.delayed(const Duration(seconds: 1));
      await _drainController.forward();
      await Future.delayed(const Duration(seconds: 1));
      _resetDemo();
    }
  }

  void _resetDemo() {
    _fillController.reset();
    _drainController.reset();
    setState(() {
      _currentLevel = 0.0;
      _isAnimating = false;
    });
    Future.delayed(const Duration(seconds: 2), _startDemo);
  }

  @override
  void dispose() {
    _fillController.dispose();
    _drainController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60.w,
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
            'Your Money Tank',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.colorScheme.primary,
            ),
          ),
          SizedBox(height: 2.h),
          Container(
            height: 20.h,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Fuel tank container
                Container(
                  width: 25.w,
                  height: 20.h,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppTheme.lightTheme.colorScheme.outline,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      // Fuel level
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 100),
                        width: double.infinity,
                        height: _currentLevel * 100,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: _currentLevel > 0.6
                                ? [
                                    AppTheme.lightTheme.colorScheme.secondary,
                                    AppTheme.lightTheme.colorScheme.secondary
                                        .withValues(alpha: 0.7),
                                  ]
                                : _currentLevel > 0.3
                                    ? [
                                        AppTheme.warningLight,
                                        AppTheme.warningLight
                                            .withValues(alpha: 0.7),
                                      ]
                                    : [
                                        AppTheme.lightTheme.colorScheme.error,
                                        AppTheme.lightTheme.colorScheme.error
                                            .withValues(alpha: 0.7),
                                      ],
                          ),
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      // Fuel level indicators
                      Positioned.fill(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(4, (index) {
                            return Container(
                              width: double.infinity,
                              height: 1,
                              color: AppTheme.lightTheme.colorScheme.outline
                                  .withValues(alpha: 0.3),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
                // Days remaining display
                Positioned(
                  right: 0,
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${(_currentLevel * 30).toInt()}',
                          style: AppTheme.lightTheme.textTheme.headlineSmall
                              ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppTheme
                                .lightTheme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                        Text(
                          'days left',
                          style:
                              AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                            color: AppTheme
                                .lightTheme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 2.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildActionItem(
                icon: 'add_circle',
                label: 'Salary In',
                color: AppTheme.lightTheme.colorScheme.secondary,
                isActive: _fillController.isAnimating,
              ),
              _buildActionItem(
                icon: 'remove_circle',
                label: 'Expenses',
                color: AppTheme.lightTheme.colorScheme.error,
                isActive: _drainController.isAnimating,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem({
    required String icon,
    required String label,
    required Color color,
    required bool isActive,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: EdgeInsets.all(2.w),
          decoration: BoxDecoration(
            color: isActive ? color.withValues(alpha: 0.2) : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: CustomIconWidget(
            iconName: icon,
            color: color,
            size: 6.w,
          ),
        ),
        SizedBox(height: 0.5.h),
        Text(
          label,
          style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

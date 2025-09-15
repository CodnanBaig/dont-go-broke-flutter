import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ImpactPreviewWidget extends StatelessWidget {
  final double amount;
  final double currentBalance;
  final double averageDailySpend;

  const ImpactPreviewWidget({
    super.key,
    required this.amount,
    required this.currentBalance,
    required this.averageDailySpend,
  });

  int _calculateDaysRemaining() {
    if (averageDailySpend <= 0) return 0;
    final remainingBalance = currentBalance - amount;
    if (remainingBalance <= 0) return 0;
    return (remainingBalance / averageDailySpend).floor();
  }

  int _calculateCurrentDays() {
    if (averageDailySpend <= 0) return 0;
    if (currentBalance <= 0) return 0;
    return (currentBalance / averageDailySpend).floor();
  }

  @override
  Widget build(BuildContext context) {
    if (amount <= 0) return const SizedBox.shrink();

    final currentDays = _calculateCurrentDays();
    final newDays = _calculateDaysRemaining();
    final daysDifference = currentDays - newDays;

    return Container(
      margin: EdgeInsets.symmetric(vertical: 2.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: daysDifference > 7
              ? AppTheme.lightTheme.colorScheme.error.withValues(alpha: 0.3)
              : AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'trending_down',
                color: daysDifference > 7
                    ? AppTheme.lightTheme.colorScheme.error
                    : AppTheme.lightTheme.colorScheme.primary,
                size: 20,
              ),
              SizedBox(width: 2.w),
              Text(
                'Impact Preview',
                style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Current Days Left',
                    style: AppTheme.lightTheme.textTheme.bodySmall,
                  ),
                  Text(
                    '$currentDays days',
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              CustomIconWidget(
                iconName: 'arrow_forward',
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 20,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'After This Expense',
                    style: AppTheme.lightTheme.textTheme.bodySmall,
                  ),
                  Text(
                    '$newDays days',
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: daysDifference > 7
                          ? AppTheme.lightTheme.colorScheme.error
                          : AppTheme.lightTheme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (daysDifference > 0) ...[
            SizedBox(height: 2.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
              decoration: BoxDecoration(
                color: daysDifference > 7
                    ? AppTheme.lightTheme.colorScheme.error
                        .withValues(alpha: 0.1)
                    : AppTheme.lightTheme.colorScheme.primary
                        .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                daysDifference > 7
                    ? '⚠️ This will reduce your runway by $daysDifference days'
                    : 'This will reduce your runway by $daysDifference days',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: daysDifference > 7
                      ? AppTheme.lightTheme.colorScheme.error
                      : AppTheme.lightTheme.colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

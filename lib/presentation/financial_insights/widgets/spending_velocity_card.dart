import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SpendingVelocityCard extends StatelessWidget {
  final double currentBurnRate;
  final double historicalAverage;
  final int daysRemaining;

  const SpendingVelocityCard({
    Key? key,
    required this.currentBurnRate,
    required this.historicalAverage,
    required this.daysRemaining,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double velocityRatio = currentBurnRate / historicalAverage;
    Color alertColor = _getAlertColor(velocityRatio);
    String alertMessage = _getAlertMessage(velocityRatio);

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Spending Velocity',
                style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                decoration: BoxDecoration(
                  color: alertColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomIconWidget(
                      iconName: _getAlertIcon(velocityRatio),
                      color: alertColor,
                      size: 16,
                    ),
                    SizedBox(width: 1.w),
                    Text(
                      alertMessage,
                      style: TextStyle(
                        color: alertColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 10.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  'Current Rate',
                  '₹${currentBurnRate.toStringAsFixed(0)}/day',
                  alertColor,
                  'speed',
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: _buildMetricCard(
                  'Historical Avg',
                  '₹${historicalAverage.toStringAsFixed(0)}/day',
                  Colors.grey[600]!,
                  'history',
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: alertColor.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: alertColor.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Days Remaining at Current Rate',
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '$daysRemaining days',
                      style:
                          AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        color: alertColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 1.h),
                LinearProgressIndicator(
                  value: daysRemaining / 30,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(alertColor),
                  minHeight: 8,
                ),
              ],
            ),
          ),
          SizedBox(height: 2.h),
          _buildVelocityComparison(velocityRatio, alertColor),
        ],
      ),
    );
  }

  Widget _buildMetricCard(
      String title, String value, Color color, String iconName) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: iconName,
                color: color,
                size: 16,
              ),
              SizedBox(width: 2.w),
              Text(
                title,
                style: TextStyle(
                  fontSize: 10.sp,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVelocityComparison(double ratio, Color color) {
    String comparisonText;
    String recommendation;

    if (ratio > 1.3) {
      comparisonText = '${((ratio - 1) * 100).toInt()}% higher than usual';
      recommendation = 'Consider reducing discretionary spending';
    } else if (ratio < 0.7) {
      comparisonText = '${((1 - ratio) * 100).toInt()}% lower than usual';
      recommendation = 'Great job managing your expenses!';
    } else {
      comparisonText = 'Within normal spending range';
      recommendation = 'Maintain current spending habits';
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Velocity Analysis',
            style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            comparisonText,
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            recommendation,
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Color _getAlertColor(double ratio) {
    if (ratio > 1.3) return Colors.red;
    if (ratio > 1.1) return Colors.orange;
    if (ratio < 0.7) return Colors.green;
    return Colors.blue;
  }

  String _getAlertMessage(double ratio) {
    if (ratio > 1.3) return 'High';
    if (ratio > 1.1) return 'Elevated';
    if (ratio < 0.7) return 'Low';
    return 'Normal';
  }

  String _getAlertIcon(double ratio) {
    if (ratio > 1.3) return 'warning';
    if (ratio > 1.1) return 'trending_up';
    if (ratio < 0.7) return 'trending_down';
    return 'check_circle';
  }
}

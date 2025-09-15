import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class DateSelectorWidget extends StatelessWidget {
  final DateTime selectedDate;
  final Function(DateTime) onDateChanged;

  const DateSelectorWidget({
    super.key,
    required this.selectedDate,
    required this.onDateChanged,
  });

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final selectedDay = DateTime(date.year, date.month, date.day);

    if (selectedDay == today) {
      return 'Today';
    } else if (selectedDay == yesterday) {
      return 'Yesterday';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: AppTheme.lightTheme.colorScheme,
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != selectedDate) {
      onDateChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        Row(
          children: [
            // Today button
            Expanded(
              child: GestureDetector(
                onTap: () => onDateChanged(today),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                  decoration: BoxDecoration(
                    color: DateTime(selectedDate.year, selectedDate.month,
                                selectedDate.day) ==
                            today
                        ? AppTheme.lightTheme.primaryColor
                        : AppTheme.lightTheme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: DateTime(selectedDate.year, selectedDate.month,
                                  selectedDate.day) ==
                              today
                          ? AppTheme.lightTheme.primaryColor
                          : AppTheme.lightTheme.colorScheme.outline,
                    ),
                  ),
                  child: Text(
                    'Today',
                    textAlign: TextAlign.center,
                    style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                      color: DateTime(selectedDate.year, selectedDate.month,
                                  selectedDate.day) ==
                              today
                          ? AppTheme.lightTheme.colorScheme.onPrimary
                          : AppTheme.lightTheme.colorScheme.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 3.w),
            // Yesterday button
            Expanded(
              child: GestureDetector(
                onTap: () => onDateChanged(yesterday),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                  decoration: BoxDecoration(
                    color: DateTime(selectedDate.year, selectedDate.month,
                                selectedDate.day) ==
                            yesterday
                        ? AppTheme.lightTheme.primaryColor
                        : AppTheme.lightTheme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: DateTime(selectedDate.year, selectedDate.month,
                                  selectedDate.day) ==
                              yesterday
                          ? AppTheme.lightTheme.primaryColor
                          : AppTheme.lightTheme.colorScheme.outline,
                    ),
                  ),
                  child: Text(
                    'Yesterday',
                    textAlign: TextAlign.center,
                    style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                      color: DateTime(selectedDate.year, selectedDate.month,
                                  selectedDate.day) ==
                              yesterday
                          ? AppTheme.lightTheme.colorScheme.onPrimary
                          : AppTheme.lightTheme.colorScheme.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 3.w),
            // Custom date button
            Expanded(
              child: GestureDetector(
                onTap: () => _selectDate(context),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                  decoration: BoxDecoration(
                    color: DateTime(selectedDate.year, selectedDate.month,
                                    selectedDate.day) !=
                                today &&
                            DateTime(selectedDate.year, selectedDate.month,
                                    selectedDate.day) !=
                                yesterday
                        ? AppTheme.lightTheme.primaryColor
                        : AppTheme.lightTheme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: DateTime(selectedDate.year, selectedDate.month,
                                      selectedDate.day) !=
                                  today &&
                              DateTime(selectedDate.year, selectedDate.month,
                                      selectedDate.day) !=
                                  yesterday
                          ? AppTheme.lightTheme.primaryColor
                          : AppTheme.lightTheme.colorScheme.outline,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomIconWidget(
                        iconName: 'calendar_today',
                        color: DateTime(selectedDate.year, selectedDate.month,
                                        selectedDate.day) !=
                                    today &&
                                DateTime(selectedDate.year, selectedDate.month,
                                        selectedDate.day) !=
                                    yesterday
                            ? AppTheme.lightTheme.colorScheme.onPrimary
                            : AppTheme.lightTheme.colorScheme.onSurface,
                        size: 16,
                      ),
                      SizedBox(width: 1.w),
                      Text(
                        'Other',
                        style:
                            AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                          color: DateTime(selectedDate.year, selectedDate.month,
                                          selectedDate.day) !=
                                      today &&
                                  DateTime(
                                          selectedDate.year,
                                          selectedDate.month,
                                          selectedDate.day) !=
                                      yesterday
                              ? AppTheme.lightTheme.colorScheme.onPrimary
                              : AppTheme.lightTheme.colorScheme.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 2.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            'Selected: ${_formatDate(selectedDate)}',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.primaryColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

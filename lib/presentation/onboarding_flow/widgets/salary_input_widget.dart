import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SalaryInputWidget extends StatefulWidget {
  final Function(double) onSalaryChanged;
  final double? initialSalary;

  const SalaryInputWidget({
    Key? key,
    required this.onSalaryChanged,
    this.initialSalary,
  }) : super(key: key);

  @override
  State<SalaryInputWidget> createState() => _SalaryInputWidgetState();
}

class _SalaryInputWidgetState extends State<SalaryInputWidget> {
  final TextEditingController _salaryController = TextEditingController();
  String _displayAmount = '';
  bool _isValid = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialSalary != null) {
      _salaryController.text = widget.initialSalary!.toInt().toString();
      _updateDisplay(widget.initialSalary!.toInt().toString());
    }
  }

  void _updateDisplay(String value) {
    if (value.isEmpty) {
      setState(() {
        _displayAmount = '';
        _isValid = false;
      });
      return;
    }

    final numValue = double.tryParse(value.replaceAll(',', ''));
    if (numValue != null) {
      final formatted = _formatIndianCurrency(numValue);
      setState(() {
        _displayAmount = formatted;
        _isValid = numValue >= 15000 && numValue <= 1000000;
      });

      if (_isValid) {
        widget.onSalaryChanged(numValue);
      }
    }
  }

  String _formatIndianCurrency(double amount) {
    if (amount >= 10000000) {
      return '₹${(amount / 10000000).toStringAsFixed(1)} Cr';
    } else if (amount >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(1)} L';
    } else if (amount >= 1000) {
      return '₹${(amount / 1000).toStringAsFixed(1)} K';
    } else {
      return '₹${amount.toInt()}';
    }
  }

  void _onKeypadTap(String value) {
    String currentText = _salaryController.text;

    if (value == 'clear') {
      _salaryController.clear();
      _updateDisplay('');
    } else if (value == 'backspace') {
      if (currentText.isNotEmpty) {
        currentText = currentText.substring(0, currentText.length - 1);
        _salaryController.text = currentText;
        _updateDisplay(currentText);
      }
    } else {
      if (currentText.length < 7) {
        currentText += value;
        _salaryController.text = currentText;
        _updateDisplay(currentText);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      child: Column(
        children: [
          Text(
            'Enter Your Monthly Salary',
            style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.lightTheme.colorScheme.primary,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'This helps us calculate how long your money will last',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 4.h),

          // Display amount
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 3.h, horizontal: 4.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _isValid
                    ? AppTheme.lightTheme.colorScheme.primary
                    : AppTheme.lightTheme.colorScheme.outline,
                width: 2,
              ),
            ),
            child: Column(
              children: [
                Text(
                  _displayAmount.isEmpty ? '₹0' : _displayAmount,
                  style: AppTheme.currencyStyle(
                    isLight: true,
                    fontSize: 32.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (_salaryController.text.isNotEmpty && !_isValid)
                  Padding(
                    padding: EdgeInsets.only(top: 1.h),
                    child: Text(
                      'Please enter amount between ₹15,000 - ₹10,00,000',
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.error,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          SizedBox(height: 4.h),

          // Custom keypad
          _buildKeypad(),
        ],
      ),
    );
  }

  Widget _buildKeypad() {
    final List<List<String>> keypadLayout = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['clear', '0', 'backspace'],
    ];

    return Container(
      padding: EdgeInsets.all(2.w),
      child: Column(
        children: keypadLayout.map((row) {
          return Padding(
            padding: EdgeInsets.only(bottom: 2.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: row.map((key) => _buildKeypadButton(key)).toList(),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildKeypadButton(String key) {
    Widget buttonChild;

    if (key == 'backspace') {
      buttonChild = CustomIconWidget(
        iconName: 'backspace',
        color: AppTheme.lightTheme.colorScheme.onSurface,
        size: 6.w,
      );
    } else if (key == 'clear') {
      buttonChild = Text(
        'Clear',
        style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
          color: AppTheme.lightTheme.colorScheme.error,
          fontWeight: FontWeight.w500,
        ),
      );
    } else {
      buttonChild = Text(
        key,
        style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w500,
          color: AppTheme.lightTheme.colorScheme.onSurface,
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        _onKeypadTap(key);
      },
      child: Container(
        width: 20.w,
        height: 8.h,
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color:
                  AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(child: buttonChild),
      ),
    );
  }

  @override
  void dispose() {
    _salaryController.dispose();
    super.dispose();
  }
}

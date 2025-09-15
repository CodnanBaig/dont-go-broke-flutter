import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class RecurringBillsWidget extends StatefulWidget {
  final Function(List<Map<String, dynamic>>) onBillsChanged;
  final List<Map<String, dynamic>>? initialBills;

  const RecurringBillsWidget({
    Key? key,
    required this.onBillsChanged,
    this.initialBills,
  }) : super(key: key);

  @override
  State<RecurringBillsWidget> createState() => _RecurringBillsWidgetState();
}

class _RecurringBillsWidgetState extends State<RecurringBillsWidget> {
  final List<Map<String, dynamic>> _billCategories = [
    {
      "id": "rent",
      "name": "Rent",
      "icon": "home",
      "color": AppTheme.lightTheme.colorScheme.primary,
      "enabled": false,
      "amount": 0.0,
      "controller": TextEditingController(),
    },
    {
      "id": "emi",
      "name": "EMI",
      "icon": "account_balance",
      "color": AppTheme.lightTheme.colorScheme.secondary,
      "enabled": false,
      "amount": 0.0,
      "controller": TextEditingController(),
    },
    {
      "id": "mobile",
      "name": "Mobile",
      "icon": "phone_android",
      "color": AppTheme.accentLight,
      "enabled": false,
      "amount": 0.0,
      "controller": TextEditingController(),
    },
    {
      "id": "electricity",
      "name": "Electricity",
      "icon": "flash_on",
      "color": AppTheme.warningLight,
      "enabled": false,
      "amount": 0.0,
      "controller": TextEditingController(),
    },
    {
      "id": "internet",
      "name": "Internet",
      "icon": "wifi",
      "color": AppTheme.lightTheme.colorScheme.tertiary,
      "enabled": false,
      "amount": 0.0,
      "controller": TextEditingController(),
    },
    {
      "id": "subscriptions",
      "name": "Subscriptions",
      "icon": "subscriptions",
      "color": AppTheme.lightTheme.colorScheme.error,
      "enabled": false,
      "amount": 0.0,
      "controller": TextEditingController(),
    },
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialBills != null) {
      _loadInitialBills();
    }
  }

  void _loadInitialBills() {
    for (var initialBill in widget.initialBills!) {
      final categoryIndex = _billCategories.indexWhere(
        (category) => category["id"] == initialBill["id"],
      );
      if (categoryIndex != -1) {
        setState(() {
          _billCategories[categoryIndex]["enabled"] = true;
          _billCategories[categoryIndex]["amount"] = initialBill["amount"];
          (_billCategories[categoryIndex]["controller"]
                  as TextEditingController)
              .text = initialBill["amount"].toInt().toString();
        });
      }
    }
  }

  void _updateBills() {
    final enabledBills = _billCategories
        .where((bill) => bill["enabled"] == true && bill["amount"] > 0)
        .map((bill) => {
              "id": bill["id"],
              "name": bill["name"],
              "icon": bill["icon"],
              "color": bill["color"],
              "amount": bill["amount"],
            })
        .toList();

    widget.onBillsChanged(enabledBills);
  }

  void _toggleBill(int index, bool enabled) {
    setState(() {
      _billCategories[index]["enabled"] = enabled;
      if (!enabled) {
        _billCategories[index]["amount"] = 0.0;
        (_billCategories[index]["controller"] as TextEditingController).clear();
      }
    });
    _updateBills();
  }

  void _updateAmount(int index, String value) {
    final amount = double.tryParse(value) ?? 0.0;
    setState(() {
      _billCategories[index]["amount"] = amount;
    });
    _updateBills();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      child: Column(
        children: [
          Text(
            'Setup Recurring Bills',
            style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.lightTheme.colorScheme.primary,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Add your monthly bills to track them automatically',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 4.h),

          // Bills list
          ...List.generate(_billCategories.length, (index) {
            return _buildBillCard(index);
          }),

          SizedBox(height: 2.h),

          // Total bills summary
          _buildTotalSummary(),
        ],
      ),
    );
  }

  Widget _buildBillCard(int index) {
    final bill = _billCategories[index];
    final isEnabled = bill["enabled"] as bool;
    final controller = bill["controller"] as TextEditingController;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isEnabled
              ? (bill["color"] as Color)
              : AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
          width: isEnabled ? 2 : 1,
        ),
        boxShadow: isEnabled ? AppTheme.cardShadow : null,
      ),
      child: Row(
        children: [
          // Icon and toggle
          Column(
            children: [
              Container(
                padding: EdgeInsets.all(2.5.w),
                decoration: BoxDecoration(
                  color: (bill["color"] as Color)
                      .withValues(alpha: isEnabled ? 0.2 : 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: CustomIconWidget(
                  iconName: bill["icon"],
                  color: isEnabled
                      ? (bill["color"] as Color)
                      : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 6.w,
                ),
              ),
              SizedBox(height: 1.h),
              Switch(
                value: isEnabled,
                onChanged: (value) {
                  HapticFeedback.lightImpact();
                  _toggleBill(index, value);
                },
                activeColor: bill["color"] as Color,
              ),
            ],
          ),

          SizedBox(width: 4.w),

          // Bill details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bill["name"],
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isEnabled
                        ? AppTheme.lightTheme.colorScheme.onSurface
                        : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: 1.h),

                // Amount input
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: isEnabled ? 6.h : 0,
                  child: isEnabled
                      ? TextField(
                          controller: controller,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                          onChanged: (value) => _updateAmount(index, value),
                          decoration: InputDecoration(
                            prefixText: '₹ ',
                            hintText: 'Enter amount',
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 3.w,
                              vertical: 1.h,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: AppTheme.lightTheme.colorScheme.outline,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: bill["color"] as Color,
                                width: 2,
                              ),
                            ),
                          ),
                          style: AppTheme.dataStyle(
                            isLight: true,
                            fontSize: 14.sp,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalSummary() {
    final totalBills = _billCategories
        .where((bill) => bill["enabled"] == true)
        .fold<double>(0.0, (sum, bill) => sum + (bill["amount"] as double));

    final enabledCount =
        _billCategories.where((bill) => bill["enabled"] == true).length;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.primaryContainer
            .withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Monthly Bills',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lightTheme.colorScheme.primary,
                ),
              ),
              Text(
                '₹${totalBills.toInt()}',
                style: AppTheme.currencyStyle(
                  isLight: true,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          if (enabledCount > 0) ...[
            SizedBox(height: 1.h),
            Text(
              '$enabledCount bill${enabledCount > 1 ? 's' : ''} enabled',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  void dispose() {
    for (var bill in _billCategories) {
      (bill["controller"] as TextEditingController).dispose();
    }
    super.dispose();
  }
}

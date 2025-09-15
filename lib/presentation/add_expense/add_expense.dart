import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/amount_input_widget.dart';
import './widgets/category_chip_widget.dart';
import './widgets/date_selector_widget.dart';
import './widgets/impact_preview_widget.dart';
import './widgets/sms_parser_widget.dart';

class AddExpense extends StatefulWidget {
  const AddExpense({super.key});

  @override
  State<AddExpense> createState() => _AddExpenseState();
}

class _AddExpenseState extends State<AddExpense> with TickerProviderStateMixin {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String _selectedCategory = '';
  DateTime _selectedDate = DateTime.now();
  String? _amountError;
  bool _isLoading = false;

  // Mock data for current balance and spending
  final double _currentBalance = 45750.0;
  final double _averageDailySpend = 1200.0;

  late AnimationController _saveAnimationController;
  late Animation<double> _saveAnimation;

  final List<Map<String, dynamic>> _categories = [
    {"name": "Food", "icon": "restaurant"},
    {"name": "Transport", "icon": "directions_car"},
    {"name": "Shopping", "icon": "shopping_bag"},
    {"name": "Entertainment", "icon": "movie"},
    {"name": "Bills", "icon": "receipt"},
    {"name": "Medical", "icon": "local_hospital"},
    {"name": "Groceries", "icon": "local_grocery_store"},
    {"name": "Fuel", "icon": "local_gas_station"},
    {"name": "Education", "icon": "school"},
    {"name": "Others", "icon": "more_horiz"},
  ];

  @override
  void initState() {
    super.initState();
    _saveAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _saveAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _saveAnimationController,
      curve: Curves.elasticOut,
    ));
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _saveAnimationController.dispose();
    super.dispose();
  }

  void _onAmountChanged(String value) {
    setState(() {
      _amountError = null;
    });
  }

  void _onCategorySelected(String category) {
    setState(() {
      _selectedCategory = category;
    });
  }

  void _onDateChanged(DateTime date) {
    setState(() {
      _selectedDate = date;
    });
  }

  void _onSmsDataParsed(double amount, String merchant) {
    setState(() {
      _amountController.text = amount.toString();
      _descriptionController.text = merchant;
      // Auto-select category based on merchant
      if (merchant.toLowerCase().contains('swiggy') ||
          merchant.toLowerCase().contains('zomato') ||
          merchant.toLowerCase().contains('food')) {
        _selectedCategory = 'Food';
      } else if (merchant.toLowerCase().contains('uber') ||
          merchant.toLowerCase().contains('ola') ||
          merchant.toLowerCase().contains('transport')) {
        _selectedCategory = 'Transport';
      } else if (merchant.toLowerCase().contains('amazon') ||
          merchant.toLowerCase().contains('flipkart') ||
          merchant.toLowerCase().contains('shopping')) {
        _selectedCategory = 'Shopping';
      }
    });
  }

  bool _validateForm() {
    bool isValid = true;

    if (_amountController.text.isEmpty ||
        double.tryParse(_amountController.text) == null) {
      setState(() {
        _amountError = 'Please enter a valid amount';
      });
      isValid = false;
    } else if (double.parse(_amountController.text) <= 0) {
      setState(() {
        _amountError = 'Amount must be greater than 0';
      });
      isValid = false;
    }

    if (_selectedCategory.isEmpty) {
      Fluttertoast.showToast(
        msg: "Please select a category",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: AppTheme.lightTheme.colorScheme.error,
        textColor: AppTheme.lightTheme.colorScheme.onError,
      );
      isValid = false;
    }

    return isValid;
  }

  Future<void> _saveExpense({bool addAnother = false}) async {
    if (!_validateForm()) return;

    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 1500));

    // Trigger success animation
    _saveAnimationController.forward().then((_) {
      _saveAnimationController.reset();
    });

    setState(() {
      _isLoading = false;
    });

    // Show success message
    Fluttertoast.showToast(
      msg: "Expense saved successfully! 💰",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
      textColor: AppTheme.lightTheme.colorScheme.onSecondary,
    );

    if (addAnother) {
      // Clear form for another entry
      _clearForm();
    } else {
      // Navigate back to dashboard
      Navigator.pop(context, true); // Return true to indicate expense was added
    }
  }

  void _clearForm() {
    setState(() {
      _amountController.clear();
      _descriptionController.clear();
      _selectedCategory = '';
      _selectedDate = DateTime.now();
      _amountError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Add Expense'),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 24,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _clearForm,
            child: Text(
              'Clear',
              style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                color: AppTheme.lightTheme.primaryColor,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Amount Input Section
                    AmountInputWidget(
                      controller: _amountController,
                      onChanged: _onAmountChanged,
                      errorText: _amountError,
                    ),

                    SizedBox(height: 4.h),

                    // Impact Preview
                    if (_amountController.text.isNotEmpty &&
                        double.tryParse(_amountController.text) != null)
                      ImpactPreviewWidget(
                        amount: double.parse(_amountController.text),
                        currentBalance: _currentBalance,
                        averageDailySpend: _averageDailySpend,
                      ),

                    SizedBox(height: 4.h),

                    // Category Selection
                    Text(
                      'Category',
                      style:
                          AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    SizedBox(
                      height: 6.h,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _categories.length,
                        itemBuilder: (context, index) {
                          final category = _categories[index];
                          return CategoryChipWidget(
                            category: category["name"],
                            iconName: category["icon"],
                            isSelected: _selectedCategory == category["name"],
                            onTap: () => _onCategorySelected(category["name"]),
                          );
                        },
                      ),
                    ),

                    SizedBox(height: 4.h),

                    // Description Input
                    Text(
                      'Description (Optional)',
                      style:
                          AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    TextField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        hintText: 'Add a note about this expense...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      maxLines: 2,
                    ),

                    SizedBox(height: 4.h),

                    // Date Selection
                    DateSelectorWidget(
                      selectedDate: _selectedDate,
                      onDateChanged: _onDateChanged,
                    ),

                    SizedBox(height: 4.h),

                    // SMS Parser
                    SmsParserWidget(
                      onSmsDataParsed: _onSmsDataParsed,
                    ),

                    SizedBox(height: 2.h),
                  ],
                ),
              ),
            ),

            // Bottom Action Buttons
            Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Primary Save Button
                  AnimatedBuilder(
                    animation: _saveAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: 1.0 + (_saveAnimation.value * 0.1),
                        child: SizedBox(
                          width: double.infinity,
                          height: 6.h,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : () => _saveExpense(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.lightTheme.primaryColor,
                              foregroundColor:
                                  AppTheme.lightTheme.colorScheme.onPrimary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: _isLoading
                                ? Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                            AppTheme.lightTheme.colorScheme
                                                .onPrimary,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 3.w),
                                      const Text('Saving...'),
                                    ],
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      CustomIconWidget(
                                        iconName: 'save',
                                        color: AppTheme
                                            .lightTheme.colorScheme.onPrimary,
                                        size: 20,
                                      ),
                                      SizedBox(width: 2.w),
                                      const Text(
                                        'Save Expense',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      );
                    },
                  ),

                  SizedBox(height: 2.h),

                  // Secondary Save & Add Another Button
                  SizedBox(
                    width: double.infinity,
                    height: 5.h,
                    child: OutlinedButton(
                      onPressed: _isLoading
                          ? null
                          : () => _saveExpense(addAnother: true),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: AppTheme.lightTheme.primaryColor,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomIconWidget(
                            iconName: 'add',
                            color: AppTheme.lightTheme.primaryColor,
                            size: 18,
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            'Save & Add Another',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.lightTheme.primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

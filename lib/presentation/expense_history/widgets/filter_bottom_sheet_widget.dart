import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class FilterBottomSheetWidget extends StatefulWidget {
  final DateTimeRange? selectedDateRange;
  final List<String> selectedCategories;
  final RangeValues? selectedAmountRange;
  final Function(DateTimeRange?) onDateRangeChanged;
  final Function(List<String>) onCategoriesChanged;
  final Function(RangeValues?) onAmountRangeChanged;
  final VoidCallback onClearAll;
  final VoidCallback onApply;

  const FilterBottomSheetWidget({
    Key? key,
    this.selectedDateRange,
    required this.selectedCategories,
    this.selectedAmountRange,
    required this.onDateRangeChanged,
    required this.onCategoriesChanged,
    required this.onAmountRangeChanged,
    required this.onClearAll,
    required this.onApply,
  }) : super(key: key);

  @override
  State<FilterBottomSheetWidget> createState() =>
      _FilterBottomSheetWidgetState();
}

class _FilterBottomSheetWidgetState extends State<FilterBottomSheetWidget> {
  late DateTimeRange? _dateRange;
  late List<String> _selectedCategories;
  late RangeValues? _amountRange;
  bool _isDateExpanded = false;
  bool _isCategoryExpanded = false;
  bool _isAmountExpanded = false;

  final List<Map<String, dynamic>> _categories = [
    {'name': 'Food', 'icon': 'restaurant'},
    {'name': 'Transport', 'icon': 'directions_car'},
    {'name': 'Shopping', 'icon': 'shopping_bag'},
    {'name': 'Entertainment', 'icon': 'movie'},
    {'name': 'Bills', 'icon': 'receipt'},
    {'name': 'Health', 'icon': 'local_hospital'},
    {'name': 'Education', 'icon': 'school'},
    {'name': 'Travel', 'icon': 'flight'},
    {'name': 'Other', 'icon': 'category'},
  ];

  @override
  void initState() {
    super.initState();
    _dateRange = widget.selectedDateRange;
    _selectedCategories = List.from(widget.selectedCategories);
    _amountRange = widget.selectedAmountRange ?? const RangeValues(0, 10000);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 2.h),
            width: 12.w,
            height: 0.5.h,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant
                  .withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filter Expenses',
                  style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _dateRange = null;
                      _selectedCategories.clear();
                      _amountRange = const RangeValues(0, 10000);
                    });
                    widget.onClearAll();
                  },
                  child: Text(
                    'Clear All',
                    style: TextStyle(
                      color: AppTheme.lightTheme.colorScheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Column(
                children: [
                  // Date Range Section
                  _buildExpandableSection(
                    title: 'Date Range',
                    isExpanded: _isDateExpanded,
                    onToggle: () =>
                        setState(() => _isDateExpanded = !_isDateExpanded),
                    child: _buildDateRangeSection(),
                  ),

                  SizedBox(height: 2.h),

                  // Categories Section
                  _buildExpandableSection(
                    title: 'Categories',
                    isExpanded: _isCategoryExpanded,
                    onToggle: () => setState(
                        () => _isCategoryExpanded = !_isCategoryExpanded),
                    child: _buildCategoriesSection(),
                  ),

                  SizedBox(height: 2.h),

                  // Amount Range Section
                  _buildExpandableSection(
                    title: 'Amount Range',
                    isExpanded: _isAmountExpanded,
                    onToggle: () =>
                        setState(() => _isAmountExpanded = !_isAmountExpanded),
                    child: _buildAmountRangeSection(),
                  ),

                  SizedBox(height: 4.h),
                ],
              ),
            ),
          ),

          // Apply Button
          Container(
            padding: EdgeInsets.all(4.w),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  widget.onDateRangeChanged(_dateRange);
                  widget.onCategoriesChanged(_selectedCategories);
                  widget.onAmountRangeChanged(_amountRange);
                  widget.onApply();
                  Navigator.pop(context);
                },
                child: Text('Apply Filters'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandableSection({
    required String title,
    required bool isExpanded,
    required VoidCallback onToggle,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          ListTile(
            title: Text(
              title,
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            trailing: CustomIconWidget(
              iconName: isExpanded ? 'expand_less' : 'expand_more',
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 6.w,
            ),
            onTap: onToggle,
          ),
          if (isExpanded) ...[
            Divider(height: 1),
            Padding(
              padding: EdgeInsets.all(4.w),
              child: child,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDateRangeSection() {
    return Column(
      children: [
        // Quick presets
        Wrap(
          spacing: 2.w,
          runSpacing: 1.h,
          children: [
            _buildDatePresetChip('This Month', _getThisMonth()),
            _buildDatePresetChip('Last Month', _getLastMonth()),
            _buildDatePresetChip('Last 7 Days', _getLast7Days()),
            _buildDatePresetChip('Last 30 Days', _getLast30Days()),
          ],
        ),

        SizedBox(height: 2.h),

        // Custom date range
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _selectCustomDateRange(),
                child: Text(
                  _dateRange != null
                      ? '${_dateRange!.start.day}/${_dateRange!.start.month}/${_dateRange!.start.year}'
                      : 'Start Date',
                ),
              ),
            ),
            SizedBox(width: 2.w),
            Text('to'),
            SizedBox(width: 2.w),
            Expanded(
              child: OutlinedButton(
                onPressed: () => _selectCustomDateRange(),
                child: Text(
                  _dateRange != null
                      ? '${_dateRange!.end.day}/${_dateRange!.end.month}/${_dateRange!.end.year}'
                      : 'End Date',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDatePresetChip(String label, DateTimeRange range) {
    final isSelected = _dateRange != null &&
        _dateRange!.start.isAtSameMomentAs(range.start) &&
        _dateRange!.end.isAtSameMomentAs(range.end);

    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) {
        setState(() {
          _dateRange = isSelected ? null : range;
        });
      },
    );
  }

  Widget _buildCategoriesSection() {
    return Wrap(
      spacing: 2.w,
      runSpacing: 1.h,
      children: _categories.map((category) {
        final isSelected = _selectedCategories.contains(category['name']);
        return FilterChip(
          avatar: CustomIconWidget(
            iconName: category['icon'],
            color: isSelected
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            size: 4.w,
          ),
          label: Text(category['name']),
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              if (selected) {
                _selectedCategories.add(category['name']);
              } else {
                _selectedCategories.remove(category['name']);
              }
            });
          },
        );
      }).toList(),
    );
  }

  Widget _buildAmountRangeSection() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '₹${_amountRange!.start.round()}',
              style: AppTheme.lightTheme.textTheme.titleMedium,
            ),
            Text(
              '₹${_amountRange!.end.round()}',
              style: AppTheme.lightTheme.textTheme.titleMedium,
            ),
          ],
        ),
        RangeSlider(
          values: _amountRange!,
          min: 0,
          max: 50000,
          divisions: 100,
          onChanged: (values) {
            setState(() {
              _amountRange = values;
            });
          },
        ),
      ],
    );
  }

  DateTimeRange _getThisMonth() {
    final now = DateTime.now();
    return DateTimeRange(
      start: DateTime(now.year, now.month, 1),
      end: DateTime(now.year, now.month + 1, 0),
    );
  }

  DateTimeRange _getLastMonth() {
    final now = DateTime.now();
    final lastMonth = DateTime(now.year, now.month - 1, 1);
    return DateTimeRange(
      start: lastMonth,
      end: DateTime(lastMonth.year, lastMonth.month + 1, 0),
    );
  }

  DateTimeRange _getLast7Days() {
    final now = DateTime.now();
    return DateTimeRange(
      start: now.subtract(const Duration(days: 7)),
      end: now,
    );
  }

  DateTimeRange _getLast30Days() {
    final now = DateTime.now();
    return DateTimeRange(
      start: now.subtract(const Duration(days: 30)),
      end: now,
    );
  }

  Future<void> _selectCustomDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
    );

    if (picked != null) {
      setState(() {
        _dateRange = picked;
      });
    }
  }
}

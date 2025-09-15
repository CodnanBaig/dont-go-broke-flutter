import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/empty_state_widget.dart';
import './widgets/expense_card_widget.dart';
import './widgets/filter_bottom_sheet_widget.dart';
import './widgets/filter_chip_widget.dart';
import './widgets/monthly_group_header_widget.dart';
import './widgets/skeleton_card_widget.dart';

class ExpenseHistory extends StatefulWidget {
  const ExpenseHistory({Key? key}) : super(key: key);

  @override
  State<ExpenseHistory> createState() => _ExpenseHistoryState();
}

class _ExpenseHistoryState extends State<ExpenseHistory> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Map<String, dynamic>> _allExpenses = [];
  List<Map<String, dynamic>> _filteredExpenses = [];
  List<String> _selectedCategories = [];
  DateTimeRange? _selectedDateRange;
  RangeValues? _selectedAmountRange;
  String _searchQuery = '';
  String _sortBy = 'date'; // date, amount, category
  bool _sortAscending = false;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  int _currentPage = 1;
  final int _itemsPerPage = 20;

  @override
  void initState() {
    super.initState();
    _loadMockData();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _loadMockData() {
    setState(() {
      _isLoading = true;
    });

    // Mock expense data
    _allExpenses = [
      {
        "id": 1,
        "amount": 450.0,
        "category": "Food",
        "categoryIcon": "restaurant",
        "description": "Lunch at Pizza Corner",
        "date": DateTime.now().subtract(const Duration(days: 1)),
        "isRecurring": false,
        "note": "",
      },
      {
        "id": 2,
        "amount": 1200.0,
        "category": "Shopping",
        "categoryIcon": "shopping_bag",
        "description": "Grocery shopping at Big Bazaar",
        "date": DateTime.now().subtract(const Duration(days: 2)),
        "isRecurring": false,
        "note": "Monthly groceries",
      },
      {
        "id": 3,
        "amount": 80.0,
        "category": "Transport",
        "categoryIcon": "directions_car",
        "description": "Auto fare to office",
        "date": DateTime.now().subtract(const Duration(days: 2)),
        "isRecurring": false,
        "note": "",
      },
      {
        "id": 4,
        "amount": 2500.0,
        "category": "Bills",
        "categoryIcon": "receipt",
        "description": "Electricity bill payment",
        "date": DateTime.now().subtract(const Duration(days: 5)),
        "isRecurring": true,
        "note": "Monthly electricity bill",
      },
      {
        "id": 5,
        "amount": 350.0,
        "category": "Entertainment",
        "categoryIcon": "movie",
        "description": "Movie tickets - Avengers",
        "date": DateTime.now().subtract(const Duration(days: 7)),
        "isRecurring": false,
        "note": "",
      },
      {
        "id": 6,
        "amount": 800.0,
        "category": "Health",
        "categoryIcon": "local_hospital",
        "description": "Doctor consultation",
        "date": DateTime.now().subtract(const Duration(days: 10)),
        "isRecurring": false,
        "note": "Regular checkup",
      },
      {
        "id": 7,
        "amount": 1500.0,
        "category": "Education",
        "categoryIcon": "school",
        "description": "Online course subscription",
        "date": DateTime.now().subtract(const Duration(days: 15)),
        "isRecurring": true,
        "note": "Flutter development course",
      },
      {
        "id": 8,
        "amount": 5000.0,
        "category": "Travel",
        "categoryIcon": "flight",
        "description": "Flight booking to Mumbai",
        "date": DateTime.now().subtract(const Duration(days: 20)),
        "isRecurring": false,
        "note": "Business trip",
      },
      {
        "id": 9,
        "amount": 200.0,
        "category": "Food",
        "categoryIcon": "restaurant",
        "description": "Coffee at Starbucks",
        "date": DateTime.now().subtract(const Duration(days: 25)),
        "isRecurring": false,
        "note": "",
      },
      {
        "id": 10,
        "amount": 3200.0,
        "category": "Shopping",
        "categoryIcon": "shopping_bag",
        "description": "New laptop accessories",
        "date": DateTime.now().subtract(const Duration(days: 30)),
        "isRecurring": false,
        "note": "Work equipment",
      },
    ];

    Future.delayed(const Duration(milliseconds: 800), () {
      setState(() {
        _isLoading = false;
        _applyFilters();
      });
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreExpenses();
    }
  }

  void _loadMoreExpenses() {
    if (_isLoadingMore) return;

    setState(() {
      _isLoadingMore = true;
    });

    // Simulate loading more data
    Future.delayed(const Duration(milliseconds: 1000), () {
      setState(() {
        _isLoadingMore = false;
        _currentPage++;
      });
    });
  }

  void _applyFilters() {
    List<Map<String, dynamic>> filtered = List.from(_allExpenses);

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((expense) {
        final description = (expense['description'] as String).toLowerCase();
        final category = (expense['category'] as String).toLowerCase();
        final amount = expense['amount'].toString();
        final query = _searchQuery.toLowerCase();

        return description.contains(query) ||
            category.contains(query) ||
            amount.contains(query);
      }).toList();
    }

    // Apply category filter
    if (_selectedCategories.isNotEmpty) {
      filtered = filtered.where((expense) {
        return _selectedCategories.contains(expense['category']);
      }).toList();
    }

    // Apply date range filter
    if (_selectedDateRange != null) {
      filtered = filtered.where((expense) {
        final expenseDate = expense['date'] as DateTime;
        return expenseDate.isAfter(
                _selectedDateRange!.start.subtract(const Duration(days: 1))) &&
            expenseDate
                .isBefore(_selectedDateRange!.end.add(const Duration(days: 1)));
      }).toList();
    }

    // Apply amount range filter
    if (_selectedAmountRange != null) {
      filtered = filtered.where((expense) {
        final amount = expense['amount'] as double;
        return amount >= _selectedAmountRange!.start &&
            amount <= _selectedAmountRange!.end;
      }).toList();
    }

    // Apply sorting
    filtered.sort((a, b) {
      switch (_sortBy) {
        case 'amount':
          final comparison =
              (a['amount'] as double).compareTo(b['amount'] as double);
          return _sortAscending ? comparison : -comparison;
        case 'category':
          final comparison =
              (a['category'] as String).compareTo(b['category'] as String);
          return _sortAscending ? comparison : -comparison;
        case 'date':
        default:
          final comparison =
              (a['date'] as DateTime).compareTo(b['date'] as DateTime);
          return _sortAscending ? comparison : -comparison;
      }
    });

    setState(() {
      _filteredExpenses = filtered;
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    _applyFilters();
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FilterBottomSheetWidget(
        selectedDateRange: _selectedDateRange,
        selectedCategories: _selectedCategories,
        selectedAmountRange: _selectedAmountRange,
        onDateRangeChanged: (range) {
          setState(() {
            _selectedDateRange = range;
          });
        },
        onCategoriesChanged: (categories) {
          setState(() {
            _selectedCategories = categories;
          });
        },
        onAmountRangeChanged: (range) {
          setState(() {
            _selectedAmountRange = range;
          });
        },
        onClearAll: () {
          setState(() {
            _selectedDateRange = null;
            _selectedCategories.clear();
            _selectedAmountRange = null;
          });
          _applyFilters();
        },
        onApply: () {
          _applyFilters();
        },
      ),
    );
  }

  void _showSortOptions() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant
                    .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              'Sort By',
              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 2.h),
            _buildSortOption('Date', 'date', 'calendar_today'),
            _buildSortOption('Amount', 'amount', 'attach_money'),
            _buildSortOption('Category', 'category', 'category'),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  Widget _buildSortOption(String title, String value, String icon) {
    final isSelected = _sortBy == value;
    return ListTile(
      leading: CustomIconWidget(
        iconName: icon,
        color: isSelected
            ? AppTheme.lightTheme.colorScheme.primary
            : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
        size: 6.w,
      ),
      title: Text(title),
      trailing: isSelected
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _sortAscending ? 'Ascending' : 'Descending',
                  style: AppTheme.lightTheme.textTheme.bodySmall,
                ),
                SizedBox(width: 2.w),
                CustomIconWidget(
                  iconName: _sortAscending ? 'arrow_upward' : 'arrow_downward',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 4.w,
                ),
              ],
            )
          : null,
      onTap: () {
        setState(() {
          if (_sortBy == value) {
            _sortAscending = !_sortAscending;
          } else {
            _sortBy = value;
            _sortAscending = false;
          }
        });
        _applyFilters();
        Navigator.pop(context);
      },
    );
  }

  Future<void> _onRefresh() async {
    await Future.delayed(const Duration(milliseconds: 1000));
    _loadMockData();
  }

  Map<String, List<Map<String, dynamic>>> _groupExpensesByMonth() {
    final Map<String, List<Map<String, dynamic>>> grouped = {};

    for (final expense in _filteredExpenses) {
      final date = expense['date'] as DateTime;
      final monthYear = '${_getMonthName(date.month)} ${date.year}';

      if (!grouped.containsKey(monthYear)) {
        grouped[monthYear] = [];
      }
      grouped[monthYear]!.add(expense);
    }

    return grouped;
  }

  String _getMonthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return months[month - 1];
  }

  double _getMonthTotal(List<Map<String, dynamic>> expenses) {
    return expenses.fold(
        0.0, (sum, expense) => sum + (expense['amount'] as double));
  }

  void _removeFilter(String type, [dynamic value]) {
    setState(() {
      switch (type) {
        case 'category':
          _selectedCategories.remove(value);
          break;
        case 'dateRange':
          _selectedDateRange = null;
          break;
        case 'amountRange':
          _selectedAmountRange = null;
          break;
      }
    });
    _applyFilters();
  }

  int _getActiveFilterCount() {
    int count = 0;
    if (_selectedCategories.isNotEmpty) count++;
    if (_selectedDateRange != null) count++;
    if (_selectedAmountRange != null) count++;
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final groupedExpenses = _groupExpensesByMonth();
    final hasActiveFilters = _getActiveFilterCount() > 0;

    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Expense History',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _showFilterBottomSheet,
            icon: Stack(
              children: [
                CustomIconWidget(
                  iconName: 'filter_list',
                  color: hasActiveFilters
                      ? AppTheme.lightTheme.colorScheme.primary
                      : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 6.w,
                ),
                if (hasActiveFilters)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 3.w,
                      height: 3.w,
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: _showSortOptions,
            icon: CustomIconWidget(
              iconName: 'sort',
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 6.w,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: EdgeInsets.all(4.w),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search expenses...',
                prefixIcon: Padding(
                  padding: EdgeInsets.all(3.w),
                  child: CustomIconWidget(
                    iconName: 'search',
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    size: 5.w,
                  ),
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                        icon: CustomIconWidget(
                          iconName: 'clear',
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                          size: 5.w,
                        ),
                      )
                    : null,
              ),
            ),
          ),

          // Filter Chips
          if (hasActiveFilters)
            Container(
              height: 6.h,
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  if (_selectedDateRange != null)
                    FilterChipWidget(
                      label: 'Date Range',
                      isSelected: true,
                      onTap: () {},
                      onRemove: () => _removeFilter('dateRange'),
                    ),
                  if (_selectedAmountRange != null)
                    FilterChipWidget(
                      label:
                          'Amount: ₹${_selectedAmountRange!.start.round()}-₹${_selectedAmountRange!.end.round()}',
                      isSelected: true,
                      onTap: () {},
                      onRemove: () => _removeFilter('amountRange'),
                    ),
                  ..._selectedCategories.map((category) => FilterChipWidget(
                        label: category,
                        isSelected: true,
                        onTap: () {},
                        onRemove: () => _removeFilter('category', category),
                      )),
                ],
              ),
            ),

          // Content
          Expanded(
            child: _isLoading
                ? ListView.builder(
                    itemCount: 5,
                    itemBuilder: (context, index) => const SkeletonCardWidget(),
                  )
                : _filteredExpenses.isEmpty
                    ? EmptyStateWidget(
                        title: _searchQuery.isNotEmpty || hasActiveFilters
                            ? 'No expenses found'
                            : 'No expenses yet',
                        subtitle: _searchQuery.isNotEmpty || hasActiveFilters
                            ? 'Try adjusting your search or filters to find what you\'re looking for.'
                            : 'Start tracking your expenses by adding your first expense. It\'s quick and easy!',
                        buttonText: 'Add First Expense',
                        onButtonPressed: () {
                          Navigator.pushNamed(context, '/add-expense');
                        },
                        illustrationUrl:
                            'https://images.unsplash.com/photo-1554224155-6726b3ff858f?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3',
                      )
                    : RefreshIndicator(
                        onRefresh: _onRefresh,
                        child: ListView.builder(
                          controller: _scrollController,
                          itemCount: _calculateListItemCount(groupedExpenses),
                          itemBuilder: (context, index) {
                            return _buildListItem(groupedExpenses, index);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  int _calculateListItemCount(
      Map<String, List<Map<String, dynamic>>> groupedExpenses) {
    int count = 0;
    for (final expenses in groupedExpenses.values) {
      count += 1 + expenses.length; // 1 for header + expenses count
    }
    if (_isLoadingMore) count += 3; // Add skeleton cards
    return count;
  }

  Widget _buildListItem(
      Map<String, List<Map<String, dynamic>>> groupedExpenses, int index) {
    int currentIndex = 0;

    for (final entry in groupedExpenses.entries) {
      final monthYear = entry.key;
      final expenses = entry.value;

      // Check if this is the header
      if (currentIndex == index) {
        return MonthlyGroupHeaderWidget(
          monthYear: monthYear,
          totalAmount: _getMonthTotal(expenses),
          expenseCount: expenses.length,
        );
      }
      currentIndex++;

      // Check if this is one of the expense cards
      for (int i = 0; i < expenses.length; i++) {
        if (currentIndex == index) {
          final expense = expenses[i];
          return ExpenseCardWidget(
            expense: expense,
            onEdit: () => _editExpense(expense),
            onDuplicate: () => _duplicateExpense(expense),
            onDelete: () => _deleteExpense(expense),
            onChangeCategory: () => _changeCategory(expense),
            onAddNote: () => _addNote(expense),
            onMarkRecurring: () => _markRecurring(expense),
            onTap: () => _viewExpenseDetails(expense),
          );
        }
        currentIndex++;
      }
    }

    // Loading more skeleton cards
    if (_isLoadingMore) {
      return const SkeletonCardWidget();
    }

    return const SizedBox.shrink();
  }

  void _editExpense(Map<String, dynamic> expense) {
    // Navigate to edit expense screen
    Navigator.pushNamed(context, '/add-expense', arguments: expense);
  }

  void _duplicateExpense(Map<String, dynamic> expense) {
    final duplicatedExpense = Map<String, dynamic>.from(expense);
    duplicatedExpense['id'] = DateTime.now().millisecondsSinceEpoch;
    duplicatedExpense['date'] = DateTime.now();

    setState(() {
      _allExpenses.insert(0, duplicatedExpense);
    });
    _applyFilters();
  }

  void _deleteExpense(Map<String, dynamic> expense) {
    setState(() {
      _allExpenses.removeWhere((e) => e['id'] == expense['id']);
    });
    _applyFilters();
  }

  void _changeCategory(Map<String, dynamic> expense) {
    // Show category selection dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Change Category'),
        content:
            Text('Category change functionality would be implemented here.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Save'),
          ),
        ],
      ),
    );
  }

  void _addNote(Map<String, dynamic> expense) {
    // Show note input dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Note'),
        content: TextField(
          decoration: InputDecoration(
            hintText: 'Enter note...',
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Save'),
          ),
        ],
      ),
    );
  }

  void _markRecurring(Map<String, dynamic> expense) {
    setState(() {
      expense['isRecurring'] = !(expense['isRecurring'] as bool);
    });
  }

  void _viewExpenseDetails(Map<String, dynamic> expense) {
    // Navigate to expense details screen or show details modal
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        height: 60.h,
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 12.w,
                height: 0.5.h,
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant
                      .withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              'Expense Details',
              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              '₹${(expense['amount'] as double).toStringAsFixed(2)}',
              style: AppTheme.lightTheme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppTheme.lightTheme.colorScheme.error,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              expense['description'] as String,
              style: AppTheme.lightTheme.textTheme.titleMedium,
            ),
            SizedBox(height: 2.h),
            Row(
              children: [
                CustomIconWidget(
                  iconName: expense['categoryIcon'] as String,
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 5.w,
                ),
                SizedBox(width: 2.w),
                Text(
                  expense['category'] as String,
                  style: AppTheme.lightTheme.textTheme.bodyLarge,
                ),
              ],
            ),
            SizedBox(height: 2.h),
            Text(
              'Date: ${(expense['date'] as DateTime).day}/${(expense['date'] as DateTime).month}/${(expense['date'] as DateTime).year}',
              style: AppTheme.lightTheme.textTheme.bodyMedium,
            ),
            if ((expense['note'] as String).isNotEmpty) ...[
              SizedBox(height: 2.h),
              Text(
                'Note: ${expense['note']}',
                style: AppTheme.lightTheme.textTheme.bodyMedium,
              ),
            ],
            if (expense['isRecurring'] as bool) ...[
              SizedBox(height: 2.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.secondary
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomIconWidget(
                      iconName: 'repeat',
                      color: AppTheme.lightTheme.colorScheme.secondary,
                      size: 4.w,
                    ),
                    SizedBox(width: 1.w),
                    Text(
                      'Recurring',
                      style:
                          AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

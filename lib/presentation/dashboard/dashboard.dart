import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../providers/user_provider.dart';
import '../../providers/expenses_provider.dart';
import '../../providers/categories_provider.dart';
import '../../providers/budgets_provider.dart';
import '../../providers/app_provider.dart';
import './widgets/balance_card_widget.dart';
import './widgets/countdown_timer_widget.dart';
import './widgets/fuel_gauge_widget.dart';
import './widgets/metrics_card_widget.dart';
import './widgets/recent_transactions_widget.dart';
import './widgets/upcoming_bills_widget.dart';

class Dashboard extends StatefulWidget {
  final int? userId;
  final Map<String, dynamic>? onboardingData;

  const Dashboard({
    Key? key,
    this.userId,
    this.onboardingData,
  }) : super(key: key);

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> with TickerProviderStateMixin {
  late TabController _tabController;

  bool _isPrivacyMode = false;
  bool _isRefreshing = false;
  int _spendingStreak = 5; // Mock value for now

  // Mock upcoming bills (can be enhanced later)
  List<Map<String, dynamic>> _upcomingBills = [
    {
      "id": 1,
      "name": "House Rent",
      "amount": 15000.0,
      "type": "Rent",
      "dueDate": DateTime.now().add(const Duration(days: 2)),
    },
    {
      "id": 2,
      "name": "Electricity Bill",
      "amount": 2800.0,
      "type": "Electricity",
      "dueDate": DateTime.now().add(const Duration(days: 5)),
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);

    // Initialize providers if userId is available
    if (widget.userId != null) {
      _initializeProviders();
    }

    // Handle onboarding data if available
    if (widget.onboardingData != null) {
      _handleOnboardingData();
    }
  }

  Future<void> _initializeProviders() async {
    await AppProvider.initializeProviders(context);
  }

  Future<void> _handleOnboardingData() async {
    if (widget.onboardingData == null || widget.userId == null) return;

    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final monthlySalary = widget.onboardingData!['monthlySalary'] as double?;
      final recurringBills = widget.onboardingData!['recurringBills'] as List<Map<String, dynamic>>?;

      if (monthlySalary != null) {
        // Update user profile with monthly salary
        await userProvider.updateUser(User(
          id: widget.userId?.toString(),
          name: userProvider.currentUser?.name,
          email: userProvider.currentUser?.email ?? '',
          phoneNumber: userProvider.currentUser?.phoneNumber,
          monthlySalary: monthlySalary,
          currentBalance: userProvider.currentUser?.currentBalance ?? monthlySalary,
          hasCompletedOnboarding: true,
          passwordHash: userProvider.currentUser?.passwordHash ?? '',
          createdAt: userProvider.currentUser?.createdAt ?? DateTime.now(),
        ));
      }

      // Handle recurring bills if needed
      if (recurringBills != null && recurringBills.isNotEmpty) {
        // TODO: Save recurring bills to database
        print('Recurring bills to save: $recurringBills');
      }
    } catch (e) {
      print('Error handling onboarding data: $e');
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }

  String _getCurrentDate() {
    final now = DateTime.now();
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${now.day} ${months[now.month - 1]}, ${now.year}';
  }

  Future<void> _refreshData() async {
    setState(() {
      _isRefreshing = true;
    });

    try {
      if (widget.userId != null) {
        final userId = widget.userId!;
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        final expensesProvider = Provider.of<ExpensesProvider>(context, listen: false);
        final categoriesProvider = Provider.of<CategoriesProvider>(context, listen: false);
        final budgetsProvider = Provider.of<BudgetsProvider>(context, listen: false);

        await Future.wait([
          userProvider.initializeUser(),
          expensesProvider.loadExpenses(),
          categoriesProvider.loadCategories(),
          budgetsProvider.loadBudgets(),
        ]);
      }
    } catch (e) {
      print('Error refreshing data: $e');
    } finally {
      setState(() {
        _isRefreshing = false;
      });
    }
  }

  void _togglePrivacyMode() {
    setState(() {
      _isPrivacyMode = !_isPrivacyMode;
    });
  }

  void _onTransactionTap(Expense expense) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 40.h,
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: EdgeInsets.all(5.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 10.w,
                height: 0.5.h,
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              'Transaction Details',
              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 3.h),
            _buildDetailRow('Description', expense.description),
            _buildDetailRow('Amount', '₹${expense.amount.toStringAsFixed(2)}'),
            _buildDetailRow('Category', expense.category?['name'] ?? 'Unknown'),
            _buildDetailRow('Date', _formatTransactionDate(expense.date)),
            if (expense.note?.isNotEmpty ?? false)
              _buildDetailRow('Note', expense.note!),
            SizedBox(height: 3.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/expense-history');
                    },
                    child: const Text('View All'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 2.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 25.w,
            child: Text(
              label,
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpensesTab() {
    return Consumer2<ExpensesProvider, CategoriesProvider>(
      builder: (context, expensesProvider, categoriesProvider, child) {
        if (expensesProvider.isLoading) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  color: AppTheme.lightTheme.colorScheme.primary,
                ),
                SizedBox(height: 2.h),
                Text(
                  'Loading expenses...',
                  style: AppTheme.lightTheme.textTheme.bodyMedium,
                ),
              ],
            ),
          );
        }

        final expenses = expensesProvider.expenses;
        final categories = categoriesProvider.categories;

        if (expenses.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomIconWidget(
                  iconName: 'receipt_long',
                  color: AppTheme.lightTheme.colorScheme.outline,
                  size: 64,
                ),
                SizedBox(height: 2.h),
                Text(
                  'No expenses yet',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 1.h),
                Text(
                  'Add your first expense to get started',
                  style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 3.h),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/add-expense'),
                  icon: CustomIconWidget(
                    iconName: 'add',
                    color: AppTheme.lightTheme.colorScheme.onPrimary,
                    size: 20,
                  ),
                  label: Text(
                    'Add Expense',
                    style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.lightTheme.colorScheme.primary,
                    padding: EdgeInsets.symmetric(
                      horizontal: 6.w,
                      vertical: 2.h,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(5.w),
          itemCount: expenses.length,
          itemBuilder: (context, index) {
            final expense = expenses[index];
            final category = categories.firstWhere(
              (cat) => cat.name == expense.category?['name'],
              orElse: () => Category(
                userId: expense.userId,
                name: expense.category?['name'] ?? 'Unknown',
                iconName: 'category',
                colorHex: '#9E9E9E',
              ),
            );

            return Card(
              margin: EdgeInsets.only(bottom: 2.h),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                contentPadding: EdgeInsets.all(4.w),
                leading: Container(
                  width: 12.w,
                  height: 12.w,
                  decoration: BoxDecoration(
                    color: Color(int.parse(category.colorHex.replaceFirst('#', '0xFF'))),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: CustomIconWidget(
                    iconName: category.iconName,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                title: Text(
                  expense.description,
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 0.5.h),
                    Text(
                      '${expense.category?['name'] ?? 'Unknown'} • ${expense.date.day}/${expense.date.month}/${expense.date.year}',
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (expense.note != null && expense.note!.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(top: 0.5.h),
                        child: Text(
                          expense.note!,
                          style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
                trailing: Text(
                  '₹${expense.amount.toStringAsFixed(0)}',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.lightTheme.colorScheme.primary,
                  ),
                ),
                onTap: () {
                  // TODO: Navigate to expense details/edit
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBillsTab() {
    return Consumer<BudgetsProvider>(
      builder: (context, budgetsProvider, child) {
        if (budgetsProvider.isLoading) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  color: AppTheme.lightTheme.colorScheme.primary,
                ),
                SizedBox(height: 2.h),
                Text(
                  'Loading bills...',
                  style: AppTheme.lightTheme.textTheme.bodyMedium,
                ),
              ],
            ),
          );
        }

        final budgets = budgetsProvider.budgets;
        final upcomingBills = budgets.where((budget) {
          final now = DateTime.now();
          final daysUntilDue = budget.endDate.difference(now).inDays;
          return daysUntilDue <= 7 && daysUntilDue >= 0;
        }).toList();

        if (upcomingBills.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomIconWidget(
                  iconName: 'event_note',
                  color: AppTheme.lightTheme.colorScheme.outline,
                  size: 64,
                ),
                SizedBox(height: 2.h),
                Text(
                  'No upcoming bills',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 1.h),
                Text(
                  'Your budget due dates will appear here',
                  style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 3.h),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/budget-list'),
                  icon: CustomIconWidget(
                    iconName: 'add',
                    color: AppTheme.lightTheme.colorScheme.onPrimary,
                    size: 20,
                  ),
                  label: Text(
                    'Create Budget',
                    style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.lightTheme.colorScheme.primary,
                    padding: EdgeInsets.symmetric(
                      horizontal: 6.w,
                      vertical: 2.h,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(5.w),
          itemCount: upcomingBills.length,
          itemBuilder: (context, index) {
            final budget = upcomingBills[index];
            final daysUntilDue = budget.endDate.difference(DateTime.now()).inDays;
            final isOverdue = daysUntilDue < 0;

            return Card(
              margin: EdgeInsets.only(bottom: 2.h),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                contentPadding: EdgeInsets.all(4.w),
                leading: Container(
                  width: 12.w,
                  height: 12.w,
                  decoration: BoxDecoration(
                    color: isOverdue
                        ? AppTheme.lightTheme.colorScheme.error
                        : daysUntilDue <= 1
                            ? AppTheme.lightTheme.colorScheme.tertiary
                            : AppTheme.lightTheme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: CustomIconWidget(
                    iconName: 'event',
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                title: Text(
                  budget.name,
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isOverdue ? AppTheme.lightTheme.colorScheme.error : null,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 0.5.h),
                    Text(
                      '₹${budget.amount.toStringAsFixed(0)} • ${budget.category}',
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      isOverdue
                          ? '${daysUntilDue.abs()} days overdue'
                          : daysUntilDue == 0
                              ? 'Due today'
                              : 'Due in $daysUntilDue days',
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isOverdue
                            ? AppTheme.lightTheme.colorScheme.error
                            : daysUntilDue <= 1
                                ? AppTheme.lightTheme.colorScheme.tertiary
                                : AppTheme.lightTheme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${budget.usagePercentage.toInt()}%',
                      style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: budget.usagePercentage > 100
                            ? AppTheme.lightTheme.colorScheme.error
                            : budget.usagePercentage > 80
                                ? AppTheme.lightTheme.colorScheme.tertiary
                                : AppTheme.lightTheme.colorScheme.primary,
                      ),
                    ),
                    Text(
                      'spent',
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                onTap: () => Navigator.pushNamed(context, '/budget-list'),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildInsightsTab() {
    return Consumer2<ExpensesProvider, CategoriesProvider>(
      builder: (context, expensesProvider, categoriesProvider, child) {
        if (expensesProvider.isLoading || categoriesProvider.isLoading) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  color: AppTheme.lightTheme.colorScheme.primary,
                ),
                SizedBox(height: 2.h),
                Text(
                  'Loading insights...',
                  style: AppTheme.lightTheme.textTheme.bodyMedium,
                ),
              ],
            ),
          );
        }

        final expenses = expensesProvider.expenses;
        final categories = categoriesProvider.categories;

        if (expenses.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomIconWidget(
                  iconName: 'insights',
                  color: AppTheme.lightTheme.colorScheme.outline,
                  size: 64,
                ),
                SizedBox(height: 2.h),
                Text(
                  'No insights yet',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 1.h),
                Text(
                  'Add some expenses to see your spending insights',
                  style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        // Calculate category totals
        final categoryTotals = <String, double>{};
        for (final expense in expenses) {
          final categoryName = expense.category?['name'] ?? 'Unknown';
          categoryTotals[categoryName] = (categoryTotals[categoryName] ?? 0) + expense.amount;
        }

        // Sort categories by spending
        final sortedCategories = categoryTotals.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        // Calculate spending trends (simple mock for now)
        final totalSpent = expenses.fold<double>(0, (sum, expense) => sum + expense.amount);
        final avgDaily = totalSpent / 30; // Rough estimate

        return SingleChildScrollView(
          padding: EdgeInsets.all(5.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Spending Overview
              Text(
                'Spending Overview',
                style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 2.h),

              Row(
                children: [
                  Expanded(
                    child: _buildInsightCard(
                      title: 'Total Spent',
                      value: '₹${totalSpent.toStringAsFixed(0)}',
                      subtitle: 'This month',
                      icon: 'trending_up',
                      color: AppTheme.lightTheme.colorScheme.primary,
                    ),
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: _buildInsightCard(
                      title: 'Daily Average',
                      value: '₹${avgDaily.toStringAsFixed(0)}',
                      subtitle: 'Per day',
                      icon: 'schedule',
                      color: AppTheme.lightTheme.colorScheme.secondary,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 4.h),

              // Top Spending Categories
              Text(
                'Top Spending Categories',
                style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 2.h),

              ...sortedCategories.take(5).map((entry) {
                final category = categories.firstWhere(
                  (cat) => cat.name == entry.key,
                  orElse: () => Category(
                    userId: '1',
                    name: entry.key,
                    iconName: 'category',
                    colorHex: '#9E9E9E',
                  ),
                );

                final percentage = (entry.value / totalSpent) * 100;

                return Container(
                  margin: EdgeInsets.only(bottom: 2.h),
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.lightTheme.colorScheme.shadow.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 10.w,
                        height: 10.w,
                        decoration: BoxDecoration(
                          color: Color(int.parse(category.colorHex.replaceFirst('#', '0xFF'))),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: CustomIconWidget(
                          iconName: category.iconName,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.key,
                              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${percentage.toStringAsFixed(1)}% of total spending',
                              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '₹${entry.value.toStringAsFixed(0)}',
                        style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.lightTheme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                );
              }),

              SizedBox(height: 4.h),

              // Recent Activity
              Text(
                'Recent Activity',
                style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 2.h),

              ...expenses.take(3).map((expense) {
                final category = categories.firstWhere(
                  (cat) => cat.name == expense.category?['name'],
                  orElse: () => Category(
                    userId: expense.userId,
                    name: expense.category?['name'] ?? 'Unknown',
                    iconName: 'category',
                    colorHex: '#9E9E9E',
                  ),
                );

                return Container(
                  margin: EdgeInsets.only(bottom: 1.5.h),
                  padding: EdgeInsets.all(3.w),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8.w,
                        height: 8.w,
                        decoration: BoxDecoration(
                          color: Color(int.parse(category.colorHex.replaceFirst('#', '0xFF'))),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: CustomIconWidget(
                          iconName: category.iconName,
                          color: Colors.white,
                          size: 12,
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: Text(
                          expense.description,
                          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '₹${expense.amount.toStringAsFixed(0)}',
                        style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.lightTheme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInsightCard({
    required String title,
    required String value,
    required String subtitle,
    required String icon,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.colorScheme.shadow.withOpacity(0.1),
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
                iconName: icon,
                color: color,
                size: 20,
              ),
              SizedBox(width: 2.w),
              Text(
                title,
                style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),
          Text(
            value,
            style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            subtitle,
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    switch (_tabController.index) {
      case 0: // Dashboard
        return FloatingActionButton.extended(
          onPressed: () => Navigator.pushNamed(context, '/add-expense'),
          icon: CustomIconWidget(
            iconName: 'add',
            color: AppTheme.lightTheme.colorScheme.onTertiary,
            size: 24,
          ),
          label: Text(
            'Add Expense',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onTertiary,
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
        );
      case 1: // Expenses
        return FloatingActionButton.extended(
          onPressed: () => Navigator.pushNamed(context, '/add-expense'),
          icon: CustomIconWidget(
            iconName: 'receipt',
            color: AppTheme.lightTheme.colorScheme.onSecondary,
            size: 24,
          ),
          label: Text(
            'Quick Add',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
        );
      case 2: // Bills
        return FloatingActionButton(
          onPressed: () => Navigator.pushNamed(context, '/add-expense'),
          backgroundColor: AppTheme.lightTheme.colorScheme.error,
          child: CustomIconWidget(
            iconName: 'add',
            color: AppTheme.lightTheme.colorScheme.onError,
            size: 24,
          ),
        );
      default:
        return Container(); // No FAB for Insights tab
    }
  }

  String _formatTransactionDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} at ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  int _calculateDaysRemaining(User? user) {
    if (user == null) return 30;

    final now = DateTime.now();
    final nextMonth = DateTime(now.year, now.month + 1, 1);
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final daysPassed = now.day;
    return daysInMonth - daysPassed;
  }

  Widget _buildDashboardContent() {
    return Consumer4<UserProvider, ExpensesProvider, CategoriesProvider, BudgetsProvider>(
      builder: (context, userProvider, expensesProvider, categoriesProvider, budgetsProvider, child) {
        if (userProvider.isLoading || expensesProvider.isLoading) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  color: AppTheme.lightTheme.colorScheme.primary,
                ),
                SizedBox(height: 2.h),
                Text(
                  'Loading your financial data...',
                  style: AppTheme.lightTheme.textTheme.bodyMedium,
                ),
              ],
            ),
          );
        }

        final currentUser = userProvider.currentUser;
        final recentExpenses = expensesProvider.recentExpenses;
        final totalSpent = expensesProvider.totalSpentThisMonth;
        final totalSalary = currentUser?.monthlySalary ?? 0.0;
        final currentBalance = currentUser?.currentBalance ?? 0.0;
        final daysRemaining = _calculateDaysRemaining(currentUser);

        return RefreshIndicator(
          onRefresh: _refreshData,
          color: AppTheme.lightTheme.colorScheme.primary,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(5.w),
            child: Column(
              children: [
                // Header Section
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(5.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getGreeting(),
                            style: AppTheme.lightTheme.textTheme.headlineSmall
                                ?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 0.5.h),
                          Text(
                            _getCurrentDate(),
                            style:
                                AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                              color:
                                  AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          switch (value) {
                            case 'insights':
                              Navigator.pushNamed(context, '/financial-insights');
                              break;
                            case 'sms_demo':
                              Navigator.pushNamed(context, '/sms-demo');
                              break;
                            case 'budgets':
                              Navigator.pushNamed(context, '/budget-list');
                              break;
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'insights',
                            child: Row(
                              children: [
                                CustomIconWidget(
                                  iconName: 'analytics',
                                  color: AppTheme.lightTheme.colorScheme.primary,
                                  size: 20,
                                ),
                                SizedBox(width: 3.w),
                                Text('Financial Insights'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'sms_demo',
                            child: Row(
                              children: [
                                CustomIconWidget(
                                  iconName: 'sms',
                                  color: AppTheme.lightTheme.colorScheme.secondary,
                                  size: 20,
                                ),
                                SizedBox(width: 3.w),
                                Text('SMS Parser Demo'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'budgets',
                            child: Row(
                              children: [
                                CustomIconWidget(
                                  iconName: 'account_balance_wallet',
                                  color: AppTheme.lightTheme.colorScheme.tertiary,
                                  size: 20,
                                ),
                                SizedBox(width: 3.w),
                                Text('Budgets'),
                              ],
                            ),
                          ),
                        ],
                        child: CustomIconWidget(
                          iconName: 'settings',
                          color: AppTheme.lightTheme.colorScheme.onSurface,
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                ),

                // Fuel Gauge Section
                FuelGaugeWidget(
                  currentBalance: currentBalance,
                  totalSalary: totalSalary,
                  daysRemaining: daysRemaining,
                ),
                SizedBox(height: 3.h),

                // Balance Card
                BalanceCardWidget(
                  currentBalance: currentBalance,
                  isPrivacyMode: _isPrivacyMode,
                  onTogglePrivacy: _togglePrivacyMode,
                ),
                SizedBox(height: 3.h),

                // Countdown Timer
                CountdownTimerWidget(
                  daysRemaining: daysRemaining,
                ),
                SizedBox(height: 3.h),

                // Metrics Cards Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    MetricsCardWidget(
                      title: 'Total Spent',
                      value: '₹${(totalSpent / 1000).toStringAsFixed(1)}K',
                      subtitle: 'This month',
                      icon: Icons.trending_up,
                      color: AppTheme.lightTheme.colorScheme.error,
                      onTap: () =>
                          Navigator.pushNamed(context, '/expense-history'),
                    ),
                    MetricsCardWidget(
                      title: 'Spending Streak',
                      value: '$_spendingStreak days',
                      subtitle: 'Under budget',
                      icon: Icons.local_fire_department,
                      color: AppTheme.lightTheme.colorScheme.secondary,
                    ),
                  ],
                ),
                SizedBox(height: 3.h),

                // Recent Transactions
                RecentTransactionsWidget(
                  transactions: recentExpenses.map((expense) => {
                    "id": expense.id,
                    "description": expense.description,
                    "amount": expense.amount,
                    "category": expense.category?['name'] ?? 'Unknown',
                    "date": expense.date,
                  }).toList(),
                  onTransactionTap: (Map<String, dynamic> transaction) {
                    // Find the corresponding Expense object
                    final expense = recentExpenses.firstWhere(
                      (e) => e.id == transaction["id"],
                      orElse: () => Expense(
                        userId: widget.userId?.toString() ?? '1',
                        categoryId: transaction["category"]?['id'] ?? '',
                        description: transaction["description"],
                        amount: transaction["amount"],
                        category: transaction["category"],
                        date: transaction["date"],
                      ),
                    );
                    _onTransactionTap(expense);
                  },
                ),
                SizedBox(height: 3.h),

                // Upcoming Bills
                UpcomingBillsWidget(
                  upcomingBills: _upcomingBills,
                  onViewAll: () =>
                      Navigator.pushNamed(context, '/financial-insights'),
                ),
                SizedBox(height: 10.h), // Extra space for FAB
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Tab Bar
            Container(
              margin: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: AppTheme.cardShadow,
              ),
              child: TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'Dashboard'),
                  Tab(text: 'Expenses'),
                  Tab(text: 'Bills'),
                  Tab(text: 'Insights'),
                ],
                labelStyle: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelStyle:
                    AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w400,
                ),
                indicator: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                labelColor: AppTheme.lightTheme.colorScheme.onPrimary,
                unselectedLabelColor:
                    AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                dividerColor: Colors.transparent,
              ),
            ),

            // Tab Bar View
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildDashboardContent(),
                  _buildExpensesTab(),
                  _buildBillsTab(),
                  _buildInsightsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFloatingActionButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

}

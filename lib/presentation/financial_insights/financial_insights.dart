import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/ai_suggestions_card.dart';
import './widgets/category_breakdown_card.dart';
import './widgets/gamification_card.dart';
import './widgets/spending_pattern_card.dart';
import './widgets/spending_velocity_card.dart';

class FinancialInsights extends StatefulWidget {
  @override
  State<FinancialInsights> createState() => _FinancialInsightsState();
}

class _FinancialInsightsState extends State<FinancialInsights>
    with TickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;

  // Mock data for financial insights
  final List<Map<String, dynamic>> _spendingData = [
    {
      "week": 1,
      "amount": 15000,
      "date": "Week 1",
    },
    {
      "week": 2,
      "amount": 18500,
      "date": "Week 2",
    },
    {
      "week": 3,
      "amount": 12000,
      "date": "Week 3",
    },
    {
      "week": 4,
      "amount": 8200,
      "date": "Week 4",
    },
  ];

  final List<Map<String, dynamic>> _categoryData = [
    {
      "category": "Food & Dining",
      "amount": 12500,
      "percentage": 23.5,
      "transactions": 45,
    },
    {
      "category": "Transportation",
      "amount": 8200,
      "percentage": 15.4,
      "transactions": 28,
    },
    {
      "category": "Shopping",
      "amount": 15600,
      "percentage": 29.3,
      "transactions": 18,
    },
    {
      "category": "Entertainment",
      "amount": 6800,
      "percentage": 12.8,
      "transactions": 12,
    },
    {
      "category": "Bills & Utilities",
      "amount": 7200,
      "percentage": 13.5,
      "transactions": 8,
    },
    {
      "category": "Groceries",
      "amount": 2900,
      "percentage": 5.5,
      "transactions": 15,
    },
  ];

  final List<Map<String, dynamic>> _aiSuggestions = [
    {
      "type": "save",
      "title": "Reduce Dining Out",
      "description":
          "You've spent ₹12,500 on dining this month. Consider cooking at home 3 more days per week to save money.",
      "amount": 2000,
      "daysImpact": 3,
      "category": "Food & Dining",
    },
    {
      "type": "invest",
      "title": "SIP Investment",
      "description":
          "You have ₹5,000 surplus this month. Start a systematic investment plan for long-term wealth building.",
      "amount": 5000,
      "daysImpact": 7,
      "category": "Investment",
    },
    {
      "type": "emergency",
      "title": "Emergency Buffer",
      "description":
          "Build an emergency fund of ₹10,000 to handle unexpected expenses without affecting your monthly budget.",
      "amount": 10000,
      "daysImpact": 15,
      "category": "Emergency Fund",
    },
    {
      "type": "hobby",
      "title": "Hobby Allocation",
      "description":
          "Allocate ₹1,500 monthly for hobbies and personal interests to maintain work-life balance.",
      "amount": 1500,
      "daysImpact": 2,
      "category": "Personal Development",
    },
  ];

  final List<Map<String, dynamic>> _achievements = [
    {
      "title": "Budget Master",
      "description": "Stay under budget for 7 days",
      "unlocked": true,
      "icon": "star",
    },
    {
      "title": "Savings Hero",
      "description": "Save ₹5,000 in a month",
      "unlocked": true,
      "icon": "savings",
    },
    {
      "title": "Expense Tracker",
      "description": "Log expenses for 30 days",
      "unlocked": false,
      "icon": "track_changes",
    },
    {
      "title": "Investment Guru",
      "description": "Make first investment",
      "unlocked": false,
      "icon": "trending_up",
    },
  ];

  final Map<String, dynamic> _currentChallenge = {
    "title": "No Dining Out Week",
    "description": "Avoid dining out for 7 consecutive days and save ₹1,500",
    "progress": 0.6,
    "reward": "₹100 cashback",
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        onRefresh: _refreshInsights,
        color: AppTheme.lightTheme.colorScheme.primary,
        child: Column(
          children: [
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildInsightsTab(),
                  _buildAnalyticsTab(),
                  _buildRecommendationsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      elevation: 0,
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: CustomIconWidget(
          iconName: 'arrow_back',
          color: AppTheme.lightTheme.colorScheme.onSurface,
          size: 24,
        ),
      ),
      title: Text(
        'Financial Insights',
        style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        IconButton(
          onPressed: _shareReport,
          icon: CustomIconWidget(
            iconName: 'share',
            color: AppTheme.lightTheme.colorScheme.primary,
            size: 24,
          ),
        ),
        IconButton(
          onPressed: () => _showFilterBottomSheet(context),
          icon: CustomIconWidget(
            iconName: 'filter_list',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 24,
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: AppTheme.lightTheme.colorScheme.surface,
      child: TabBar(
        controller: _tabController,
        labelColor: AppTheme.lightTheme.colorScheme.primary,
        unselectedLabelColor:
            AppTheme.lightTheme.colorScheme.onSurface.withValues(alpha: 0.6),
        indicatorColor: AppTheme.lightTheme.colorScheme.primary,
        indicatorWeight: 3,
        labelStyle: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle:
            AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w400,
        ),
        tabs: [
          Tab(text: 'Insights'),
          Tab(text: 'Analytics'),
          Tab(text: 'AI Tips'),
        ],
      ),
    );
  }

  Widget _buildInsightsTab() {
    return SingleChildScrollView(
      physics: AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          SizedBox(height: 2.h),
          SpendingPatternCard(spendingData: _spendingData),
          SpendingVelocityCard(
            currentBurnRate: 1250.0,
            historicalAverage: 1100.0,
            daysRemaining: 18,
          ),
          CategoryBreakdownCard(
            categoryData: _categoryData,
            onCategoryTap: _showCategoryDetails,
          ),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget _buildAnalyticsTab() {
    return SingleChildScrollView(
      physics: AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          SizedBox(height: 2.h),
          CategoryBreakdownCard(
            categoryData: _categoryData,
            onCategoryTap: _showCategoryDetails,
          ),
          SpendingPatternCard(spendingData: _spendingData),
          _buildMonthlyComparisonCard(),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget _buildRecommendationsTab() {
    return SingleChildScrollView(
      physics: AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          SizedBox(height: 2.h),
          AiSuggestionsCard(
            suggestions: _aiSuggestions,
            onImplementSuggestion: _implementSuggestion,
          ),
          GamificationCard(
            achievements: _achievements,
            currentChallenge: _currentChallenge,
            spendingStreak: 12,
          ),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget _buildMonthlyComparisonCard() {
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
                'Monthly Comparison',
                style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              CustomIconWidget(
                iconName: 'compare_arrows',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 24,
              ),
            ],
          ),
          SizedBox(height: 3.h),
          Row(
            children: [
              Expanded(
                child: _buildComparisonItem(
                  'This Month',
                  '₹53,200',
                  '+12%',
                  Colors.red,
                  'trending_up',
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: _buildComparisonItem(
                  'Last Month',
                  '₹47,500',
                  'Baseline',
                  Colors.grey[600]!,
                  'remove',
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: _buildComparisonItem(
                  'Average',
                  '₹49,800',
                  '-7%',
                  Colors.green,
                  'trending_down',
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: _buildComparisonItem(
                  'Best Month',
                  '₹42,100',
                  '-21%',
                  Colors.green,
                  'star',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonItem(String title, String amount, String change,
      Color color, String iconName) {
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
            amount,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          Text(
            change,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _refreshInsights() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    await Future.delayed(Duration(seconds: 2));

    setState(() {
      _isLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Insights updated successfully'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _shareReport() {
    HapticFeedback.lightImpact();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              'Share Financial Report',
              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 3.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildShareOption('PDF Report', 'picture_as_pdf', Colors.red),
                _buildShareOption('CSV Data', 'table_chart', Colors.green),
                _buildShareOption('Summary', 'summarize', Colors.blue),
              ],
            ),
            SizedBox(height: 3.h),
          ],
        ),
      ),
    );
  }

  Widget _buildShareOption(String title, String iconName, Color color) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$title export started'),
            backgroundColor: color,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: CustomIconWidget(
              iconName: iconName,
              color: color,
              size: 24,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            title,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: 50.h,
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
              margin: EdgeInsets.only(left: 38.w, bottom: 3.h),
            ),
            Text(
              'Filter Insights',
              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              'Time Period',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 2.h),
            Wrap(
              spacing: 2.w,
              children:
                  ['Last 7 days', 'Last 30 days', 'Last 3 months', 'Last year']
                      .map((period) => FilterChip(
                            label: Text(period),
                            selected: period == 'Last 30 days',
                            onSelected: (selected) {},
                          ))
                      .toList(),
            ),
            SizedBox(height: 3.h),
            Text(
              'Categories',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 2.h),
            Wrap(
              spacing: 2.w,
              children: ['All', 'Food', 'Transport', 'Shopping', 'Bills']
                  .map((category) => FilterChip(
                        label: Text(category),
                        selected: category == 'All',
                        onSelected: (selected) {},
                      ))
                  .toList(),
            ),
            Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Reset'),
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Apply'),
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  void _showCategoryDetails(Map<String, dynamic> category) {
    HapticFeedback.lightImpact();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: 60.h,
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
              margin: EdgeInsets.only(left: 38.w, bottom: 3.h),
            ),
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(3.w),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.primary
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: CustomIconWidget(
                    iconName: 'category',
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 24,
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category['category'] as String,
                        style:
                            AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${category['transactions']} transactions',
                        style:
                            AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '₹${category['amount']}',
                  style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.lightTheme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            SizedBox(height: 3.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Percentage of Total',
                        style: AppTheme.lightTheme.textTheme.bodyMedium,
                      ),
                      Text(
                        '${category['percentage']}%',
                        style:
                            AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 1.h),
                  LinearProgressIndicator(
                    value: (category['percentage'] as double) / 100,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppTheme.lightTheme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              'Recent Transactions',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 2.h),
            Expanded(
              child: ListView.separated(
                itemCount: 5,
                separatorBuilder: (context, index) => Divider(),
                itemBuilder: (context, index) {
                  return ListTile(
                    leading: Container(
                      padding: EdgeInsets.all(2.w),
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.primary
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: CustomIconWidget(
                        iconName: 'receipt',
                        color: AppTheme.lightTheme.colorScheme.primary,
                        size: 20,
                      ),
                    ),
                    title: Text('Transaction ${index + 1}'),
                    subtitle: Text('Dec ${25 - index}, 2024'),
                    trailing: Text(
                      '-₹${(500 + index * 200)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.red,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _implementSuggestion(Map<String, dynamic> suggestion) {
    HapticFeedback.lightImpact();

    String title = suggestion['title'] as String;
    double amount = (suggestion['amount'] as num).toDouble();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Implement Suggestion'),
        content: Text(
            'Are you sure you want to implement "$title" and allocate ₹${amount.toStringAsFixed(0)}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Suggestion implemented successfully!'),
                  backgroundColor: Colors.green,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: Text('Implement'),
          ),
        ],
      ),
    );
  }
}

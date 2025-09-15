import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../theme/app_theme.dart';
import './widgets/feature_preview_widget.dart';
import './widgets/fuel_gauge_demo_widget.dart';
import './widgets/recurring_bills_widget.dart';
import './widgets/salary_input_widget.dart';
import './widgets/success_animation_widget.dart';

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({Key? key}) : super(key: key);

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow>
    with TickerProviderStateMixin {
  int? _userId;
  late PageController _pageController;
  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

  int _currentPage = 0;
  double _monthlySalary = 0.0;
  List<Map<String, dynamic>> _recurringBills = [];
  bool _canProceed = false;
  bool _showSkip = false;

  final List<String> _pageHeaders = [
    'Welcome to FuelWallet',
    'Smart Features',
    'Monthly Salary',
    'Recurring Bills',
  ];

  final List<String> _pageSubtitles = [
    'Track your money like fuel in a tank',
    'Automated expense tracking made simple',
    'Let\'s set up your financial foundation',
    'Automate your monthly deductions',
  ];

  @override
  void initState() {
    super.initState();

    // Get userId from route arguments
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is int) {
        setState(() {
          _userId = args;
        });
      }
    });

    _pageController = PageController();
    _progressController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOut),
    );

    // Show skip after first page
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _showSkip = true);
      }
    });
  }

  void _nextPage() {
    if (_currentPage < 3) {
      HapticFeedback.lightImpact();
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      HapticFeedback.lightImpact();
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _skipToEnd() {
    HapticFeedback.mediumImpact();
    _pageController.animateToPage(
      3,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  void _completeOnboarding() async {
    try {
      // Save onboarding data
      // Note: We need to get the current user from the auth service
      // For now, we'll update the user profile when we have the user context

      // Mark onboarding as completed
      // This will be done when we have access to the user provider

      // Show success animation
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => SuccessAnimationWidget(
          onComplete: () async {
            Navigator.of(context).pop();

            // Navigate to dashboard with onboarding data
            Navigator.pushReplacementNamed(
              context,
              '/dashboard',
              arguments: {
                'userId': _userId,
                'monthlySalary': _monthlySalary,
                'recurringBills': _recurringBills,
              },
            );
          },
        ),
      );
    } catch (e) {
      print('Error completing onboarding: $e');
      // Still navigate even if saving fails
      Navigator.pushReplacementNamed(context, '/dashboard');
    }
  }

  void _updateCanProceed() {
    setState(() {
      switch (_currentPage) {
        case 0:
        case 1:
          _canProceed = true;
          break;
        case 2:
          _canProceed = _monthlySalary >= 15000 && _monthlySalary <= 1000000;
          break;
        case 3:
          _canProceed = true; // Bills are optional
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header with progress and skip
            _buildHeader(),

            // Page content
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                  // Schedule the update for the next frame to avoid calling setState during build
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _updateCanProceed();
                    _progressController.animateTo((index + 1) / 4);
                  });
                },
                children: [
                  _buildWelcomePage(),
                  _buildFeaturesPage(),
                  _buildSalaryPage(),
                  _buildBillsPage(),
                ],
              ),
            ),

            // Navigation buttons
            _buildNavigationButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(4.w),
      child: Column(
        children: [
          // Progress bar and skip button
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 0.5.h,
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.outline
                        .withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: AnimatedBuilder(
                    animation: _progressAnimation,
                    builder: (context, child) {
                      return FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: _progressAnimation.value,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppTheme.lightTheme.colorScheme.primary,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              if (_showSkip && _currentPage < 3) ...[
                SizedBox(width: 4.w),
                GestureDetector(
                  onTap: _skipToEnd,
                  child: Text(
                    'Skip',
                    style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ],
          ),

          SizedBox(height: 3.h),

          // Page title
          Text(
            _pageHeaders[_currentPage],
            style: AppTheme.lightTheme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.lightTheme.colorScheme.primary,
            ),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: 1.h),

          Text(
            _pageSubtitles[_currentPage],
            style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomePage() {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Column(
        children: [
          SizedBox(height: 4.h),
          const FuelGaugeDemoWidget(),
          SizedBox(height: 4.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Text(
              'Think of your salary as fuel in a tank. Every expense drains the fuel, and we show you exactly how many days your money will last.',
              style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturesPage() {
    return const SingleChildScrollView(
      child: FeaturePreviewWidget(),
    );
  }

  Widget _buildSalaryPage() {
    return SingleChildScrollView(
      child: SalaryInputWidget(
        onSalaryChanged: (salary) {
          _monthlySalary = salary;
          _updateCanProceed();
        },
        initialSalary: _monthlySalary > 0 ? _monthlySalary : null,
      ),
    );
  }

  Widget _buildBillsPage() {
    return SingleChildScrollView(
      child: RecurringBillsWidget(
        onBillsChanged: (bills) {
          _recurringBills = bills;
          _updateCanProceed();
        },
        initialBills: _recurringBills.isNotEmpty ? _recurringBills : null,
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: EdgeInsets.all(4.w),
      child: Row(
        children: [
          // Back button
          if (_currentPage > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: _previousPage,
                child: Text('Back'),
              ),
            ),

          if (_currentPage > 0) SizedBox(width: 4.w),

          // Next/Complete button
          Expanded(
            flex: _currentPage == 0 ? 1 : 2,
            child: ElevatedButton(
              onPressed: _canProceed ? _nextPage : null,
              child: Text(
                _currentPage == 3 ? 'Start Tracking' : 'Next',
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _progressController.dispose();
    super.dispose();
  }
}

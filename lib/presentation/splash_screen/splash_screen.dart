import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../services/auth_service.dart';
import './widgets/background_gradient_widget.dart';
import './widgets/fuel_gauge_logo_widget.dart';
import './widgets/loading_indicator_widget.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  final AuthService _authService = AuthService();

  double _loadingProgress = 0.0;
  String _currentTask = 'Initializing...';
  bool _isInitialized = false;
  bool _hasError = false;

  User? _currentUser;
  int? _userId;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startInitialization();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _fadeController.forward();
  }

  Future<void> _startInitialization() async {
    try {
      // Set system UI overlay style
      SystemChrome.setSystemUIOverlayStyle(
        SystemUiOverlayStyle(
          statusBarColor: AppTheme.lightTheme.colorScheme.primary,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: AppTheme.lightTheme.colorScheme.primary,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
      );

      await _performInitializationTasks();

      if (!_hasError) {
        await _navigateToNextScreen();
      }
    } catch (e) {
      setState(() {
        _hasError = true;
        _currentTask = 'Initialization failed';
      });
      _showRetryOption();
    }
  }

  Future<void> _performInitializationTasks() async {
    final tasks = [
      {'name': 'Checking authentication...', 'duration': 600},
      {'name': 'Loading user data...', 'duration': 500},
      {'name': 'Loading salary data...', 'duration': 400},
      {'name': 'Calculating current balance...', 'duration': 500},
      {'name': 'Preparing expense history...', 'duration': 400},
      {'name': 'Finalizing setup...', 'duration': 300},
    ];

    try {
      for (int i = 0; i < tasks.length; i++) {
        if (mounted) {
          setState(() {
            _currentTask = tasks[i]['name'] as String;
            _loadingProgress = (i + 1) / tasks.length;
          });
        }

        // Perform actual initialization work
        switch (i) {
          case 0: // Authentication check
            await _checkAuthentication();
            break;
          case 1: // Load user data
            await _loadUserData();
            break;
          case 2: // Load salary data
            await _loadSalaryData();
            break;
          case 3: // Calculate current balance
            await _calculateBalance();
            break;
          case 4: // Prepare expense history
            await _prepareExpenseHistory();
            break;
          case 5: // Final setup
            await Future.delayed(const Duration(milliseconds: 300));
            break;
        }

        // Simulate potential network timeout (for demo purposes)
        if (i == 2 && DateTime.now().millisecondsSinceEpoch % 10 == 0) {
          throw Exception('Network timeout');
        }
      }

      if (mounted) {
        setState(() {
          _isInitialized = true;
          _currentTask = 'Ready!';
        });
      }

      // Add haptic feedback
      HapticFeedback.lightImpact();
    } catch (e) {
      print('Initialization error: $e');
      throw e; // Re-throw to be handled by caller
    }
  }

  Future<void> _checkAuthentication() async {
    try {
      // Try to auto-login with existing session
      final autoLoginResult = await _authService.tryAutoLogin();

      if (autoLoginResult['success'] == true) {
        // User is already logged in
        _currentUser = autoLoginResult['user'];
        _userId = autoLoginResult['userId'];
        return;
      }

      // No existing session - user needs to login/register
      // Don't create demo user automatically
      _currentUser = null;
      _userId = null;
    } catch (e) {
      print('Error in authentication check: $e');
      _currentUser = null;
      _userId = null;
    }
  }

  Future<void> _loadUserData() async {
    if (_userId != null) {
      _currentUser = await _authService.getCurrentUser();
    }
  }

  Future<void> _loadSalaryData() async {
    // Salary data is already loaded with user
    await Future.delayed(const Duration(milliseconds: 200));
  }

  Future<void> _calculateBalance() async {
    // Balance is already loaded with user
    await Future.delayed(const Duration(milliseconds: 200));
  }

  Future<void> _prepareExpenseHistory() async {
    // Ensure expense data is ready
    await Future.delayed(const Duration(milliseconds: 200));
  }

  Future<void> _navigateToNextScreen() async {
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    String nextRoute;

    // Check if user is authenticated
    if (_currentUser == null || _userId == null) {
      // No authenticated user - go to login
      nextRoute = '/login';
    } else {
      // User is authenticated - check onboarding status
      final bool hasCompletedOnboarding = _currentUser?.hasCompletedOnboarding ?? false;
      final double? monthlySalary = _currentUser?.monthlySalary;

      if (!hasCompletedOnboarding ||
          monthlySalary == null ||
          monthlySalary <= 0) {
        nextRoute = '/onboarding-flow';
      } else {
        nextRoute = '/dashboard';
      }
    }

    // Smooth fade transition
    await _fadeController.reverse();

    if (mounted) {
      Navigator.pushReplacementNamed(
        context,
        nextRoute,
        arguments: _userId, // Pass user ID to next screen
      );
    }
  }

  void _showRetryOption() {
    if (!mounted) return;

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            backgroundColor: AppTheme.lightTheme.colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                CustomIconWidget(
                  iconName: 'error_outline',
                  color: AppTheme.lightTheme.colorScheme.error,
                  size: 6.w,
                ),
                SizedBox(width: 3.w),
                Text(
                  'Initialization Failed',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            content: Text(
              'Unable to initialize FuelWallet. Please check your internet connection and try again.',
              style: AppTheme.lightTheme.textTheme.bodyMedium,
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _retryInitialization();
                },
                child: Text(
                  'Retry',
                  style: TextStyle(
                    color: AppTheme.lightTheme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      }
    });
  }

  void _retryInitialization() {
    setState(() {
      _loadingProgress = 0.0;
      _currentTask = 'Retrying...';
      _hasError = false;
      _isInitialized = false;
    });
    _startInitialization();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background gradient
          const BackgroundGradientWidget(),

          // Safe area content
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SizedBox(
                width: 100.w,
                height: 100.h,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Spacer to push content to center
                    const Spacer(flex: 2),

                    // App logo with fuel gauge
                    const FuelGaugeLogoWidget(),

                    SizedBox(height: 4.h),

                    // App name
                    Text(
                      'FuelWallet',
                      style: AppTheme.lightTheme.textTheme.headlineMedium
                          ?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),

                    SizedBox(height: 1.h),

                    // Tagline
                    Text(
                      'Smart Money Management',
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0.5,
                      ),
                    ),

                    const Spacer(flex: 1),

                    // Loading indicator
                    if (!_isInitialized && !_hasError)
                      LoadingIndicatorWidget(progress: _loadingProgress),

                    // Success indicator
                    if (_isInitialized && !_hasError)
                      Column(
                        children: [
                          CustomIconWidget(
                            iconName: 'check_circle',
                            color: Colors.white,
                            size: 8.w,
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'Welcome back!',
                            style: AppTheme.lightTheme.textTheme.bodyMedium
                                ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),

                    // Error indicator
                    if (_hasError)
                      Column(
                        children: [
                          CustomIconWidget(
                            iconName: 'error_outline',
                            color: Colors.white.withValues(alpha: 0.8),
                            size: 8.w,
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            _currentTask,
                            style: AppTheme.lightTheme.textTheme.bodyMedium
                                ?.copyWith(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),

                    const Spacer(flex: 2),

                    // Version info
                    Padding(
                      padding: EdgeInsets.only(bottom: 4.h),
                      child: Text(
                        'Version 1.0.0',
                        style:
                            AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 10.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

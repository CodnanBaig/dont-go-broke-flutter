import 'package:flutter/material.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/dashboard/dashboard.dart';
import '../presentation/onboarding_flow/onboarding_flow.dart';
import '../presentation/expense_history/expense_history.dart';
import '../presentation/add_expense/add_expense.dart';
import '../presentation/financial_insights/financial_insights.dart';
import '../presentation/auth/login_screen.dart';
import '../presentation/auth/register_screen.dart';
import '../presentation/sms_demo/sms_demo_screen.dart';
import '../presentation/budget/budget_list_screen.dart';
import '../presentation/budget/budget_creation_screen.dart';

class AppRoutes {
  static const String initial = '/';
  static const String splash = '/splash-screen';
  static const String login = '/login';
  static const String register = '/register';
  static const String dashboard = '/dashboard';
  static const String onboardingFlow = '/onboarding-flow';
  static const String expenseHistory = '/expense-history';
  static const String addExpense = '/add-expense';
  static const String financialInsights = '/financial-insights';
  static const String smsDemo = '/sms-demo';
  static const String budgetList = '/budget-list';
  static const String budgetCreation = '/budget-creation';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const SplashScreen(),
    splash: (context) => const SplashScreen(),
    login: (context) => const LoginScreen(),
    register: (context) => const RegisterScreen(),
    dashboard: (context) => _buildDashboard(context),
    onboardingFlow: (context) => const OnboardingFlow(),
    expenseHistory: (context) => const ExpenseHistory(),
    addExpense: (context) => const AddExpense(),
    financialInsights: (context) => FinancialInsights(),
    smsDemo: (context) => const SmsDemoScreen(),
    budgetList: (context) => const BudgetListScreen(),
    budgetCreation: (context) => const BudgetCreationScreen(),
  };

  // Helper method to build Dashboard with arguments
  static Widget _buildDashboard(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is int) {
      // From login screen - user ID
      return Dashboard(userId: args);
    } else if (args is Map<String, dynamic>) {
      // From onboarding - onboarding data
      final userId = args['userId'] as int?;
      return Dashboard(
        userId: userId,
        onboardingData: args,
      );
    }

    // No arguments - default dashboard
    return const Dashboard();
  }
}
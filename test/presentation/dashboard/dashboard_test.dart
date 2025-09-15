import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:fuelwallet/presentation/dashboard/dashboard.dart';
import 'package:fuelwallet/providers/user_provider.dart';
import 'package:fuelwallet/providers/expenses_provider.dart';
import 'package:fuelwallet/providers/categories_provider.dart';
import 'package:fuelwallet/providers/budgets_provider.dart';
import 'package:fuelwallet/data/models/user_model.dart';
import 'package:fuelwallet/data/models/expense_model.dart';
import 'package:fuelwallet/data/models/category_model.dart';

void main() {
  group('Dashboard Widget Tests', () {
    late UserProvider userProvider;
    late ExpensesProvider expensesProvider;
    late CategoriesProvider categoriesProvider;
    late BudgetsProvider budgetsProvider;

    setUp(() {
      userProvider = UserProvider();
      expensesProvider = ExpensesProvider();
      categoriesProvider = CategoriesProvider();
      budgetsProvider = BudgetsProvider();
    });

    testWidgets('Dashboard shows loading state', (WidgetTester tester) async {
      // Set loading state
      userProvider = UserProvider(); // Fresh instance in loading state

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: userProvider),
            ChangeNotifierProvider.value(value: expensesProvider),
            ChangeNotifierProvider.value(value: categoriesProvider),
            ChangeNotifierProvider.value(value: budgetsProvider),
          ],
          child: const MaterialApp(
            home: Dashboard(),
          ),
        ),
      );

      // Should show loading indicator
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading your financial data...'), findsOneWidget);
    });

    testWidgets('Dashboard renders with user data', (WidgetTester tester) async {
      // Create test user with onboarding completed
      final testUser = User(
        id: 1,
        email: 'test@example.com',
        passwordHash: 'hash',
        name: 'Test User',
        monthlySalary: 50000.0,
        currentBalance: 45000.0,
        hasCompletedOnboarding: true,
      );

      // Create test expense
      final testExpense = Expense(
        id: 1,
        userId: 1,
        description: 'Test Expense',
        amount: 1000.0,
        category: 'Food',
        date: DateTime.now(),
      );

      // Create test category
      final testCategory = Category(
        id: 1,
        userId: 1,
        name: 'Food',
        iconName: 'restaurant',
        colorHex: '#FF6B35',
      );

      // Set up providers with data
      userProvider = UserProvider().._currentUser = testUser;
      expensesProvider = ExpensesProvider().._expenses = [testExpense];
      categoriesProvider = CategoriesProvider().._categories = [testCategory];
      budgetsProvider = BudgetsProvider();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: userProvider),
            ChangeNotifierProvider.value(value: expensesProvider),
            ChangeNotifierProvider.value(value: categoriesProvider),
            ChangeNotifierProvider.value(value: budgetsProvider),
          ],
          child: const MaterialApp(
            home: Dashboard(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should show user greeting
      expect(find.text('Good Morning'), findsOneWidget);

      // Should show fuel gauge
      expect(find.byType(CircularProgressIndicator), findsNothing); // No loading

      // Should show balance information
      expect(find.text('₹45,000'), findsOneWidget); // Current balance
    });

    testWidgets('Dashboard shows empty state for expenses', (WidgetTester tester) async {
      // Create test user
      final testUser = User(
        id: 1,
        email: 'test@example.com',
        passwordHash: 'hash',
        name: 'Test User',
        monthlySalary: 50000.0,
        currentBalance: 45000.0,
        hasCompletedOnboarding: true,
      );

      // Set up providers with no expenses
      userProvider = UserProvider().._currentUser = testUser;
      expensesProvider = ExpensesProvider().._expenses = [];
      categoriesProvider = CategoriesProvider().._categories = [];
      budgetsProvider = BudgetsProvider();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: userProvider),
            ChangeNotifierProvider.value(value: expensesProvider),
            ChangeNotifierProvider.value(value: categoriesProvider),
            ChangeNotifierProvider.value(value: budgetsProvider),
          ],
          child: const MaterialApp(
            home: Dashboard(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should show empty state for expenses tab
      await tester.tap(find.text('Expenses'));
      await tester.pumpAndSettle();

      expect(find.text('No expenses yet'), findsOneWidget);
      expect(find.text('Add your first expense to get started'), findsOneWidget);
      expect(find.text('Add Expense'), findsOneWidget);
    });

    testWidgets('Dashboard navigation to add expense', (WidgetTester tester) async {
      // Create test user
      final testUser = User(
        id: 1,
        email: 'test@example.com',
        passwordHash: 'hash',
        name: 'Test User',
        monthlySalary: 50000.0,
        currentBalance: 45000.0,
        hasCompletedOnboarding: true,
      );

      // Set up providers
      userProvider = UserProvider().._currentUser = testUser;
      expensesProvider = ExpensesProvider().._expenses = [];
      categoriesProvider = CategoriesProvider().._categories = [];
      budgetsProvider = BudgetsProvider();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: userProvider),
            ChangeNotifierProvider.value(value: expensesProvider),
            ChangeNotifierProvider.value(value: categoriesProvider),
            ChangeNotifierProvider.value(value: budgetsProvider),
          ],
          child: MaterialApp(
            home: const Dashboard(),
            routes: {
              '/add-expense': (context) => const Scaffold(body: Text('Add Expense Screen')),
            },
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Navigate to expenses tab
      await tester.tap(find.text('Expenses'));
      await tester.pumpAndSettle();

      // Tap add expense button
      await tester.tap(find.text('Add Expense'));
      await tester.pumpAndSettle();

      // Should navigate to add expense screen
      expect(find.text('Add Expense Screen'), findsOneWidget);
    });

    testWidgets('Dashboard shows tabs correctly', (WidgetTester tester) async {
      // Create test user
      final testUser = User(
        id: 1,
        email: 'test@example.com',
        passwordHash: 'hash',
        name: 'Test User',
        monthlySalary: 50000.0,
        currentBalance: 45000.0,
        hasCompletedOnboarding: true,
      );

      // Set up providers
      userProvider = UserProvider().._currentUser = testUser;
      expensesProvider = ExpensesProvider().._expenses = [];
      categoriesProvider = CategoriesProvider().._categories = [];
      budgetsProvider = BudgetsProvider();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: userProvider),
            ChangeNotifierProvider.value(value: expensesProvider),
            ChangeNotifierProvider.value(value: categoriesProvider),
            ChangeNotifierProvider.value(value: budgetsProvider),
          ],
          child: const MaterialApp(
            home: Dashboard(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should show all tabs
      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('Expenses'), findsOneWidget);
      expect(find.text('Bills'), findsOneWidget);
      expect(find.text('Insights'), findsOneWidget);

      // Default tab should be Dashboard
      expect(find.text('Good Morning'), findsOneWidget);
    });
  });
}


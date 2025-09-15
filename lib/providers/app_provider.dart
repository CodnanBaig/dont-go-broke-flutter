import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'user_provider.dart';
import 'expenses_provider.dart';
import 'categories_provider.dart';
import 'budgets_provider.dart';

/// Main app provider that combines all individual providers
/// This provides a single entry point for all state management
class AppProvider {
  static MultiProvider createMultiProvider({required Widget child}) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => ExpensesProvider()),
        ChangeNotifierProvider(create: (_) => CategoriesProvider()),
        ChangeNotifierProvider(create: (_) => BudgetsProvider()),
      ],
      child: child,
    );
  }

  /// Initialize all providers with user data
  static Future<void> initializeProviders(BuildContext context) async {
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
}


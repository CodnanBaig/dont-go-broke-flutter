import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../models/user_model.dart';
import '../models/expense_model.dart';
import '../models/category_model.dart';
import '../models/budget_model.dart';
import '../repositories/user_repository.dart';
import '../repositories/expense_repository.dart';
import '../repositories/category_repository.dart';
import '../repositories/budget_repository.dart';

class DataService {
  final UserRepository _userRepository = UserRepository();
  final ExpenseRepository _expenseRepository = ExpenseRepository();
  final CategoryRepository _categoryRepository = CategoryRepository();
  final BudgetRepository _budgetRepository = BudgetRepository();

  // Password hashing utility
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // =================== USER OPERATIONS ===================

  // Create a new user with hashed password
  Future<int> createUser({
    required String email,
    required String password,
    String? name,
    String? phoneNumber,
    double? monthlySalary,
    double? currentBalance,
  }) async {
    final passwordHash = _hashPassword(password);
    final user = User(
      email: email,
      passwordHash: passwordHash,
      name: name,
      phoneNumber: phoneNumber,
      monthlySalary: monthlySalary,
      currentBalance: currentBalance,
    );

    final userId = await _userRepository.createUser(user);

    // Create default categories for the new user
    await _categoryRepository.insertDefaultCategories(userId);

    return userId;
  }

  // Authenticate user
  Future<User?> authenticateUser(String email, String password) async {
    final passwordHash = _hashPassword(password);
    return await _userRepository.authenticateUser(email, passwordHash);
  }

  // Get user by ID
  Future<User?> getUserById(int id) async {
    return await _userRepository.getUserById(id);
  }

  // Get user by email
  Future<User?> getUserByEmail(String email) async {
    return await _userRepository.getUserByEmail(email);
  }

  // Update user profile
  Future<bool> updateUserProfile(int userId, {
    String? name,
    String? phoneNumber,
    double? monthlySalary,
    double? currentBalance,
  }) async {
    final user = await _userRepository.getUserById(userId);
    if (user == null) return false;

    final updatedUser = user.copyWith(
      name: name,
      phoneNumber: phoneNumber,
      monthlySalary: monthlySalary,
      currentBalance: currentBalance,
    );

    final result = await _userRepository.updateUser(updatedUser);
    return result > 0;
  }

  // Update onboarding status
  Future<bool> updateOnboardingStatus(int userId, bool completed) async {
    final result = await _userRepository.updateOnboardingStatus(userId, completed);
    return result > 0;
  }

  // Check if email exists
  Future<bool> emailExists(String email) async {
    return await _userRepository.emailExists(email);
  }

  // =================== EXPENSE OPERATIONS ===================

  // Add new expense
  Future<int> addExpense({
    required int userId,
    required String description,
    required double amount,
    required String category,
    required DateTime date,
    bool isRecurring = false,
    String? note,
    String? paymentMethod,
  }) async {
    final expense = Expense(
      userId: userId.toString(),
      categoryId: category,
      description: description,
      amount: amount,
      category: null,
      date: date,
      isRecurring: isRecurring,
      note: note,
      paymentMethod: paymentMethod,
    );

    final expenseId = await _expenseRepository.createExpense(expense);

    // Update budget spent amounts if there's an active budget for this category
    await _budgetRepository.updateAllBudgetSpentAmounts(userId);

    return expenseId;
  }

  // Get expenses for user
  Future<List<Expense>> getExpenses(int userId) async {
    return await _expenseRepository.getExpensesByUserId(userId);
  }

  // Get expenses by date range
  Future<List<Expense>> getExpensesByDateRange(
    int userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    return await _expenseRepository.getExpensesByDateRange(userId, startDate, endDate);
  }

  // Get expenses by category
  Future<List<Expense>> getExpensesByCategory(int userId, String category) async {
    return await _expenseRepository.getExpensesByCategory(userId, category);
  }

  // Get recent expenses
  Future<List<Expense>> getRecentExpenses(int userId, {int limit = 10}) async {
    return await _expenseRepository.getRecentExpenses(userId, limit: limit);
  }

  // Update expense
  Future<bool> updateExpense(Expense expense) async {
    final result = await _expenseRepository.updateExpense(expense);
    if (result > 0) {
      // Update budget spent amounts
      await _budgetRepository.updateAllBudgetSpentAmounts(int.parse(expense.userId!));
      return true;
    }
    return false;
  }

  // Delete expense
  Future<bool> deleteExpense(int expenseId, int userId) async {
    final result = await _expenseRepository.deleteExpense(expenseId);
    if (result > 0) {
      // Update budget spent amounts
      await _budgetRepository.updateAllBudgetSpentAmounts(userId);
      return true;
    }
    return false;
  }

  // Get total spent for user
  Future<double> getTotalSpent(int userId, DateTime startDate, DateTime endDate) async {
    return await _expenseRepository.getTotalSpentByDateRange(userId, startDate, endDate);
  }

  // Get category totals
  Future<Map<String, double>> getCategoryTotals(int userId, DateTime startDate, DateTime endDate) async {
    return await _expenseRepository.getCategoryTotalsByDateRange(userId, startDate, endDate);
  }

  // Search expenses
  Future<List<Expense>> searchExpenses(int userId, String query) async {
    return await _expenseRepository.searchExpenses(userId, query);
  }

  // =================== CATEGORY OPERATIONS ===================

  // Get categories for user
  Future<List<Category>> getCategories(int userId) async {
    return await _categoryRepository.getCategoriesByUserId(userId);
  }

  // Get default categories
  Future<List<Category>> getDefaultCategories(int userId) async {
    return await _categoryRepository.getDefaultCategories(userId);
  }

  // Add custom category
  Future<int> addCategory({
    required int userId,
    required String name,
    required String iconName,
    required String colorHex,
  }) async {
    final category = Category(
      userId: userId.toString(),
      name: name,
      iconName: iconName,
      colorHex: colorHex,
      isDefault: false,
    );
    return await _categoryRepository.createCategory(category);
  }

  // Update category
  Future<bool> updateCategory(Category category) async {
    final result = await _categoryRepository.updateCategory(category);
    return result > 0;
  }

  // Delete category
  Future<bool> deleteCategory(int categoryId) async {
    final result = await _categoryRepository.deleteCategory(categoryId);
    return result > 0;
  }

  // Check if category name exists
  Future<bool> categoryNameExists(int userId, String name, {int? excludeId}) async {
    return await _categoryRepository.categoryNameExists(userId, name, excludeId: excludeId);
  }

  // =================== BUDGET OPERATIONS ===================

  // Create budget
  Future<int> createBudget({
    required int userId,
    required String name,
    required double amount,
    required String category,
    required DateTime startDate,
    required DateTime endDate,
    String period = 'monthly',
  }) async {
    final budget = Budget(
      userId: userId.toString(),
      categoryId: category,
      name: name,
      amount: amount,
      category: null,
      startDate: startDate,
      endDate: endDate,
      period: period,
    );
    return await _budgetRepository.createBudget(budget);
  }

  // Get budgets for user
  Future<List<Budget>> getBudgets(int userId) async {
    return await _budgetRepository.getBudgetsByUserId(userId);
  }

  // Get active budgets
  Future<List<Budget>> getActiveBudgets(int userId) async {
    return await _budgetRepository.getActiveBudgets(userId);
  }

  // Update budget
  Future<bool> updateBudget(Budget budget) async {
    final result = await _budgetRepository.updateBudget(budget);
    return result > 0;
  }

  // Delete budget
  Future<bool> deleteBudget(int budgetId, int userId) async {
    final result = await _budgetRepository.deleteBudget(budgetId);
    if (result > 0) {
      // Update spent amounts for remaining budgets
      await _budgetRepository.updateAllBudgetSpentAmounts(userId);
      return true;
    }
    return false;
  }

  // Get budget summary
  Future<Map<String, dynamic>> getBudgetSummary(int userId) async {
    return await _budgetRepository.getBudgetSummary(userId);
  }

  // Update all budget spent amounts
  Future<void> updateBudgetSpentAmounts(int userId) async {
    await _budgetRepository.updateAllBudgetSpentAmounts(userId);
  }

  // =================== DASHBOARD DATA ===================

  // Get dashboard summary data
  Future<Map<String, dynamic>> getDashboardData(int userId) async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);

    // Get monthly data
    final monthlyExpenses = await getExpensesByDateRange(userId, startOfMonth, endOfMonth);
    final totalSpentThisMonth = await getTotalSpent(userId, startOfMonth, endOfMonth);
    final categoryTotals = await getCategoryTotals(userId, startOfMonth, endOfMonth);
    final recentExpenses = await getRecentExpenses(userId, limit: 5);

    // Get user data
    final user = await getUserById(userId);

    // Get active budgets
    final activeBudgets = await getActiveBudgets(userId);

    return {
      'user': user,
      'totalSpentThisMonth': totalSpentThisMonth,
      'monthlyExpenses': monthlyExpenses,
      'categoryTotals': categoryTotals,
      'recentExpenses': recentExpenses,
      'activeBudgets': activeBudgets,
      'daysRemaining': endOfMonth.difference(now).inDays,
    };
  }

  // =================== UTILITY METHODS ===================

  // Get mock data for development (can be removed later)
  Future<Map<String, dynamic>> getMockDashboardData() async {
    return {
      'totalSalary': 75000.0,
      'currentBalance': 32500.0,
      'daysRemaining': 12,
      'totalSpent': 42500.0,
      'spendingStreak': 5,
    };
  }

  // Get mock expenses for development
  Future<List<Map<String, dynamic>>> getMockExpenses() async {
    return [
      {
        "id": 1,
        "description": "Grocery Shopping at BigBasket",
        "amount": 2450.0,
        "category": "Food",
        "date": DateTime.now().subtract(const Duration(hours: 3)),
      },
      {
        "id": 2,
        "description": "Uber Ride to Office",
        "amount": 180.0,
        "category": "Transport",
        "date": DateTime.now().subtract(const Duration(hours: 8)),
      },
      {
        "id": 3,
        "description": "Netflix Subscription",
        "amount": 649.0,
        "category": "Entertainment",
        "date": DateTime.now().subtract(const Duration(days: 1)),
      },
    ];
  }
}

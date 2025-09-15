import 'package:flutter/material.dart';
import '../data/models/expense_model.dart';
import '../services/supabase_database_service.dart';

class ExpensesProvider with ChangeNotifier {
  final SupabaseDatabaseService _databaseService = SupabaseDatabaseService();

  List<Expense> _expenses = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Expense> get expenses => _expenses;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Filtered getters
  List<Expense> get recentExpenses => _expenses.take(5).toList();
  double get totalSpentThisMonth => _calculateTotalSpentThisMonth();

  double _calculateTotalSpentThisMonth() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);

    return _expenses
        .where((expense) =>
            expense.date.isAfter(startOfMonth) &&
            expense.date.isBefore(endOfMonth.add(const Duration(days: 1))))
        .fold(0.0, (sum, expense) => sum + expense.amount);
  }

  // Load expenses for current user
  Future<void> loadExpenses() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final allExpenses = await _databaseService.getExpenses();
      _expenses = allExpenses;
    } catch (e) {
      _error = 'Failed to load expenses: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add new expense
  Future<void> addExpense(Expense expense) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newExpenseId = await _databaseService.createExpense(expense);
      if (newExpenseId != null) {
        _expenses.insert(0, expense.copyWith(id: newExpenseId)); // Add to beginning of list
      } else {
        _error = 'Failed to create expense';
      }
    } catch (e) {
      _error = 'Failed to add expense: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update expense
  Future<void> updateExpense(Expense updatedExpense) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (updatedExpense.id != null) {
        final success = await _databaseService.updateExpense(updatedExpense.id!, updatedExpense);
        if (success) {
          final index = _expenses.indexWhere((e) => e.id == updatedExpense.id);
          if (index != -1) {
            _expenses[index] = updatedExpense;
          }
        } else {
          _error = 'Failed to update expense';
        }
      }
    } catch (e) {
      _error = 'Failed to update expense: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Delete expense
  Future<void> deleteExpense(String expenseId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _databaseService.deleteExpense(expenseId);
      if (success) {
        _expenses.removeWhere((e) => e.id == expenseId);
      } else {
        _error = 'Failed to delete expense';
      }
    } catch (e) {
      _error = 'Failed to delete expense: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Filter expenses by category ID
  List<Expense> getExpensesByCategoryId(String categoryId) {
    return _expenses.where((expense) => expense.categoryId == categoryId).toList();
  }

  // Filter expenses by date range
  List<Expense> getExpensesByDateRange(DateTime startDate, DateTime endDate) {
    return _expenses.where((expense) =>
        expense.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
        expense.date.isBefore(endDate.add(const Duration(days: 1)))).toList();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}

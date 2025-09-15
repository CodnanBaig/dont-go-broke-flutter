import 'package:flutter/material.dart';
import '../data/models/budget_model.dart';
import '../services/supabase_database_service.dart';

class BudgetsProvider with ChangeNotifier {
  final SupabaseDatabaseService _databaseService = SupabaseDatabaseService();

  List<Budget> _budgets = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Budget> get budgets => _budgets;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Filtered getters
  List<Budget> get activeBudgets => _budgets.where((budget) => budget.isActive).toList();
  double get totalBudgetAmount => _budgets.fold(0.0, (sum, budget) => sum + budget.amount);

  // Load budgets for current user
  Future<void> loadBudgets() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _budgets = await _databaseService.getBudgets();
    } catch (e) {
      _error = 'Failed to load budgets: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add new budget
  Future<void> addBudget(Budget budget) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final budgetId = await _databaseService.createBudget(budget);
      if (budgetId != null) {
        final newBudget = budget.copyWith(id: budgetId);
        _budgets.add(newBudget);
      } else {
        _error = 'Failed to create budget';
      }
    } catch (e) {
      _error = 'Failed to add budget: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update budget
  Future<void> updateBudget(Budget updatedBudget) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (updatedBudget.id != null) {
        final success = await _databaseService.updateBudget(updatedBudget.id!, updatedBudget);
        if (success) {
          final index = _budgets.indexWhere((b) => b.id == updatedBudget.id);
          if (index != -1) {
            _budgets[index] = updatedBudget;
          }
        } else {
          _error = 'Failed to update budget';
        }
      }
    } catch (e) {
      _error = 'Failed to update budget: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Delete budget
  Future<void> deleteBudget(String budgetId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _databaseService.deleteBudget(budgetId);
      if (success) {
        _budgets.removeWhere((b) => b.id == budgetId);
      } else {
        _error = 'Failed to delete budget';
      }
    } catch (e) {
      _error = 'Failed to delete budget: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get budget by category ID
  Budget? getBudgetByCategoryId(String categoryId) {
    try {
      return _budgets.firstWhere(
        (budget) => budget.categoryId == categoryId && budget.isActive,
      );
    } catch (e) {
      return Budget(
        name: 'Budget',
        categoryId: categoryId,
        amount: 0.0,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 30)),
      );
    }
  }

  // Update spent amount for budget
  Future<void> updateBudgetSpentAmount(String budgetId, double spentAmount) async {
    final budget = _budgets.firstWhere((b) => b.id == budgetId);
    if (budget != null) {
      final updatedBudget = budget.copyWith(spentAmount: spentAmount);
      await updateBudget(updatedBudget);
    }
  }

  // Get budget progress percentage
  double getBudgetProgress(Budget budget) {
    if (budget.amount == 0) return 0.0;
    return (budget.spentAmount / budget.amount).clamp(0.0, 1.0);
  }

  // Check if budget is over limit
  bool isBudgetOverLimit(Budget budget) {
    return budget.spentAmount > budget.amount;
  }

  // Get budgets expiring soon (within 7 days)
  List<Budget> get getBudgetsExpiringSoon {
    final now = DateTime.now();
    final nextWeek = now.add(const Duration(days: 7));

    return _budgets.where((budget) =>
        budget.endDate.isAfter(now) &&
        budget.endDate.isBefore(nextWeek) &&
        budget.isActive).toList();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import 'supabase_service.dart';
import '../data/models/expense_model.dart';
import '../data/models/category_model.dart' as CategoryModel;
import '../data/models/budget_model.dart';

class SupabaseDatabaseService {
  static final SupabaseDatabaseService _instance = SupabaseDatabaseService._internal();

  // Table names
  static const String _expensesTable = 'expenses';
  static const String _categoriesTable = 'categories';
  static const String _budgetsTable = 'budgets';
  static const String _usersTable = 'users';

  factory SupabaseDatabaseService() {
    return _instance;
  }

  SupabaseDatabaseService._internal();

  // Get current user ID
  String? get _currentUserId => SupabaseService.currentUser?.id;

  // Expenses CRUD operations
  Future<List<Expense>> getExpenses({
    DateTime? startDate,
    DateTime? endDate,
    String? categoryId,
    int? limit,
    int? offset,
  }) async {
    if (_currentUserId == null) return [];

    try {
      dynamic query = SupabaseService.client
          .from(_expensesTable)
          .select('*, $_categoriesTable(name, color)')
          .eq('user_id', _currentUserId!);

      if (startDate != null) {
        query = query.gte('date', startDate.toIso8601String());
      }

      if (endDate != null) {
        query = query.lte('date', endDate.toIso8601String());
      }

      if (categoryId != null) {
        query = query.eq('category_id', categoryId);
      }

      if (limit != null) {
        query = query.limit(limit);
      }

      if (offset != null) {
        query = query.range(offset, offset + (limit ?? 100) - 1);
      }

      query = query.order('date', ascending: false);

      final response = await query;

      return response.map((json) => Expense.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Get expenses error: $e');
      return [];
    }
  }

  Future<Expense?> getExpenseById(String expenseId) async {
    if (_currentUserId == null) return null;

    try {
      final response = await SupabaseService.client
          .from(_expensesTable)
          .select('*, $_categoriesTable(name, color)')
          .eq('id', expenseId)
          .eq('user_id', _currentUserId!)
          .single();

      return Expense.fromJson(response);
    } catch (e) {
      debugPrint('Get expense by ID error: $e');
      return null;
    }
  }

  Future<String?> createExpense(Expense expense) async {
    if (_currentUserId == null) return null;

    try {
      final data = {
        'user_id': _currentUserId,
        'amount': expense.amount,
        'description': expense.description,
        'category_id': expense.categoryId,
        'date': expense.date.toIso8601String(),
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      final response = await SupabaseService.client
          .from(_expensesTable)
          .insert(data)
          .select()
          .single();

      return response['id'];
    } catch (e) {
      debugPrint('Create expense error: $e');
      return null;
    }
  }

  Future<bool> updateExpense(String expenseId, Expense updatedExpense) async {
    if (_currentUserId == null) return false;

    try {
      final data = {
        'amount': updatedExpense.amount,
        'description': updatedExpense.description,
        'category_id': updatedExpense.categoryId,
        'date': updatedExpense.date.toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      await SupabaseService.client
          .from(_expensesTable)
          .update(data)
          .eq('id', expenseId)
          .eq('user_id', _currentUserId!);

      return true;
    } catch (e) {
      debugPrint('Update expense error: $e');
      return false;
    }
  }

  Future<bool> deleteExpense(String expenseId) async {
    if (_currentUserId == null) return false;

    try {
      await SupabaseService.client
          .from(_expensesTable)
          .delete()
          .eq('id', expenseId)
          .eq('user_id', _currentUserId!);

      return true;
    } catch (e) {
      debugPrint('Delete expense error: $e');
      return false;
    }
  }

  // Categories CRUD operations
  Future<List<CategoryModel.Category>> getCategories() async {
    if (_currentUserId == null) return [];

    try {
      final response = await SupabaseService.client
          .from(_categoriesTable)
          .select()
          .eq('user_id', _currentUserId!)
          .order('name');

          return response.map((json) => CategoryModel.Category.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Get categories error: $e');
      return [];
    }
  }

  Future<CategoryModel.Category?> getCategoryById(String categoryId) async {
    if (_currentUserId == null) return null;

    try {
      final response = await SupabaseService.client
          .from(_categoriesTable)
          .select()
          .eq('id', categoryId)
          .eq('user_id', _currentUserId!)
          .single();

          return CategoryModel.Category.fromJson(response);
    } catch (e) {
      debugPrint('Get category by ID error: $e');
      return null;
    }
  }

  Future<String?> createCategory(CategoryModel.Category category) async {
    if (_currentUserId == null) return null;

    try {
      final data = {
        'user_id': _currentUserId,
        'name': category.name,
        'color': category.colorHex,
        'icon': category.icon,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      final response = await SupabaseService.client
          .from(_categoriesTable)
          .insert(data)
          .select()
          .single();

      return response['id'];
    } catch (e) {
      debugPrint('Create category error: $e');
      return null;
    }
  }

  Future<bool> updateCategory(String categoryId, CategoryModel.Category updatedCategory) async {
    if (_currentUserId == null) return false;

    try {
      final data = {
        'name': updatedCategory.name,
        'color': updatedCategory.colorHex,
        'icon': updatedCategory.icon,
        'updated_at': DateTime.now().toIso8601String(),
      };

      await SupabaseService.client
          .from(_categoriesTable)
          .update(data)
          .eq('id', categoryId)
          .eq('user_id', _currentUserId!);

      return true;
    } catch (e) {
      debugPrint('Update category error: $e');
      return false;
    }
  }

  Future<bool> deleteCategory(String categoryId) async {
    if (_currentUserId == null) return false;

    try {
      await SupabaseService.client
          .from(_categoriesTable)
          .delete()
          .eq('id', categoryId)
          .eq('user_id', _currentUserId!);

      return true;
    } catch (e) {
      debugPrint('Delete category error: $e');
      return false;
    }
  }

  // Budgets CRUD operations
  Future<List<Budget>> getBudgets() async {
    if (_currentUserId == null) return [];

    try {
      final response = await SupabaseService.client
          .from(_budgetsTable)
          .select('*, $_categoriesTable(name, color)')
          .eq('user_id', _currentUserId!)
          .order('created_at', ascending: false);

      return response.map((json) => Budget.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Get budgets error: $e');
      return [];
    }
  }

  Future<Budget?> getBudgetById(String budgetId) async {
    if (_currentUserId == null) return null;

    try {
      final response = await SupabaseService.client
          .from(_budgetsTable)
          .select('*, $_categoriesTable(name, color)')
          .eq('id', budgetId)
          .eq('user_id', _currentUserId!)
          .single();

      return Budget.fromJson(response);
    } catch (e) {
      debugPrint('Get budget by ID error: $e');
      return null;
    }
  }

  Future<String?> createBudget(Budget budget) async {
    if (_currentUserId == null) return null;

    try {
      final data = {
        'user_id': _currentUserId,
        'category_id': budget.categoryId,
        'amount': budget.amount,
        'period': budget.period,
        'start_date': budget.startDate.toIso8601String(),
        'end_date': budget.endDate.toIso8601String(),
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      final response = await SupabaseService.client
          .from(_budgetsTable)
          .insert(data)
          .select()
          .single();

      return response['id'];
    } catch (e) {
      debugPrint('Create budget error: $e');
      return null;
    }
  }

  Future<bool> updateBudget(String budgetId, Budget updatedBudget) async {
    if (_currentUserId == null) return false;

    try {
      final data = {
        'category_id': updatedBudget.categoryId,
        'amount': updatedBudget.amount,
        'period': updatedBudget.period,
        'start_date': updatedBudget.startDate.toIso8601String(),
        'end_date': updatedBudget.endDate.toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      await SupabaseService.client
          .from(_budgetsTable)
          .update(data)
          .eq('id', budgetId)
          .eq('user_id', _currentUserId!);

      return true;
    } catch (e) {
      debugPrint('Update budget error: $e');
      return false;
    }
  }

  Future<bool> deleteBudget(String budgetId) async {
    if (_currentUserId == null) return false;

    try {
      await SupabaseService.client
          .from(_budgetsTable)
          .delete()
          .eq('id', budgetId)
          .eq('user_id', _currentUserId!);

      return true;
    } catch (e) {
      debugPrint('Delete budget error: $e');
      return false;
    }
  }

  // Analytics and reporting
  Future<Map<String, dynamic>> getExpenseAnalytics({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (_currentUserId == null) {
      return {'total': 0.0, 'categories': [], 'daily': []};
    }

    try {
      // Get total expenses
      var totalQuery = SupabaseService.client
          .from(_expensesTable)
          .select('amount')
          .eq('user_id', _currentUserId!);

      if (startDate != null) {
        totalQuery = totalQuery.gte('date', startDate.toIso8601String());
      }
      if (endDate != null) {
        totalQuery = totalQuery.lte('date', endDate.toIso8601String());
      }

      final totalResponse = await totalQuery;
      final total = totalResponse.fold<double>(0.0, (sum, item) => sum + (item['amount'] as num).toDouble());

      // Get expenses by category
      var categoryQuery = SupabaseService.client
          .from(_expensesTable)
          .select('amount, $_categoriesTable(name)')
          .eq('user_id', _currentUserId!);

      if (startDate != null) {
        categoryQuery = categoryQuery.gte('date', startDate.toIso8601String());
      }
      if (endDate != null) {
        categoryQuery = categoryQuery.lte('date', endDate.toIso8601String());
      }

      final categoryResponse = await categoryQuery;
      final categoryMap = <String, double>{};

      for (final item in categoryResponse) {
        final categoryName = item['categories']['name'] ?? 'Unknown';
        final amount = (item['amount'] as num).toDouble();
        categoryMap[categoryName] = (categoryMap[categoryName] ?? 0) + amount;
      }

      return {
        'total': total,
        'categories': categoryMap.entries.map((e) => {'name': e.key, 'amount': e.value}).toList(),
        'daily': [], // TODO: Implement daily breakdown
      };
    } catch (e) {
      debugPrint('Get expense analytics error: $e');
      return {'total': 0.0, 'categories': [], 'daily': []};
    }
  }
}


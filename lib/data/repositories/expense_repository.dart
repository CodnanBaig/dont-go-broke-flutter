import '../database/database_helper.dart';
import '../models/expense_model.dart';

class ExpenseRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Create a new expense
  Future<int> createExpense(Expense expense) async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    final expenseWithTimestamps = expense.copyWith(
      createdAt: now,
      updatedAt: now,
    );
    return await db.insert('expenses', expenseWithTimestamps.toMap());
  }

  // Get expense by ID
  Future<Expense?> getExpenseById(int id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Expense.fromMap(maps.first);
    }
    return null;
  }

  // Get all expenses for a user
  Future<List<Expense>> getExpensesByUserId(int userId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'expenses',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
    );

    return List.generate(maps.length, (i) {
      return Expense.fromMap(maps[i]);
    });
  }

  // Get expenses for a user within a date range
  Future<List<Expense>> getExpensesByDateRange(
    int userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'expenses',
      where: 'user_id = ? AND date >= ? AND date <= ?',
      whereArgs: [
        userId,
        startDate.toIso8601String(),
        endDate.toIso8601String(),
      ],
      orderBy: 'date DESC',
    );

    return List.generate(maps.length, (i) {
      return Expense.fromMap(maps[i]);
    });
  }

  // Get expenses by category
  Future<List<Expense>> getExpensesByCategory(int userId, String category) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'expenses',
      where: 'user_id = ? AND category = ?',
      whereArgs: [userId, category],
      orderBy: 'date DESC',
    );

    return List.generate(maps.length, (i) {
      return Expense.fromMap(maps[i]);
    });
  }

  // Get expenses by category and date range
  Future<List<Expense>> getExpensesByCategoryAndDateRange(
    int userId,
    String category,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'expenses',
      where: 'user_id = ? AND category = ? AND date >= ? AND date <= ?',
      whereArgs: [
        userId,
        category,
        startDate.toIso8601String(),
        endDate.toIso8601String(),
      ],
      orderBy: 'date DESC',
    );

    return List.generate(maps.length, (i) {
      return Expense.fromMap(maps[i]);
    });
  }

  // Update expense
  Future<int> updateExpense(Expense expense) async {
    final db = await _dbHelper.database;
    final expenseWithUpdatedAt = expense.copyWith(
      updatedAt: DateTime.now(),
    );
    return await db.update(
      'expenses',
      expenseWithUpdatedAt.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  // Delete expense
  Future<int> deleteExpense(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Get total spent for a user in a date range
  Future<double> getTotalSpentByDateRange(
    int userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      '''
      SELECT SUM(amount) as total
      FROM expenses
      WHERE user_id = ? AND date >= ? AND date <= ?
      ''',
      [
        userId,
        startDate.toIso8601String(),
        endDate.toIso8601String(),
      ],
    );

    return result.first['total'] as double? ?? 0.0;
  }

  // Get total spent by category for a user in a date range
  Future<Map<String, double>> getCategoryTotalsByDateRange(
    int userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await _dbHelper.database;
    final results = await db.rawQuery(
      '''
      SELECT category, SUM(amount) as total
      FROM expenses
      WHERE user_id = ? AND date >= ? AND date <= ?
      GROUP BY category
      ORDER BY total DESC
      ''',
      [
        userId,
        startDate.toIso8601String(),
        endDate.toIso8601String(),
      ],
    );

    return Map.fromEntries(
      results.map((row) => MapEntry(
        row['category'] as String,
        row['total'] as double,
      )),
    );
  }

  // Get expense count for a user
  Future<int> getExpenseCount(int userId) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM expenses WHERE user_id = ?',
      [userId],
    );
    return result.first['count'] as int;
  }

  // Get recent expenses for a user
  Future<List<Expense>> getRecentExpenses(int userId, {int limit = 10}) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'expenses',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
      limit: limit,
    );

    return List.generate(maps.length, (i) {
      return Expense.fromMap(maps[i]);
    });
  }

  // Get expenses by amount range
  Future<List<Expense>> getExpensesByAmountRange(
    int userId,
    double minAmount,
    double maxAmount,
  ) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'expenses',
      where: 'user_id = ? AND amount >= ? AND amount <= ?',
      whereArgs: [userId, minAmount, maxAmount],
      orderBy: 'date DESC',
    );

    return List.generate(maps.length, (i) {
      return Expense.fromMap(maps[i]);
    });
  }

  // Search expenses by description
  Future<List<Expense>> searchExpenses(int userId, String query) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'expenses',
      where: 'user_id = ? AND (description LIKE ? OR category LIKE ? OR note LIKE ?)',
      whereArgs: [userId, '%$query%', '%$query%', '%$query%'],
      orderBy: 'date DESC',
    );

    return List.generate(maps.length, (i) {
      return Expense.fromMap(maps[i]);
    });
  }

  // Get monthly spending trend
  Future<List<Map<String, dynamic>>> getMonthlySpendingTrend(
    int userId,
    int months,
  ) async {
    final db = await _dbHelper.database;
    final endDate = DateTime.now();
    final startDate = DateTime(endDate.year, endDate.month - months + 1, 1);

    final results = await db.rawQuery(
      '''
      SELECT
        strftime('%Y-%m', date) as month,
        SUM(amount) as total
      FROM expenses
      WHERE user_id = ? AND date >= ?
      GROUP BY strftime('%Y-%m', date)
      ORDER BY month ASC
      ''',
      [userId, startDate.toIso8601String()],
    );

    return results;
  }

  // Delete all expenses for a user
  Future<int> deleteAllExpensesForUser(int userId) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'expenses',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }
}

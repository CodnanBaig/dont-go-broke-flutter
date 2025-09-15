import '../database/database_helper.dart';
import '../models/budget_model.dart';

class BudgetRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Create a new budget
  Future<int> createBudget(Budget budget) async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    final budgetWithTimestamps = budget.copyWith(
      createdAt: now,
      updatedAt: now,
    );
    return await db.insert('budgets', budgetWithTimestamps.toMap());
  }

  // Get budget by ID
  Future<Budget?> getBudgetById(int id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'budgets',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Budget.fromMap(maps.first);
    }
    return null;
  }

  // Get all budgets for a user
  Future<List<Budget>> getBudgetsByUserId(int userId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'budgets',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );

    return List.generate(maps.length, (i) {
      return Budget.fromMap(maps[i]);
    });
  }

  // Get active budgets for a user
  Future<List<Budget>> getActiveBudgets(int userId) async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    final List<Map<String, dynamic>> maps = await db.query(
      'budgets',
      where: 'user_id = ? AND is_active = 1 AND start_date <= ? AND end_date >= ?',
      whereArgs: [
        userId,
        now.toIso8601String(),
        now.toIso8601String(),
      ],
      orderBy: 'end_date ASC',
    );

    return List.generate(maps.length, (i) {
      return Budget.fromMap(maps[i]);
    });
  }

  // Get budgets by category
  Future<List<Budget>> getBudgetsByCategory(int userId, String category) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'budgets',
      where: 'user_id = ? AND category = ?',
      whereArgs: [userId, category],
      orderBy: 'created_at DESC',
    );

    return List.generate(maps.length, (i) {
      return Budget.fromMap(maps[i]);
    });
  }

  // Update budget
  Future<int> updateBudget(Budget budget) async {
    final db = await _dbHelper.database;
    final budgetWithUpdatedAt = budget.copyWith(
      updatedAt: DateTime.now(),
    );
    return await db.update(
      'budgets',
      budgetWithUpdatedAt.toMap(),
      where: 'id = ?',
      whereArgs: [budget.id],
    );
  }

  // Update spent amount for budget
  Future<int> updateSpentAmount(int budgetId, double spentAmount) async {
    final db = await _dbHelper.database;
    return await db.update(
      'budgets',
      {
        'spent_amount': spentAmount,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [budgetId],
    );
  }

  // Delete budget
  Future<int> deleteBudget(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'budgets',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Get budgets expiring soon (within next 7 days)
  Future<List<Budget>> getBudgetsExpiringSoon(int userId, {int days = 7}) async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    final futureDate = now.add(Duration(days: days));

    final List<Map<String, dynamic>> maps = await db.query(
      'budgets',
      where: 'user_id = ? AND is_active = 1 AND end_date >= ? AND end_date <= ?',
      whereArgs: [
        userId,
        now.toIso8601String(),
        futureDate.toIso8601String(),
      ],
      orderBy: 'end_date ASC',
    );

    return List.generate(maps.length, (i) {
      return Budget.fromMap(maps[i]);
    });
  }

  // Get budgets that are exceeded
  Future<List<Budget>> getExceededBudgets(int userId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'budgets',
      where: 'user_id = ? AND is_active = 1 AND spent_amount > amount',
      whereArgs: [userId],
      orderBy: 'spent_amount DESC',
    );

    return List.generate(maps.length, (i) {
      return Budget.fromMap(maps[i]);
    });
  }

  // Get budgets with high usage (>75%)
  Future<List<Budget>> getHighUsageBudgets(int userId, {double threshold = 0.75}) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'budgets',
      where: 'user_id = ? AND is_active = 1 AND (spent_amount / amount) > ?',
      whereArgs: [userId, threshold],
      orderBy: '(spent_amount / amount) DESC',
    );

    return List.generate(maps.length, (i) {
      return Budget.fromMap(maps[i]);
    });
  }

  // Calculate total budget amount for a user
  Future<double> getTotalBudgetAmount(int userId) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM budgets WHERE user_id = ? AND is_active = 1',
      [userId],
    );
    return result.first['total'] as double? ?? 0.0;
  }

  // Calculate total spent across all budgets for a user
  Future<double> getTotalSpentAcrossBudgets(int userId) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT SUM(spent_amount) as total FROM budgets WHERE user_id = ? AND is_active = 1',
      [userId],
    );
    return result.first['total'] as double? ?? 0.0;
  }

  // Get budget summary for a user
  Future<Map<String, dynamic>> getBudgetSummary(int userId) async {
    final db = await _dbHelper.database;

    final totalBudget = await getTotalBudgetAmount(userId);
    final totalSpent = await getTotalSpentAcrossBudgets(userId);
    final activeBudgets = await getActiveBudgets(userId);
    final exceededBudgets = await getExceededBudgets(userId);

    return {
      'total_budget': totalBudget,
      'total_spent': totalSpent,
      'remaining_budget': totalBudget - totalSpent,
      'active_budgets_count': activeBudgets.length,
      'exceeded_budgets_count': exceededBudgets.length,
      'usage_percentage': totalBudget > 0 ? (totalSpent / totalBudget) : 0.0,
    };
  }

  // Update spent amounts for all budgets based on expenses
  Future<void> updateAllBudgetSpentAmounts(int userId) async {
    final db = await _dbHelper.database;
    final budgets = await getActiveBudgets(userId);

    for (final budget in budgets) {
      final spentAmount = await _calculateSpentAmountForBudget(budget);
      await updateSpentAmount(int.parse(budget.id!), spentAmount);
    }
  }

  // Calculate spent amount for a specific budget
  Future<double> _calculateSpentAmountForBudget(Budget budget) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      '''
      SELECT SUM(amount) as total
      FROM expenses
      WHERE user_id = ? AND category = ? AND date >= ? AND date <= ?
      ''',
      [
        budget.userId,
        budget.category,
        budget.startDate.toIso8601String(),
        budget.endDate.toIso8601String(),
      ],
    );

    return result.first['total'] as double? ?? 0.0;
  }

  // Get budget performance over time
  Future<List<Map<String, dynamic>>> getBudgetPerformance(
    int userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await _dbHelper.database;
    final results = await db.rawQuery(
      '''
      SELECT
        strftime('%Y-%m', b.created_at) as month,
        SUM(b.amount) as budgeted,
        SUM(b.spent_amount) as spent
      FROM budgets b
      WHERE b.user_id = ? AND b.created_at >= ? AND b.created_at <= ?
      GROUP BY strftime('%Y-%m', b.created_at)
      ORDER BY month ASC
      ''',
      [
        userId,
        startDate.toIso8601String(),
        endDate.toIso8601String(),
      ],
    );

    return results;
  }

  // Delete all budgets for a user
  Future<int> deleteAllBudgetsForUser(int userId) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'budgets',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }
}

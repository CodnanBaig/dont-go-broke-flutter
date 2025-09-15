import '../database/database_helper.dart';
import '../models/category_model.dart';

class CategoryRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Create a new category
  Future<int> createCategory(Category category) async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    final categoryWithTimestamps = category.copyWith(
      createdAt: now,
      updatedAt: now,
    );
    return await db.insert('categories', categoryWithTimestamps.toMap());
  }

  // Get category by ID
  Future<Category?> getCategoryById(int id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Category.fromMap(maps.first);
    }
    return null;
  }

  // Get all categories for a user
  Future<List<Category>> getCategoriesByUserId(int userId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'categories',
      where: 'user_id = ? AND is_active = 1',
      whereArgs: [userId],
      orderBy: 'is_default DESC, name ASC',
    );

    return List.generate(maps.length, (i) {
      return Category.fromMap(maps[i]);
    });
  }

  // Get default categories for a user
  Future<List<Category>> getDefaultCategories(int userId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'categories',
      where: 'user_id = ? AND is_default = 1 AND is_active = 1',
      whereArgs: [userId],
      orderBy: 'name ASC',
    );

    return List.generate(maps.length, (i) {
      return Category.fromMap(maps[i]);
    });
  }

  // Get custom categories for a user
  Future<List<Category>> getCustomCategories(int userId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'categories',
      where: 'user_id = ? AND is_default = 0 AND is_active = 1',
      whereArgs: [userId],
      orderBy: 'name ASC',
    );

    return List.generate(maps.length, (i) {
      return Category.fromMap(maps[i]);
    });
  }

  // Update category
  Future<int> updateCategory(Category category) async {
    final db = await _dbHelper.database;
    final categoryWithUpdatedAt = category.copyWith(
      updatedAt: DateTime.now(),
    );
    return await db.update(
      'categories',
      categoryWithUpdatedAt.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  // Delete category (soft delete by setting is_active to 0)
  Future<int> deleteCategory(int id) async {
    final db = await _dbHelper.database;
    return await db.update(
      'categories',
      {
        'is_active': 0,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Permanently delete category
  Future<int> permanentlyDeleteCategory(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Check if category name exists for user
  Future<bool> categoryNameExists(int userId, String name, {int? excludeId}) async {
    final db = await _dbHelper.database;

    String whereClause = 'user_id = ? AND name = ? AND is_active = 1';
    List<dynamic> whereArgs = [userId, name];

    if (excludeId != null) {
      whereClause += ' AND id != ?';
      whereArgs.add(excludeId);
    }

    final List<Map<String, dynamic>> maps = await db.query(
      'categories',
      where: whereClause,
      whereArgs: whereArgs,
      limit: 1,
    );

    return maps.isNotEmpty;
  }

  // Get category names for a user
  Future<List<String>> getCategoryNames(int userId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'categories',
      columns: ['name'],
      where: 'user_id = ? AND is_active = 1',
      whereArgs: [userId],
      orderBy: 'name ASC',
    );

    return maps.map((map) => map['name'] as String).toList();
  }

  // Insert default categories for a new user
  Future<void> insertDefaultCategories(int userId) async {
    final defaultCategories = Category.getDefaultCategories(userId.toString());

    for (final category in defaultCategories) {
      await createCategory(category);
    }
  }

  // Get category by name for a user
  Future<Category?> getCategoryByName(int userId, String name) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'categories',
      where: 'user_id = ? AND name = ? AND is_active = 1',
      whereArgs: [userId, name],
    );

    if (maps.isNotEmpty) {
      return Category.fromMap(maps.first);
    }
    return null;
  }

  // Get category usage count (number of expenses using this category)
  Future<int> getCategoryUsageCount(int categoryId) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM expenses WHERE category = (SELECT name FROM categories WHERE id = ?)',
      [categoryId],
    );
    return result.first['count'] as int;
  }

  // Delete all categories for a user
  Future<int> deleteAllCategoriesForUser(int userId) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'categories',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }
}

import '../database/database_helper.dart';
import '../models/user_model.dart';

class UserRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Create a new user
  Future<int> createUser(User user) async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    final userWithTimestamps = user.copyWith(
      createdAt: now,
      updatedAt: now,
    );
    return await db.insert('users', userWithTimestamps.toMap());
  }

  // Get user by ID
  Future<User?> getUserById(int id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  // Get user by email
  Future<User?> getUserByEmail(String email) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );

    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  // Update user
  Future<int> updateUser(User user) async {
    final db = await _dbHelper.database;
    final userWithUpdatedAt = user.copyWith(
      updatedAt: DateTime.now(),
    );
    return await db.update(
      'users',
      userWithUpdatedAt.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  // Delete user
  Future<int> deleteUser(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Get all users (for admin purposes)
  Future<List<User>> getAllUsers() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('users');

    return List.generate(maps.length, (i) {
      return User.fromMap(maps[i]);
    });
  }

  // Update user's monthly salary
  Future<int> updateMonthlySalary(int userId, double salary) async {
    final db = await _dbHelper.database;
    return await db.update(
      'users',
      {
        'monthly_salary': salary,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  // Update user's current balance
  Future<int> updateCurrentBalance(int userId, double balance) async {
    final db = await _dbHelper.database;
    return await db.update(
      'users',
      {
        'current_balance': balance,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  // Update user's onboarding status
  Future<int> updateOnboardingStatus(int userId, bool completed) async {
    final db = await _dbHelper.database;
    return await db.update(
      'users',
      {
        'has_completed_onboarding': completed ? 1 : 0,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  // Authenticate user (check email and password hash)
  Future<User?> authenticateUser(String email, String passwordHash) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'email = ? AND password_hash = ?',
      whereArgs: [email, passwordHash],
    );

    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  // Check if email exists
  Future<bool> emailExists(String email) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    return maps.isNotEmpty;
  }
}

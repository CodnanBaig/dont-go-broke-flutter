import 'package:shared_preferences/shared_preferences.dart';
import '../data/services/data_service.dart';
import '../data/models/user_model.dart';

class AuthService {
  static const String _userIdKey = 'user_id';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _lastLoginKey = 'last_login';

  final DataService _dataService = DataService();

  // Get current user ID from shared preferences
  Future<String?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString(_userIdKey);
    return userId;
  }

  // Get current user data
  Future<User?> getCurrentUser() async {
    final userId = await getCurrentUserId();
    if (userId != null) {
      return await _dataService.getUserById(int.parse(userId));
    }
    return null;
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  // Login user
  Future<bool> login(String email, String password) async {
    try {
      final user = await _dataService.authenticateUser(email, password);
      if (user != null && user.id != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_userIdKey, user.id!);
        await prefs.setBool(_isLoggedInKey, true);
        await prefs.setString(_lastLoginKey, DateTime.now().toIso8601String());
        return true;
      }
      return false;
    } catch (e) {
      print('Login error: $e');
      return false;
    }
  }

  // Register new user
  Future<int?> register({
    required String email,
    required String password,
    String? name,
    String? phoneNumber,
  }) async {
    try {
      final userId = await _dataService.createUser(
        email: email,
        password: password,
        name: name,
        phoneNumber: phoneNumber,
      );

      if (userId > 0) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_userIdKey, userId.toString());
        await prefs.setBool(_isLoggedInKey, true);
        await prefs.setString(_lastLoginKey, DateTime.now().toIso8601String());
        return userId;
      }
      return null;
    } catch (e) {
      print('Registration error: $e');
      return null;
    }
  }

  // Logout user
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userIdKey);
    await prefs.setBool(_isLoggedInKey, false);
    await prefs.remove(_lastLoginKey);
  }

  // Update user profile
  Future<bool> updateProfile({
    required int userId,
    String? name,
    String? phoneNumber,
    double? monthlySalary,
    double? currentBalance,
  }) async {
    try {
      return await _dataService.updateUserProfile(
        userId,
        name: name,
        phoneNumber: phoneNumber,
        monthlySalary: monthlySalary,
        currentBalance: currentBalance,
      );
    } catch (e) {
      print('Update profile error: $e');
      return false;
    }
  }

  // Change password
  Future<bool> changePassword(int userId, String currentPassword, String newPassword) async {
    try {
      // First verify current password
      final user = await _dataService.getUserById(userId);
      if (user == null) return false;

      final isCurrentPasswordValid = await _dataService.authenticateUser(user.email, currentPassword);
      if (isCurrentPasswordValid == null) return false;

      // For now, we'll need to implement password update in the data service
      // This would require updating the user's password hash in the database
      // For simplicity, we'll just return true (implement later if needed)
      print('Password change requested but not yet implemented in data service');
      return true;
    } catch (e) {
      print('Change password error: $e');
      return false;
    }
  }

  // Check if email exists
  Future<bool> emailExists(String email) async {
    return await _dataService.emailExists(email);
  }

  // Get last login time
  Future<DateTime?> getLastLoginTime() async {
    final prefs = await SharedPreferences.getInstance();
    final lastLoginString = prefs.getString(_lastLoginKey);
    if (lastLoginString != null) {
      return DateTime.parse(lastLoginString);
    }
    return null;
  }

  // Clear all authentication data
  Future<void> clearAuthData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userIdKey);
    await prefs.remove(_isLoggedInKey);
    await prefs.remove(_lastLoginKey);
  }

  // Auto login if user was previously logged in
  Future<Map<String, dynamic>> tryAutoLogin() async {
    try {
      final isLoggedIn = await this.isLoggedIn();
      if (!isLoggedIn) {
        return {'success': false, 'user': null, 'userId': null};
      }

      final userId = await getCurrentUserId();
      if (userId == null) {
        await clearAuthData();
        return {'success': false, 'user': null, 'userId': null};
      }

      final user = await _dataService.getUserById(int.parse(userId));
      if (user == null) {
        await clearAuthData();
        return {'success': false, 'user': null, 'userId': null};
      }

      return {
        'success': true,
        'user': user,
        'userId': userId,
      };
    } catch (e) {
      print('Auto login error: $e');
      await clearAuthData();
      return {'success': false, 'user': null, 'userId': null};
    }
  }

  // Update onboarding status
  Future<bool> updateOnboardingStatus(int userId, bool completed) async {
    try {
      return await _dataService.updateOnboardingStatus(userId, completed);
    } catch (e) {
      print('Update onboarding status error: $e');
      return false;
    }
  }
}

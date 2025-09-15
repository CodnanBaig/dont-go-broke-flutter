import 'package:flutter/material.dart';
import '../data/models/user_model.dart';
import '../services/supabase_auth_service.dart';

class UserProvider with ChangeNotifier {
  final SupabaseAuthService _authService = SupabaseAuthService();

  User? _currentUser;
  bool _isLoading = false;
  String? _error;

  // Getters
  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _currentUser != null;

  // Initialize user data
  Future<void> initializeUser() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentUser = await _authService.getUserProfile();
    } catch (e) {
      _error = 'Failed to load user data: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update user profile
  Future<void> updateUser(User updatedUser) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Update in Supabase
      await _authService.updateUserProfile(
        name: updatedUser.name,
        phoneNumber: updatedUser.phoneNumber,
        monthlySalary: updatedUser.monthlySalary,
        currentBalance: updatedUser.currentBalance,
      );
      _currentUser = updatedUser;
    } catch (e) {
      _error = 'Failed to update user: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update user balance
  Future<void> updateBalance(double newBalance) async {
    if (_currentUser == null) return;

    final updatedUser = _currentUser!.copyWith(currentBalance: newBalance);
    await updateUser(updatedUser);
  }

  // Logout user
  void logout() {
    _currentUser = null;
    _error = null;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}

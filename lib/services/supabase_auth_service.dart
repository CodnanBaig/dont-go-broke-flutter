import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import 'supabase_service.dart';
import '../data/models/user_model.dart' as UserModel;

class SupabaseAuthService {
  static final SupabaseAuthService _instance = SupabaseAuthService._internal();
  static const String _usersTable = 'users';

  factory SupabaseAuthService() {
    return _instance;
  }

  SupabaseAuthService._internal();

  // Get current user from Supabase
  User? get currentUser => SupabaseService.currentUser;

  // Get current session
  Session? get currentSession => SupabaseService.currentSession;

  // Check if user is authenticated
  bool get isAuthenticated => SupabaseService.isAuthenticated;

  // Listen to auth state changes
  Stream<AuthState> get authStateChanges => SupabaseService.authStateChanges;

  // Sign up with email and password
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? name,
    String? phoneNumber,
  }) async {
    try {
      final response = await SupabaseService.client.auth.signUp(
        email: email,
        password: password,
        data: {
          'name': name,
          'phone_number': phoneNumber,
          'created_at': DateTime.now().toIso8601String(),
        },
      );

      // If signup successful, create user profile in database
      if (response.user != null && response.user!.emailConfirmedAt != null) {
        await _createUserProfile(
          userId: response.user!.id,
          email: email,
          name: name,
          phoneNumber: phoneNumber,
        );
      }

      return response;
    } catch (e) {
      debugPrint('Sign up error: $e');
      rethrow;
    }
  }

  // Sign in with email and password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await SupabaseService.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      // Update last login time
      if (response.user != null) {
        await _updateLastLogin(response.user!.id);
      }

      return response;
    } catch (e) {
      debugPrint('Sign in error: $e');
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await SupabaseService.signOut();
    } catch (e) {
      debugPrint('Sign out error: $e');
      rethrow;
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await SupabaseService.client.auth.resetPasswordForEmail(email);
    } catch (e) {
      debugPrint('Reset password error: $e');
      rethrow;
    }
  }

  // Update password
  Future<void> updatePassword(String newPassword) async {
    try {
      await SupabaseService.client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
    } catch (e) {
      debugPrint('Update password error: $e');
      rethrow;
    }
  }

  // Get user profile
  Future<UserModel.User?> getUserProfile() async {
    try {
      if (!isAuthenticated || currentUser == null) return null;

      final response = await SupabaseService.client
          .from(_usersTable)
          .select()
          .eq('id', currentUser!.id)
          .single();

      return UserModel.User.fromJson(response);
    } catch (e) {
      debugPrint('Get user profile error: $e');
      return null;
    }
  }

  // Update user profile
  Future<void> updateUserProfile({
    String? name,
    String? phoneNumber,
    double? monthlySalary,
    double? currentBalance,
  }) async {
    try {
      if (!isAuthenticated || currentUser == null) return;

      final updates = <String, dynamic>{};
      if (name != null) updates['name'] = name;
      if (phoneNumber != null) updates['phone_number'] = phoneNumber;
      if (monthlySalary != null) updates['monthly_salary'] = monthlySalary;
      if (currentBalance != null) updates['current_balance'] = currentBalance;
      updates['updated_at'] = DateTime.now().toIso8601String();

      await SupabaseService.client
          .from(_usersTable)
          .update(updates)
          .eq('id', currentUser!.id);
    } catch (e) {
      debugPrint('Update user profile error: $e');
      rethrow;
    }
  }

  // Update onboarding status
  Future<void> updateOnboardingStatus(bool completed) async {
    try {
      if (!isAuthenticated || currentUser == null) return;

      await SupabaseService.client
          .from(_usersTable)
          .update({
            'has_completed_onboarding': completed ? 1 : 0,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', currentUser!.id);
    } catch (e) {
      debugPrint('Update onboarding status error: $e');
      rethrow;
    }
  }

  // Check if email exists
  Future<bool> emailExists(String email) async {
    try {
      final response = await SupabaseService.client
          .from(_usersTable)
          .select('id')
          .eq('email', email)
          .limit(1);

      return response.isNotEmpty;
    } catch (e) {
      debugPrint('Check email exists error: $e');
      return false;
    }
  }

  // Private helper methods
  Future<void> _createUserProfile({
    required String userId,
    required String email,
    String? name,
    String? phoneNumber,
  }) async {
    try {
      await SupabaseService.client.from(_usersTable).insert({
        'id': userId,
        'email': email,
        'name': name,
        'phone_number': phoneNumber,
        'has_completed_onboarding': 0,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Create user profile error: $e');
      // Don't rethrow - profile creation failure shouldn't block signup
    }
  }

  Future<void> _updateLastLogin(String userId) async {
    try {
      await SupabaseService.client
          .from(_usersTable)
          .update({'last_login': DateTime.now().toIso8601String()})
          .eq('id', userId);
    } catch (e) {
      debugPrint('Update last login error: $e');
      // Don't rethrow - login should succeed even if this fails
    }
  }

  // Get last login time
  Future<DateTime?> getLastLoginTime() async {
    try {
      if (!isAuthenticated || currentUser == null) return null;

      final response = await SupabaseService.client
          .from(_usersTable)
          .select('last_login')
          .eq('id', currentUser!.id)
          .single();

      final lastLogin = response['last_login'];
      return lastLogin != null ? DateTime.parse(lastLogin) : null;
    } catch (e) {
      debugPrint('Get last login time error: $e');
      return null;
    }
  }

  // Auto login check (for existing sessions)
  Future<Map<String, dynamic>> tryAutoLogin() async {
    try {
      if (isAuthenticated && currentUser != null) {
        final userProfile = await getUserProfile();
        return {
          'success': true,
          'user': userProfile,
          'userId': currentUser!.id,
        };
      }
      return {'success': false, 'user': null, 'userId': null};
    } catch (e) {
      debugPrint('Auto login error: $e');
      return {'success': false, 'user': null, 'userId': null};
    }
  }
}


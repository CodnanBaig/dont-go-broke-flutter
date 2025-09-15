import 'package:test/test.dart';
import 'package:fuelwallet/data/models/user_model.dart';

void main() {
  group('User Model Tests', () {
    test('User creation with required fields', () {
      final user = User(
        email: 'test@example.com',
        passwordHash: 'hashed_password_123',
        name: 'Test User',
        monthlySalary: 50000.0,
        currentBalance: 45000.0,
      );

      expect(user.email, 'test@example.com');
      expect(user.passwordHash, 'hashed_password_123');
      expect(user.name, 'Test User');
      expect(user.monthlySalary, 50000.0);
      expect(user.currentBalance, 45000.0);
      expect(user.hasCompletedOnboarding, false); // default value
      expect(user.id, null); // not set
    });

    test('User copyWith method', () {
      final user = User(
        email: 'test@example.com',
        passwordHash: 'hashed_password_123',
        name: 'Test User',
        monthlySalary: 50000.0,
        currentBalance: 45000.0,
      );

      final updatedUser = user.copyWith(
        name: 'Updated Name',
        monthlySalary: 60000.0,
        hasCompletedOnboarding: true,
      );

      expect(updatedUser.name, 'Updated Name');
      expect(updatedUser.monthlySalary, 60000.0);
      expect(updatedUser.hasCompletedOnboarding, true);
      expect(updatedUser.email, user.email); // unchanged
      expect(updatedUser.passwordHash, user.passwordHash); // unchanged
    });

    test('User fromMap and toMap', () {
      final user = User(
        id: 1,
        email: 'test@example.com',
        passwordHash: 'hashed_password_123',
        name: 'Test User',
        monthlySalary: 50000.0,
        currentBalance: 45000.0,
        hasCompletedOnboarding: true,
      );

      final map = user.toMap();
      final userFromMap = User.fromMap(map);

      expect(userFromMap.id, user.id);
      expect(userFromMap.email, user.email);
      expect(userFromMap.passwordHash, user.passwordHash);
      expect(userFromMap.name, user.name);
      expect(userFromMap.monthlySalary, user.monthlySalary);
      expect(userFromMap.currentBalance, user.currentBalance);
      expect(userFromMap.hasCompletedOnboarding, user.hasCompletedOnboarding);
    });

    test('User equality and hashCode', () {
      final user1 = User(
        id: 1,
        email: 'test@example.com',
        passwordHash: 'hashed_password_123',
      );

      final user2 = User(
        id: 1,
        email: 'test@example.com',
        passwordHash: 'hashed_password_123',
      );

      final user3 = User(
        id: 2,
        email: 'test@example.com',
        passwordHash: 'hashed_password_123',
      );

      expect(user1, equals(user2));
      expect(user1.hashCode, equals(user2.hashCode));
      expect(user1, isNot(equals(user3)));
    });

    test('User toString', () {
      final user = User(
        id: 1,
        email: 'test@example.com',
        passwordHash: 'hashed_password_123',
        name: 'Test User',
      );

      final string = user.toString();
      expect(string, contains('User'));
      expect(string, contains('id: 1'));
      expect(string, contains('email: test@example.com'));
      expect(string, contains('name: Test User'));
    });
  });
}


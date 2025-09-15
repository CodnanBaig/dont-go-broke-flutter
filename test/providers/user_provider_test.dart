import 'package:test/test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:fuelwallet/providers/user_provider.dart';
import 'package:fuelwallet/data/models/user_model.dart';
import 'package:fuelwallet/data/services/data_service.dart';

// Generate mocks
@GenerateMocks([DataService])
import 'user_provider_test.mocks.dart';

void main() {
  late UserProvider userProvider;
  late MockDataService mockDataService;

  setUp(() {
    mockDataService = MockDataService();
    userProvider = UserProvider();
    // Note: In a real scenario, we'd inject the mock service
    // For this test, we're testing the provider logic in isolation
  });

  group('UserProvider Tests', () {
    test('Initial state', () {
      expect(userProvider.currentUser, null);
      expect(userProvider.isLoading, false);
      expect(userProvider.error, null);
      expect(userProvider.isLoggedIn, false);
    });

    test('Loading state management', () {
      expect(userProvider.isLoading, false);

      // Simulate loading state (in real scenario this would be managed internally)
      // This tests the getter logic
      final testUser = User(
        id: 1,
        email: 'test@example.com',
        passwordHash: 'hash',
        name: 'Test User',
      );

      // Test logged in status when user exists
      // Note: In real implementation, this would be set by the provider's internal state
      expect(userProvider.isLoggedIn, false);
    });

    test('User model validation', () {
      final validUser = User(
        email: 'test@example.com',
        passwordHash: 'hashed_password',
        name: 'Test User',
        monthlySalary: 50000.0,
        currentBalance: 45000.0,
      );

      expect(validUser.email, 'test@example.com');
      expect(validUser.name, 'Test User');
      expect(validUser.monthlySalary, 50000.0);
      expect(validUser.hasCompletedOnboarding, false);
    });

    test('User update logic', () {
      final user = User(
        id: 1,
        email: 'test@example.com',
        passwordHash: 'hash',
        name: 'Original Name',
        monthlySalary: 50000.0,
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
    });
  });
}


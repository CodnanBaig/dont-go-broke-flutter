# 🧪 FuelWallet Testing Guide

## Overview

FuelWallet includes a comprehensive testing suite covering unit tests, widget tests, integration tests, and automated testing tools.

## 🏗️ Test Structure

```
test/
├── data/
│   └── models/                    # Unit tests for data models
│       ├── user_model_test.dart
│       ├── expense_model_test.dart
│       └── budget_model_test.dart
├── providers/                     # Provider unit tests
│   └── user_provider_test.dart
├── presentation/                  # Widget tests
│   └── dashboard/
│       └── dashboard_test.dart
├── integration/                   # Integration tests
│   └── user_flow_test.dart
├── test_runner.dart              # Automated test runner
└── TESTING_GUIDE.md              # This guide
```

## 🛠️ Testing Tools & Frameworks

### 1. **Flutter Test Framework**
- **Unit Tests**: Test individual functions and classes
- **Widget Tests**: Test UI components in isolation
- **Integration Tests**: Test complete user flows

### 2. **Mockito**
- Mock dependencies for isolated testing
- Generate mock classes automatically

### 3. **Patrol** (Advanced Testing)
- Modern Flutter testing framework
- Native mobile testing capabilities
- Better test reliability

### 4. **Flutter Driver**
- Integration testing for complete app flows
- Can run on real devices

## 🚀 Running Tests

### Quick Test Run
```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/data/models/user_model_test.dart

# Run tests with coverage
flutter test --coverage
```

### Automated Test Runner
```bash
# Run comprehensive test suite
dart run test_runner.dart
```

### Integration Tests
```bash
# Run integration tests
flutter test integration_test/
```

## 📝 Test Categories

### 🔧 Unit Tests (`test/data/models/`)

**What to test:**
- Model creation with valid/invalid data
- `copyWith()` method functionality
- `toMap()` and `fromMap()` serialization
- Equality and `hashCode` implementation
- Business logic calculations

**Example:**
```dart
test('User creation with required fields', () {
  final user = User(
    email: 'test@example.com',
    passwordHash: 'hashed_password',
  );
  expect(user.email, 'test@example.com');
});
```

### 🎨 Widget Tests (`test/presentation/`)

**What to test:**
- Widget rendering with different states
- User interactions (taps, gestures)
- State changes and rebuilds
- Error states and loading states

**Example:**
```dart
testWidgets('Dashboard shows loading state', (tester) async {
  await tester.pumpWidget(const Dashboard());
  expect(find.byType(CircularProgressIndicator), findsOneWidget);
});
```

### 🔗 Integration Tests (`test/integration/`)

**What to test:**
- Complete user flows
- Navigation between screens
- Data persistence across app restarts
- Real device interactions

## 🎯 Key Test Scenarios

### 1. **Authentication Flow**
- [ ] User registration with valid data
- [ ] Login with correct credentials
- [ ] Invalid email/password handling
- [ ] Session persistence

### 2. **Expense Management**
- [ ] Add expense with all fields
- [ ] Edit existing expense
- [ ] Delete expense with confirmation
- [ ] Category filtering
- [ ] Date range filtering

### 3. **Budget System**
- [ ] Create budget with validation
- [ ] Progress tracking accuracy
- [ ] Budget alerts and warnings
- [ ] Spending limit enforcement

### 4. **UI Components**
- [ ] Dashboard data display
- [ ] Tab navigation
- [ ] Form validations
- [ ] Error state handling

## 📊 Test Coverage Goals

- **Unit Tests**: 80%+ coverage for models and business logic
- **Widget Tests**: 70%+ coverage for UI components
- **Integration Tests**: Key user flows covered
- **Edge Cases**: Error scenarios and boundary conditions

## 🔧 Mock Data Setup

### Test User Data
```dart
final testUser = User(
  id: 1,
  email: 'test@fuelwallet.com',
  passwordHash: 'test_hash',
  name: 'Test User',
  monthlySalary: 50000.0,
  currentBalance: 45000.0,
  hasCompletedOnboarding: true,
);
```

### Test Expenses
```dart
final testExpenses = [
  Expense(
    id: 1,
    userId: 1,
    description: 'Grocery Shopping',
    amount: 2500.0,
    category: 'Food',
    date: DateTime.now(),
  ),
];
```

## 🚨 Common Testing Issues

### 1. **Provider Dependencies**
```dart
// ✅ Correct: Wrap with MultiProvider
await tester.pumpWidget(
  MultiProvider(
    providers: [...],
    child: const MyApp(),
  ),
);
```

### 2. **Async Operations**
```dart
// ✅ Correct: Wait for async operations
await tester.pumpAndSettle();
expect(find.text('Loaded'), findsOneWidget);
```

### 3. **Mock Setup**
```dart
// ✅ Correct: Use Mockito annotations
@GenerateMocks([DataService])
import 'user_provider_test.mocks.dart';
```

## 📈 CI/CD Integration

### GitHub Actions Example
```yaml
name: Flutter Tests
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
      - run: flutter test --coverage
      - uses: codecov/codecov-action@v3
```

## 🎯 Best Practices

### 1. **Test Naming**
```dart
// ✅ Good
test('User creation with valid data succeeds')

// ❌ Bad
test('User test')
```

### 2. **Test Organization**
```dart
group('User Model Tests', () {
  test('creation with required fields', () {});
  test('copyWith method', () {});
  test('serialization', () {});
});
```

### 3. **Arrange-Act-Assert Pattern**
```dart
test('User login succeeds', () {
  // Arrange
  final authService = MockAuthService();

  // Act
  final result = authService.login('user@example.com', 'password');

  // Assert
  expect(result, isTrue);
});
```

## 📋 Test Checklist

### Pre-Release Testing
- [ ] All unit tests pass
- [ ] Widget tests cover major UI components
- [ ] Integration tests verify key flows
- [ ] Test coverage meets targets
- [ ] No test regressions
- [ ] CI/CD pipeline passes

### Performance Testing
- [ ] App startup time < 3 seconds
- [ ] UI rendering smooth (60fps)
- [ ] Memory usage stable
- [ ] No memory leaks

## 🔍 Debugging Tests

### Common Issues
1. **Provider not found**: Ensure MultiProvider setup
2. **Async timing**: Use `pumpAndSettle()`
3. **Mock setup**: Regenerate mocks after changes
4. **Platform dependencies**: Use platform-specific test setup

### Debug Commands
```bash
# Run single test with verbose output
flutter test test/data/models/user_model_test.dart -v

# Run tests with stack trace
flutter test --verbose

# Debug specific test
flutter test --plain-name "User creation"
```

## 📚 Resources

- [Flutter Testing Documentation](https://flutter.dev/docs/testing)
- [Mockito Package](https://pub.dev/packages/mockito)
- [Patrol Testing](https://patrol.leancode.co/)
- [Effective Dart Testing](https://dart.dev/guides/testing)

---

## 🎯 Next Steps

1. **Run the test suite**: `flutter test`
2. **Check coverage**: `flutter test --coverage`
3. **Add more tests**: Focus on uncovered areas
4. **Integration testing**: Set up Patrol for advanced scenarios
5. **CI/CD setup**: Automate testing in your pipeline

**Happy Testing! 🧪**


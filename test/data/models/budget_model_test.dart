import 'package:test/test.dart';
import 'package:fuelwallet/data/models/budget_model.dart';

void main() {
  group('Budget Model Tests', () {
    final startDate = DateTime(2024, 1, 1);
    final endDate = DateTime(2024, 1, 31);

    test('Budget creation with required fields', () {
      final budget = Budget(
        userId: 1,
        name: 'Monthly Food Budget',
        amount: 10000.0,
        category: 'Food',
        startDate: startDate,
        endDate: endDate,
      );

      expect(budget.userId, 1);
      expect(budget.name, 'Monthly Food Budget');
      expect(budget.amount, 10000.0);
      expect(budget.category, 'Food');
      expect(budget.startDate, startDate);
      expect(budget.endDate, endDate);
      expect(budget.spentAmount, 0.0); // default
      expect(budget.isActive, true); // default
      expect(budget.period, 'monthly'); // default
    });

    test('Budget creation with all fields', () {
      final budget = Budget(
        id: 1,
        userId: 1,
        name: 'Weekly Entertainment',
        amount: 2000.0,
        category: 'Entertainment',
        startDate: startDate,
        endDate: endDate,
        spentAmount: 1500.0,
        isActive: true,
        period: 'weekly',
      );

      expect(budget.id, 1);
      expect(budget.spentAmount, 1500.0);
      expect(budget.period, 'weekly');
    });

    test('Budget copyWith method', () {
      final budget = Budget(
        userId: 1,
        name: 'Test Budget',
        amount: 5000.0,
        category: 'Test',
        startDate: startDate,
        endDate: endDate,
      );

      final updatedBudget = budget.copyWith(
        name: 'Updated Budget',
        spentAmount: 2500.0,
        isActive: false,
      );

      expect(updatedBudget.name, 'Updated Budget');
      expect(updatedBudget.spentAmount, 2500.0);
      expect(updatedBudget.isActive, false);
      expect(updatedBudget.amount, budget.amount); // unchanged
      expect(updatedBudget.category, budget.category); // unchanged
    });

    test('Budget fromMap and toMap', () {
      final budget = Budget(
        id: 1,
        userId: 1,
        name: 'Transport Budget',
        amount: 3000.0,
        category: 'Transport',
        startDate: startDate,
        endDate: endDate,
        spentAmount: 1200.0,
        isActive: true,
        period: 'monthly',
      );

      final map = budget.toMap();
      final budgetFromMap = Budget.fromMap(map);

      expect(budgetFromMap.id, budget.id);
      expect(budgetFromMap.userId, budget.userId);
      expect(budgetFromMap.name, budget.name);
      expect(budgetFromMap.amount, budget.amount);
      expect(budgetFromMap.category, budget.category);
      expect(budgetFromMap.startDate.millisecondsSinceEpoch, budget.startDate.millisecondsSinceEpoch);
      expect(budgetFromMap.endDate.millisecondsSinceEpoch, budget.endDate.millisecondsSinceEpoch);
      expect(budgetFromMap.spentAmount, budget.spentAmount);
      expect(budgetFromMap.isActive, budget.isActive);
      expect(budgetFromMap.period, budget.period);
    });

    test('Budget calculated properties', () {
      final budget = Budget(
        userId: 1,
        name: 'Test Budget',
        amount: 5000.0,
        category: 'Test',
        startDate: startDate,
        endDate: endDate,
        spentAmount: 3000.0,
      );

      expect(budget.remainingAmount, 2000.0);
      expect(budget.usagePercentage, 0.6); // 3000/5000
      expect(budget.isExceeded, false);

      // Test exceeded budget
      final exceededBudget = budget.copyWith(spentAmount: 6000.0);
      expect(exceededBudget.isExceeded, true);
      expect(exceededBudget.remainingAmount, -1000.0);
      expect(exceededBudget.usagePercentage, 1.2);
    });

    test('Budget status calculation', () {
      final budget = Budget(
        userId: 1,
        name: 'Test Budget',
        amount: 10000.0,
        category: 'Test',
        startDate: startDate,
        endDate: endDate,
      );

      // Good status (< 75%)
      final goodBudget = budget.copyWith(spentAmount: 5000.0);
      expect(goodBudget.status, 'good');

      // Warning status (75-89%)
      final warningBudget = budget.copyWith(spentAmount: 8000.0);
      expect(warningBudget.status, 'warning');

      // Critical status (90-99%)
      final criticalBudget = budget.copyWith(spentAmount: 9500.0);
      expect(criticalBudget.status, 'critical');

      // Exceeded status (100%+)
      final exceededBudget = budget.copyWith(spentAmount: 11000.0);
      expect(exceededBudget.status, 'exceeded');
    });

    test('Budget active date check', () {
      final budget = Budget(
        userId: 1,
        name: 'Monthly Budget',
        amount: 5000.0,
        category: 'Test',
        startDate: startDate,
        endDate: endDate,
      );

      // Date within range
      final withinRange = DateTime(2024, 1, 15);
      expect(budget.isActiveForDate(withinRange), true);

      // Date before start
      final beforeStart = DateTime(2023, 12, 31);
      expect(budget.isActiveForDate(beforeStart), false);

      // Date after end
      final afterEnd = DateTime(2024, 2, 1);
      expect(budget.isActiveForDate(afterEnd), false);

      // Boundary dates
      expect(budget.isActiveForDate(startDate), true);
      expect(budget.isActiveForDate(endDate), true);
    });

    test('Budget equality and hashCode', () {
      final budget1 = Budget(
        id: 1,
        userId: 1,
        name: 'Test Budget',
        amount: 5000.0,
        category: 'Test',
        startDate: startDate,
        endDate: endDate,
      );

      final budget2 = Budget(
        id: 1,
        userId: 1,
        name: 'Test Budget',
        amount: 5000.0,
        category: 'Test',
        startDate: startDate,
        endDate: endDate,
      );

      final budget3 = Budget(
        id: 2,
        userId: 1,
        name: 'Test Budget',
        amount: 5000.0,
        category: 'Test',
        startDate: startDate,
        endDate: endDate,
      );

      expect(budget1, equals(budget2));
      expect(budget1.hashCode, equals(budget2.hashCode));
      expect(budget1, isNot(equals(budget3)));
    });

    test('Budget toString', () {
      final budget = Budget(
        id: 1,
        userId: 1,
        name: 'Test Budget',
        amount: 5000.0,
        spentAmount: 3000.0,
        category: 'Test Category',
        startDate: startDate,
        endDate: endDate,
      );

      final string = budget.toString();
      expect(string, contains('Budget'));
      expect(string, contains('id: 1'));
      expect(string, contains('name: Test Budget'));
      expect(string, contains('amount: 5000.0'));
      expect(string, contains('spentAmount: 3000.0'));
    });
  });
}


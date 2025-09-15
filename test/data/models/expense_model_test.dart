import 'package:test/test.dart';
import 'package:fuelwallet/data/models/expense_model.dart';

void main() {
  group('Expense Model Tests', () {
    final testDate = DateTime(2024, 1, 15, 10, 30);

    test('Expense creation with required fields', () {
      final expense = Expense(
        userId: 1,
        description: 'Grocery Shopping',
        amount: 2500.50,
        category: 'Food',
        date: testDate,
      );

      expect(expense.userId, 1);
      expect(expense.description, 'Grocery Shopping');
      expect(expense.amount, 2500.50);
      expect(expense.category, 'Food');
      expect(expense.date, testDate);
      expect(expense.isRecurring, false); // default
      expect(expense.note, null);
      expect(expense.paymentMethod, null);
    });

    test('Expense creation with all fields', () {
      final expense = Expense(
        id: 1,
        userId: 1,
        description: 'Monthly Rent',
        amount: 15000.0,
        category: 'Housing',
        date: testDate,
        isRecurring: true,
        note: 'Paid via UPI',
        paymentMethod: 'UPI',
      );

      expect(expense.id, 1);
      expect(expense.isRecurring, true);
      expect(expense.note, 'Paid via UPI');
      expect(expense.paymentMethod, 'UPI');
    });

    test('Expense copyWith method', () {
      final expense = Expense(
        userId: 1,
        description: 'Coffee',
        amount: 150.0,
        category: 'Food',
        date: testDate,
      );

      final updatedExpense = expense.copyWith(
        description: 'Starbucks Coffee',
        amount: 200.0,
        note: 'With friends',
      );

      expect(updatedExpense.description, 'Starbucks Coffee');
      expect(updatedExpense.amount, 200.0);
      expect(updatedExpense.note, 'With friends');
      expect(updatedExpense.category, expense.category); // unchanged
      expect(updatedExpense.date, expense.date); // unchanged
    });

    test('Expense fromMap and toMap', () {
      final expense = Expense(
        id: 1,
        userId: 1,
        description: 'Movie Tickets',
        amount: 800.0,
        category: 'Entertainment',
        date: testDate,
        isRecurring: false,
        note: 'Bollywood movie',
        paymentMethod: 'Card',
      );

      final map = expense.toMap();
      final expenseFromMap = Expense.fromMap(map);

      expect(expenseFromMap.id, expense.id);
      expect(expenseFromMap.userId, expense.userId);
      expect(expenseFromMap.description, expense.description);
      expect(expenseFromMap.amount, expense.amount);
      expect(expenseFromMap.category, expense.category);
      expect(expenseFromMap.date.millisecondsSinceEpoch, expense.date.millisecondsSinceEpoch);
      expect(expenseFromMap.isRecurring, expense.isRecurring);
      expect(expenseFromMap.note, expense.note);
      expect(expenseFromMap.paymentMethod, expense.paymentMethod);
    });

    test('Expense equality and hashCode', () {
      final expense1 = Expense(
        id: 1,
        userId: 1,
        description: 'Test Expense',
        amount: 100.0,
        category: 'Test',
        date: testDate,
      );

      final expense2 = Expense(
        id: 1,
        userId: 1,
        description: 'Test Expense',
        amount: 100.0,
        category: 'Test',
        date: testDate,
      );

      final expense3 = Expense(
        id: 2,
        userId: 1,
        description: 'Test Expense',
        amount: 100.0,
        category: 'Test',
        date: testDate,
      );

      expect(expense1, equals(expense2));
      expect(expense1.hashCode, equals(expense2.hashCode));
      expect(expense1, isNot(equals(expense3)));
    });

    test('Expense toString', () {
      final expense = Expense(
        id: 1,
        userId: 1,
        description: 'Test Expense',
        amount: 500.0,
        category: 'Test Category',
        date: testDate,
      );

      final string = expense.toString();
      expect(string, contains('Expense'));
      expect(string, contains('id: 1'));
      expect(string, contains('description: Test Expense'));
      expect(string, contains('amount: 500.0'));
    });
  });
}


import 'dart:convert';
import 'package:flutter_sms_inbox/flutter_sms_inbox.dart';
import 'package:permission_handler/permission_handler.dart';
import '../data/services/data_service.dart';

// Mock SMS classes for when the package is not available
class MockSmsMessage {
  final String? address;
  final String? body;
  final DateTime? date;
  final bool? read;
  final int? threadId;

  MockSmsMessage({
    this.address,
    this.body,
    this.date,
    this.read,
    this.threadId,
  });
}

class MockSmsQuery {
  Future<List<MockSmsMessage>> getAllSms() async {
    return [];
  }

  Future<List<MockSmsMessage>> querySms({
    String? address,
    int? count,
    dynamic sort,
  }) async {
    return [];
  }
}

class ParsedTransaction {
  final double amount;
  final String merchant;
  final String category;
  final String description;
  final DateTime date;
  final String bankName;
  final bool isDebit;
  final bool isCredit;

  ParsedTransaction({
    required this.amount,
    required this.merchant,
    required this.category,
    required this.description,
    required this.date,
    required this.bankName,
    this.isDebit = true,
    this.isCredit = false,
  });

  @override
  String toString() {
    return 'ParsedTransaction{amount: $amount, merchant: $merchant, category: $category, isDebit: $isDebit}';
  }
}

class SmsService {
  final DataService _dataService = DataService();

  // Use dynamic typing to handle potential import issues
  dynamic _smsQuery;

  SmsService() {
    try {
      _smsQuery = SmsQuery();
    } catch (e) {
      print('SMS package not available: $e');
      _smsQuery = null;
    }
  }

  // SMS sender patterns for different banks and services
  final Map<String, Map<String, dynamic>> _bankPatterns = {
    'SBI': {
      'senders': ['SBI', 'SBICARD', 'SBIUPI', 'SBIPAY'],
      'debitPattern': RegExp(
        r'(?:debited|withdrawn|spent|paid|transaction).*?(?:INR|Rs\.?)\s*(\d+(?:,\d+)*(?:\.\d{2})?)',
        caseSensitive: false,
      ),
      'creditPattern': RegExp(
        r'(?:credited|deposited|received).*?(?:INR|Rs\.?)\s*(\d+(?:,\d+)*(?:\.\d{2})?)',
        caseSensitive: false,
      ),
      'merchantPattern': RegExp(
        r'(?:at|to|on|with)\s+([A-Za-z0-9&\s]+?)(?:\s*(?:on|at|through|via)|\s*$)',
        caseSensitive: false,
      ),
    },
    'HDFC': {
      'senders': ['HDFC', 'HDFCBK', 'HDFCBNK', 'HDFC-UPI'],
      'debitPattern': RegExp(
        r'(?:debited|spent|paid).*?(?:INR|Rs\.?)\s*(\d+(?:,\d+)*(?:\.\d{2})?)',
        caseSensitive: false,
      ),
      'creditPattern': RegExp(
        r'(?:credited|received).*?(?:INR|Rs\.?)\s*(\d+(?:,\d+)*(?:\.\d{2})?)',
        caseSensitive: false,
      ),
      'merchantPattern': RegExp(
        r'(?:at|to|on)\s+([A-Za-z0-9&\s]+?)(?:\s*(?:on|at)|\s*$)',
        caseSensitive: false,
      ),
    },
    'ICICI': {
      'senders': ['ICICI', 'ICICIB', 'ICICI-UPI', 'ICICIBK'],
      'debitPattern': RegExp(
        r'(?:debited|spent|paid).*?(?:INR|Rs\.?)\s*(\d+(?:,\d+)*(?:\.\d{2})?)',
        caseSensitive: false,
      ),
      'creditPattern': RegExp(
        r'(?:credited|received).*?(?:INR|Rs\.?)\s*(\d+(?:,\d+)*(?:\.\d{2})?)',
        caseSensitive: false,
      ),
      'merchantPattern': RegExp(
        r'(?:at|to|on)\s+([A-Za-z0-9&\s]+?)(?:\s*(?:on|at)|\s*$)',
        caseSensitive: false,
      ),
    },
    'AXIS': {
      'senders': ['AXIS', 'AXISBK', 'AXISBNK'],
      'debitPattern': RegExp(
        r'(?:debited|spent|paid).*?(?:INR|Rs\.?)\s*(\d+(?:,\d+)*(?:\.\d{2})?)',
        caseSensitive: false,
      ),
      'creditPattern': RegExp(
        r'(?:credited|received).*?(?:INR|Rs\.?)\s*(\d+(?:,\d+)*(?:\.\d{2})?)',
        caseSensitive: false,
      ),
      'merchantPattern': RegExp(
        r'(?:at|to|on)\s+([A-Za-z0-9&\s]+?)(?:\s*(?:on|at)|\s*$)',
        caseSensitive: false,
      ),
    },
    'PAYTM': {
      'senders': ['PAYTM', 'PAYTMPAY', 'PYTMPAY'],
      'debitPattern': RegExp(
        r'(?:debited|spent|paid).*?(?:INR|Rs\.?)\s*(\d+(?:,\d+)*(?:\.\d{2})?)',
        caseSensitive: false,
      ),
      'creditPattern': RegExp(
        r'(?:credited|received).*?(?:INR|Rs\.?)\s*(\d+(?:,\d+)*(?:\.\d{2})?)',
        caseSensitive: false,
      ),
      'merchantPattern': RegExp(
        r'(?:to|at)\s+([A-Za-z0-9&\s]+?)(?:\s*(?:on|at)|\s*$)',
        caseSensitive: false,
      ),
    },
    'GPAY': {
      'senders': ['GPAY', 'GOOGLEPAY', 'GOOGLE'],
      'debitPattern': RegExp(
        r'(?:debited|spent|paid).*?(?:INR|Rs\.?)\s*(\d+(?:,\d+)*(?:\.\d{2})?)',
        caseSensitive: false,
      ),
      'creditPattern': RegExp(
        r'(?:credited|received).*?(?:INR|Rs\.?)\s*(\d+(?:,\d+)*(?:\.\d{2})?)',
        caseSensitive: false,
      ),
      'merchantPattern': RegExp(
        r'(?:to|at)\s+([A-Za-z0-9&\s]+?)(?:\s*(?:on|at)|\s*$)',
        caseSensitive: false,
      ),
    },
    'PHONEPE': {
      'senders': ['PHONEPE', 'PPAY', 'PHONEPAY'],
      'debitPattern': RegExp(
        r'(?:debited|spent|paid).*?(?:INR|Rs\.?)\s*(\d+(?:,\d+)*(?:\.\d{2})?)',
        caseSensitive: false,
      ),
      'creditPattern': RegExp(
        r'(?:credited|received).*?(?:INR|Rs\.?)\s*(\d+(?:,\d+)*(?:\.\d{2})?)',
        caseSensitive: false,
      ),
      'merchantPattern': RegExp(
        r'(?:to|at)\s+([A-Za-z0-9&\s]+?)(?:\s*(?:on|at)|\s*$)',
        caseSensitive: false,
      ),
    },
  };

  // Request SMS permission
  Future<bool> requestSmsPermission() async {
    final status = await Permission.sms.request();
    return status.isGranted;
  }

  // Check SMS permission status
  Future<bool> hasSmsPermission() async {
    final status = await Permission.sms.status;
    return status.isGranted;
  }

  // Get all SMS messages
  Future<List<dynamic>> getAllSms() async {
    if (!await hasSmsPermission()) {
      throw Exception('SMS permission not granted');
    }

    if (_smsQuery == null) {
      print('SMS functionality not available');
      return [];
    }

    try {
      final messages = await _smsQuery.getAllSms;
      return messages ?? [];
    } catch (e) {
      print('Error getting SMS messages: $e');
      return [];
    }
  }

  // Get SMS messages from specific senders
  Future<List<dynamic>> getBankSms({int limit = 50}) async {
    if (!await hasSmsPermission()) {
      throw Exception('SMS permission not granted');
    }

    if (_smsQuery == null) {
      print('SMS functionality not available');
      return [];
    }

    try {
      final allSenders = _bankPatterns.values
          .expand((bank) => bank['senders'] as List<String>)
          .toList();

      final messages = await _smsQuery.querySms(
        address: allSenders.isNotEmpty ? allSenders : null,
        count: limit,
        sort: _getSortOrder(),
      );

      return messages ?? [];
    } catch (e) {
      print('Error getting bank SMS: $e');
      return [];
    }
  }

  // Helper method to get sort order safely
  dynamic _getSortOrder() {
    try {
      // Try to get OrderBy from the SMS package if available
      return null; // For now, just return null since SMS package might not be available
    } catch (e) {
      return null;
    }
  }

  // Parse transaction from SMS message
  ParsedTransaction? parseTransaction(dynamic sms) {
    final body = sms.body?.toLowerCase() ?? '';
    final sender = sms.address?.toUpperCase() ?? '';

    // Find matching bank pattern
    String? bankName;
    Map<String, dynamic>? bankPattern;

    for (final entry in _bankPatterns.entries) {
      final senders = entry.value['senders'] as List<String>;
      if (senders.any((s) => sender.contains(s))) {
        bankName = entry.key;
        bankPattern = entry.value;
        break;
      }
    }

    if (bankPattern == null) return null;

    // Check for debit transaction
    final debitPattern = bankPattern['debitPattern'] as RegExp;
    final creditPattern = bankPattern['creditPattern'] as RegExp;
    final merchantPattern = bankPattern['merchantPattern'] as RegExp;

    double? amount;
    bool isDebit = false;
    bool isCredit = false;

    // Try debit pattern first
    final debitMatch = debitPattern.firstMatch(body);
    if (debitMatch != null && debitMatch.groupCount >= 1) {
      final amountStr = debitMatch.group(1)?.replaceAll(',', '');
      amount = double.tryParse(amountStr ?? '');
      isDebit = true;
    }

    // Try credit pattern if no debit found
    if (amount == null) {
      final creditMatch = creditPattern.firstMatch(body);
      if (creditMatch != null && creditMatch.groupCount >= 1) {
        final amountStr = creditMatch.group(1)?.replaceAll(',', '');
        amount = double.tryParse(amountStr ?? '');
        isCredit = true;
      }
    }

    if (amount == null) return null;

    // Extract merchant name
    String merchant = 'Unknown Merchant';
    final merchantMatch = merchantPattern.firstMatch(body);
    if (merchantMatch != null && merchantMatch.groupCount >= 1) {
      merchant = merchantMatch.group(1)?.trim() ?? 'Unknown Merchant';
      // Clean up merchant name
      merchant = merchant.replaceAll(RegExp(r'[^\w\s&]'), '').trim();
      if (merchant.isEmpty) merchant = 'Unknown Merchant';
    }

    // Determine category based on merchant
    final category = _determineCategory(merchant, body);

    // Create description
    final description = isDebit
        ? 'Payment to $merchant'
        : isCredit
            ? 'Received from $merchant'
            : 'Transaction with $merchant';

    return ParsedTransaction(
      amount: amount,
      merchant: merchant,
      category: category,
      description: description,
      date: sms.date ?? DateTime.now(),
      bankName: bankName ?? 'Unknown',
      isDebit: isDebit,
      isCredit: isCredit,
    );
  }

  // Determine category based on merchant and SMS content
  String _determineCategory(String merchant, String smsBody) {
    final merchantLower = merchant.toLowerCase();
    final bodyLower = smsBody.toLowerCase();

    // Food and Dining
    if (merchantLower.contains('swiggy') ||
        merchantLower.contains('zomato') ||
        merchantLower.contains('domino') ||
        merchantLower.contains('food') ||
        merchantLower.contains('restaurant') ||
        merchantLower.contains('cafe') ||
        bodyLower.contains('food') ||
        bodyLower.contains('restaurant')) {
      return 'Food';
    }

    // Transport
    if (merchantLower.contains('uber') ||
        merchantLower.contains('ola') ||
        merchantLower.contains('rapido') ||
        merchantLower.contains('taxi') ||
        merchantLower.contains('auto') ||
        merchantLower.contains('cab') ||
        bodyLower.contains('ride') ||
        bodyLower.contains('taxi')) {
      return 'Transport';
    }

    // Shopping
    if (merchantLower.contains('amazon') ||
        merchantLower.contains('flipkart') ||
        merchantLower.contains('bigbasket') ||
        merchantLower.contains('grofers') ||
        merchantLower.contains('blinkit') ||
        merchantLower.contains('myntra') ||
        merchantLower.contains('ajio') ||
        bodyLower.contains('shopping') ||
        bodyLower.contains('purchase')) {
      return 'Shopping';
    }

    // Entertainment
    if (merchantLower.contains('netflix') ||
        merchantLower.contains('prime') ||
        merchantLower.contains('hotstar') ||
        merchantLower.contains('altbalaji') ||
        merchantLower.contains('zee5') ||
        merchantLower.contains('movie') ||
        merchantLower.contains('cinema') ||
        bodyLower.contains('subscription') ||
        bodyLower.contains('entertainment')) {
      return 'Entertainment';
    }

    // Bills & Utilities
    if (merchantLower.contains('electricity') ||
        merchantLower.contains('water') ||
        merchantLower.contains('gas') ||
        merchantLower.contains('internet') ||
        merchantLower.contains('phone') ||
        merchantLower.contains('mobile') ||
        merchantLower.contains('broadband') ||
        bodyLower.contains('bill') ||
        bodyLower.contains('payment')) {
      return 'Bills';
    }

    // Health
    if (merchantLower.contains('apollo') ||
        merchantLower.contains('max') ||
        merchantLower.contains('medanta') ||
        merchantLower.contains('hospital') ||
        merchantLower.contains('clinic') ||
        merchantLower.contains('medical') ||
        merchantLower.contains('pharmacy') ||
        bodyLower.contains('medical') ||
        bodyLower.contains('health')) {
      return 'Medical';
    }

    // Fuel
    if (merchantLower.contains('petrol') ||
        merchantLower.contains('diesel') ||
        merchantLower.contains('fuel') ||
        merchantLower.contains('indian oil') ||
        merchantLower.contains('bharat petroleum') ||
        merchantLower.contains('hpcl') ||
        bodyLower.contains('fuel') ||
        bodyLower.contains('petrol')) {
      return 'Fuel';
    }

    // Groceries
    if (merchantLower.contains('grocery') ||
        merchantLower.contains('supermarket') ||
        merchantLower.contains('mart') ||
        merchantLower.contains('store') ||
        bodyLower.contains('grocery') ||
        bodyLower.contains('groceries')) {
      return 'Groceries';
    }

    // Default category
    return 'Others';
  }

  // Get recent transactions from SMS
  Future<List<ParsedTransaction>> getRecentTransactions({int limit = 20}) async {
    final smsMessages = await getBankSms(limit: limit * 2); // Get more SMS to account for non-transaction messages
    final transactions = <ParsedTransaction>[];

    for (final sms in smsMessages) {
      final transaction = parseTransaction(sms);
      if (transaction != null) {
        transactions.add(transaction);
        if (transactions.length >= limit) break;
      }
    }

    return transactions;
  }

  // Auto-add transaction to database
  Future<bool> autoAddTransaction(ParsedTransaction transaction, int userId) async {
    try {
      final expenseId = await _dataService.addExpense(
        userId: userId,
        description: transaction.description,
        amount: transaction.amount,
        category: transaction.category,
        date: transaction.date,
        isRecurring: false,
      );

      return expenseId > 0;
    } catch (e) {
      print('Error auto-adding transaction: $e');
      return false;
    }
  }

  // Get SMS parsing statistics
  Future<Map<String, dynamic>> getParsingStats() async {
    final smsMessages = await getBankSms(limit: 100);
    int totalParsed = 0;
    int totalFailed = 0;
    final categoryStats = <String, int>{};

    for (final sms in smsMessages) {
      final transaction = parseTransaction(sms);
      if (transaction != null) {
        totalParsed++;
        categoryStats[transaction.category] = (categoryStats[transaction.category] ?? 0) + 1;
      } else {
        totalFailed++;
      }
    }

    return {
      'totalSms': smsMessages.length,
      'totalParsed': totalParsed,
      'totalFailed': totalFailed,
      'successRate': smsMessages.isNotEmpty ? (totalParsed / smsMessages.length) * 100 : 0.0,
      'categoryStats': categoryStats,
    };
  }

  // Test SMS parsing with sample messages
  List<ParsedTransaction> testParsing() {
    final testMessages = [
      'Your SBI account has been debited with INR 250.00 for payment at Swiggy. Your current balance is INR 15750.00.',
      'HDFC Bank: Rs. 180.00 debited from your account for Uber ride. Available balance: Rs. 15420.00',
      'ICICI Bank Alert: Your account has been credited with INR 5000.00 from Amazon Pay. Available balance: INR 20320.00',
      'Axis Bank: Transaction of Rs. 3200.00 debited for online shopping at Flipkart. Balance: Rs. 18200.00',
      'Paytm: Rs. 649.00 debited for Netflix subscription. Available balance: Rs. 14351.00',
    ];

    final transactions = <ParsedTransaction>[];

    for (int i = 0; i < testMessages.length; i++) {
      final mockSms = MockSmsMessage(
        address: 'BANK${i + 1}',
        body: testMessages[i],
        date: DateTime.now().subtract(Duration(hours: i)),
        read: true,
        threadId: i,
      );

      final transaction = parseTransaction(mockSms);
      if (transaction != null) {
        transactions.add(transaction);
      }
    }

    return transactions;
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../services/sms_service.dart';

// Import MockSmsMessage from the SMS service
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

class SmsDemoScreen extends StatefulWidget {
  const SmsDemoScreen({Key? key}) : super(key: key);

  @override
  State<SmsDemoScreen> createState() => _SmsDemoScreenState();
}

class _SmsDemoScreenState extends State<SmsDemoScreen> with TickerProviderStateMixin {
  final SmsService _smsService = SmsService();
  final TextEditingController _smsController = TextEditingController();

  bool _isLoading = false;
  bool _hasPermission = false;
  ParsedTransaction? _parsedTransaction;
  List<ParsedTransaction> _recentTransactions = [];
  Map<String, dynamic>? _parsingStats;

  final List<String> _testSmsMessages = [
    'Your SBI account has been debited with INR 2,500.00 for payment at SWIGGY BANGALORE. Avl Bal: Rs.35,750.00. Not you? Call 1800-XXX-XXXX',
    'Rs.1,850.00 spent at UBER TRIP on 15-Sep-25. A/c XX5678 debited. Available Balance: Rs.33,900.00',
    'HDFC Bank: Rs.3,200.00 debited from your account for AMAZON PAYMENT on 15-Sep-25. Available balance: Rs.30,700.00',
    'ICICI Bank Alert: Your account has been credited with INR 5,000.00 from PAYTM PAYMENTS BANK. Available balance: INR 35,700.00',
    'Axis Bank: Rs.649.00 debited for NETFLIX SUBSCRIPTION on 15-Sep-25. Balance: Rs.35,051.00',
    'Paytm: Rs.450.00 credited to your account from FRIEND TRANSFER. Available balance: Rs.35,501.00',
    'GPAY: Rs.1,200.00 debited for DOMINOS PIZZA DELIVERY. Available balance: Rs.34,301.00',
  ];

  @override
  void initState() {
    super.initState();
    _checkSmsPermission();
    _loadParsingStats();
  }

  @override
  void dispose() {
    _smsController.dispose();
    super.dispose();
  }

  Future<void> _checkSmsPermission() async {
    final hasPermission = await _smsService.hasSmsPermission();
    setState(() => _hasPermission = hasPermission);

    if (hasPermission) {
      await _loadRecentTransactions();
    }
  }

  Future<void> _requestSmsPermission() async {
    setState(() => _isLoading = true);
    final granted = await _smsService.requestSmsPermission();
    setState(() {
      _hasPermission = granted;
      _isLoading = false;
    });

    if (granted) {
      Fluttertoast.showToast(
        msg: 'SMS permission granted!',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
        textColor: AppTheme.lightTheme.colorScheme.onSecondary,
      );
      await _loadRecentTransactions();
    } else {
      Fluttertoast.showToast(
        msg: 'SMS permission required for automatic parsing',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: AppTheme.lightTheme.colorScheme.error,
        textColor: AppTheme.lightTheme.colorScheme.onError,
      );
    }
  }

  Future<void> _loadRecentTransactions() async {
    if (!_hasPermission) return;

    try {
      final transactions = await _smsService.getRecentTransactions(limit: 10);
      setState(() => _recentTransactions = transactions);
    } catch (e) {
      print('Error loading recent transactions: $e');
      Fluttertoast.showToast(
        msg: 'Error loading SMS messages',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: AppTheme.lightTheme.colorScheme.error,
        textColor: AppTheme.lightTheme.colorScheme.onError,
      );
    }
  }

  Future<void> _loadParsingStats() async {
    try {
      final stats = await _smsService.getParsingStats();
      setState(() => _parsingStats = stats);
    } catch (e) {
      print('Error loading parsing stats: $e');
    }
  }

  void _parseSms(String smsText) {
    if (smsText.isEmpty) {
      setState(() => _parsedTransaction = null);
      return;
    }

    // Create a mock SMS message for parsing
    final mockSms = MockSmsMessage(
      address: 'BANK',
      body: smsText,
      date: DateTime.now(),
      read: true,
      threadId: 0,
    );

    final transaction = _smsService.parseTransaction(mockSms);
    setState(() => _parsedTransaction = transaction);
  }

  void _testAllParsing() {
    final testTransactions = _smsService.testParsing();
    setState(() => _recentTransactions = testTransactions);

    Fluttertoast.showToast(
      msg: 'Loaded ${testTransactions.length} test transactions!',
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
      textColor: AppTheme.lightTheme.colorScheme.onSecondary,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.lightTheme.colorScheme.surface,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            color: AppTheme.lightTheme.colorScheme.onSurface,
          ),
        ),
        title: Text(
          'SMS Parser Demo',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _testAllParsing,
            icon: CustomIconWidget(
              iconName: 'refresh',
              color: AppTheme.lightTheme.colorScheme.primary,
              size: 24,
            ),
            tooltip: 'Load Test Data',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Permission Status
            Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: _hasPermission
                    ? AppTheme.lightTheme.colorScheme.secondary.withValues(alpha: 0.1)
                    : AppTheme.lightTheme.colorScheme.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _hasPermission
                      ? AppTheme.lightTheme.colorScheme.secondary.withValues(alpha: 0.3)
                      : AppTheme.lightTheme.colorScheme.error.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  CustomIconWidget(
                    iconName: _hasPermission ? 'check_circle' : 'error_outline',
                    color: _hasPermission
                        ? AppTheme.lightTheme.colorScheme.secondary
                        : AppTheme.lightTheme.colorScheme.error,
                    size: 24,
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _hasPermission ? 'SMS Permission Granted' : 'SMS Permission Required',
                          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: _hasPermission
                                ? AppTheme.lightTheme.colorScheme.secondary
                                : AppTheme.lightTheme.colorScheme.error,
                          ),
                        ),
                        SizedBox(height: 0.5.h),
                        Text(
                          _hasPermission
                              ? 'You can read bank SMS messages automatically'
                              : 'Grant permission to automatically read bank transaction messages',
                          style: AppTheme.lightTheme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  if (!_hasPermission)
                    ElevatedButton(
                      onPressed: _isLoading ? null : _requestSmsPermission,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.lightTheme.colorScheme.error,
                        foregroundColor: AppTheme.lightTheme.colorScheme.onError,
                      ),
                      child: _isLoading
                          ? SizedBox(
                              width: 4.w,
                              height: 4.w,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppTheme.lightTheme.colorScheme.onError,
                                ),
                              ),
                            )
                          : Text('Grant'),
                    ),
                ],
              ),
            ),

            SizedBox(height: 3.h),

            // Parsing Stats
            if (_parsingStats != null) ...[
              Text(
                'Parsing Statistics',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 2.h),
              Container(
                padding: EdgeInsets.all(3.w),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: AppTheme.cardShadow,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      'Success Rate',
                      '${(_parsingStats!['successRate'] as double).toStringAsFixed(1)}%',
                      Icons.trending_up,
                      AppTheme.lightTheme.colorScheme.primary,
                    ),
                    _buildStatItem(
                      'Total SMS',
                      '${_parsingStats!['totalSms']}',
                      Icons.message,
                      AppTheme.lightTheme.colorScheme.secondary,
                    ),
                    _buildStatItem(
                      'Parsed',
                      '${_parsingStats!['totalParsed']}',
                      Icons.check_circle,
                      AppTheme.lightTheme.colorScheme.secondary,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 3.h),
            ],

            // Recent Transactions
            if (_hasPermission && _recentTransactions.isNotEmpty) ...[
              Text(
                'Recent Bank Transactions',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 2.h),
              ..._recentTransactions.map((transaction) => Container(
                    margin: EdgeInsets.only(bottom: 2.h),
                    padding: EdgeInsets.all(3.w),
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: AppTheme.cardShadow,
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(2.w),
                          decoration: BoxDecoration(
                            color: transaction.isDebit
                                ? AppTheme.lightTheme.colorScheme.error.withValues(alpha: 0.1)
                                : AppTheme.lightTheme.colorScheme.secondary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: CustomIconWidget(
                            iconName: transaction.isDebit ? 'arrow_downward' : 'arrow_upward',
                            color: transaction.isDebit
                                ? AppTheme.lightTheme.colorScheme.error
                                : AppTheme.lightTheme.colorScheme.secondary,
                            size: 16,
                          ),
                        ),
                        SizedBox(width: 3.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                transaction.merchant,
                                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '${transaction.bankName} • ${transaction.category}',
                                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${transaction.isDebit ? '-' : '+'}₹${transaction.amount.toStringAsFixed(0)}',
                          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: transaction.isDebit
                                ? AppTheme.lightTheme.colorScheme.error
                                : AppTheme.lightTheme.colorScheme.secondary,
                          ),
                        ),
                      ],
                    ),
                  )),
              SizedBox(height: 3.h),
            ],

            // Manual Testing Section
            Text(
              'Manual SMS Testing',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 2.h),
            TextField(
              controller: _smsController,
              onChanged: _parseSms,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Paste bank SMS here to test parsing...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            SizedBox(height: 2.h),

            // Test SMS Buttons
            Wrap(
              spacing: 2.w,
              runSpacing: 1.h,
              children: _testSmsMessages.map((sms) => SizedBox(
                    width: (100.w - 8.w) / 2,
                    child: ElevatedButton(
                      onPressed: () {
                        _smsController.text = sms;
                        _parseSms(sms);
                      },
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 2.w),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'Test SMS ${_testSmsMessages.indexOf(sms) + 1}',
                        style: TextStyle(fontSize: 12.sp),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )).toList(),
            ),

            // Parsed Result
            if (_parsedTransaction != null) ...[
              SizedBox(height: 3.h),
              Container(
                padding: EdgeInsets.all(3.w),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.secondary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '✅ Parsed Successfully!',
                      style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.lightTheme.colorScheme.secondary,
                      ),
                    ),
                    SizedBox(height: 1.h),
                    _buildResultRow('Amount', '₹${_parsedTransaction!.amount.toStringAsFixed(2)}'),
                    _buildResultRow('Merchant', _parsedTransaction!.merchant),
                    _buildResultRow('Category', _parsedTransaction!.category),
                    _buildResultRow('Bank', _parsedTransaction!.bankName),
                    _buildResultRow('Type', _parsedTransaction!.isDebit ? 'Debit' : 'Credit'),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(2.w),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: CustomIconWidget(
            iconName: icon.toString().split('.').last,
            color: color,
            size: 20,
          ),
        ),
        SizedBox(height: 1.h),
        Text(
          value,
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.h),
      child: Row(
        children: [
          SizedBox(
            width: 20.w,
            child: Text(
              '$label:',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTheme.lightTheme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

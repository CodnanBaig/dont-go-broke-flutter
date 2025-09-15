import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../services/sms_service.dart';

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

class SmsParserWidget extends StatelessWidget {
  final Function(double, String) onSmsDataParsed;

  const SmsParserWidget({
    super.key,
    required this.onSmsDataParsed,
  });

  void _showSmsParserBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _SmsParserBottomSheet(
        onSmsDataParsed: onSmsDataParsed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showSmsParserBottomSheet(context),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppTheme.lightTheme.colorScheme.outline,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'sms',
              color: AppTheme.lightTheme.primaryColor,
              size: 20,
            ),
            SizedBox(width: 2.w),
            Text(
              'Parse from SMS',
              style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                color: AppTheme.lightTheme.primaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmsParserBottomSheet extends StatefulWidget {
  final Function(double, String) onSmsDataParsed;

  const _SmsParserBottomSheet({
    required this.onSmsDataParsed,
  });

  @override
  State<_SmsParserBottomSheet> createState() => _SmsParserBottomSheetState();
}

class _SmsParserBottomSheetState extends State<_SmsParserBottomSheet> {
  final TextEditingController _smsController = TextEditingController();
  final SmsService _smsService = SmsService();

  bool _isLoading = false;
  bool _hasPermission = false;
  ParsedTransaction? _parsedTransaction;
  List<ParsedTransaction> _recentTransactions = [];

  final List<Map<String, dynamic>> _sampleSms = [
    {
      "text":
          "Dear Customer, Rs.1,250.00 debited from A/c XX1234 on 04-Sep-25 at SWIGGY BANGALORE. Avl Bal: Rs.45,750.00. Not you? Call 1800-XXX-XXXX",
      "amount": "1250.00",
      "merchant": "SWIGGY BANGALORE"
    },
    {
      "text":
          "Rs.850.00 spent at UBER TRIP on 04-Sep-25. A/c XX5678 debited. Available Balance: Rs.44,900.00",
      "amount": "850.00",
      "merchant": "UBER TRIP"
    },
    {
      "text":
          "Transaction Alert: Rs.2,100.00 debited from A/c XX9012 for AMAZON PAY on 04-Sep-25. Balance: Rs.42,800.00",
      "amount": "2100.00",
      "merchant": "AMAZON PAY"
    },
  ];

  @override
  void initState() {
    super.initState();
    _checkSmsPermission();
    _loadRecentTransactions();
  }

  Future<void> _checkSmsPermission() async {
    final hasPermission = await _smsService.hasSmsPermission();
    setState(() => _hasPermission = hasPermission);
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
      final transactions = await _smsService.getRecentTransactions(limit: 5);
      setState(() => _recentTransactions = transactions);
    } catch (e) {
      print('Error loading recent transactions: $e');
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

  void _useParsedData() {
    if (_parsedTransaction != null) {
      widget.onSmsDataParsed(_parsedTransaction!.amount, _parsedTransaction!.merchant);
      Navigator.pop(context);
    }
  }

  void _useRecentTransaction(ParsedTransaction transaction) {
    widget.onSmsDataParsed(transaction.amount, transaction.merchant);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 85.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 12.w,
            height: 0.5.h,
            margin: EdgeInsets.symmetric(vertical: 2.h),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.outline,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'sms',
                  color: AppTheme.lightTheme.primaryColor,
                  size: 24,
                ),
                SizedBox(width: 3.w),
                Text(
                  'Parse SMS Transaction',
                  style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: CustomIconWidget(
                    iconName: 'close',
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // SMS Permission Section
                  if (!_hasPermission) ...[
                    Container(
                      padding: EdgeInsets.all(3.w),
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.lightTheme.colorScheme.error.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              CustomIconWidget(
                                iconName: 'sms',
                                color: AppTheme.lightTheme.colorScheme.error,
                                size: 20,
                              ),
                              SizedBox(width: 2.w),
                              Text(
                                'SMS Permission Required',
                                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.lightTheme.colorScheme.error,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 1.h),
                          Text(
                            'Grant SMS permission to automatically read bank transaction messages.',
                            style: AppTheme.lightTheme.textTheme.bodySmall,
                          ),
                          SizedBox(height: 2.h),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _requestSmsPermission,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.lightTheme.colorScheme.error,
                              ),
                              child: _isLoading
                                  ? SizedBox(
                                      width: 5.w,
                                      height: 5.w,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          AppTheme.lightTheme.colorScheme.onError,
                                        ),
                                      ),
                                    )
                                  : Text('Grant Permission'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 3.h),
                  ],

                  // Recent Transactions Section
                  if (_hasPermission && _recentTransactions.isNotEmpty) ...[
                    Text(
                      'Recent Bank Transactions',
                      style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 1.h),
                    ..._recentTransactions.map((transaction) => Container(
                          margin: EdgeInsets.only(bottom: 2.h),
                          child: GestureDetector(
                            onTap: () => _useRecentTransaction(transaction),
                            child: Container(
                              padding: EdgeInsets.all(3.w),
                              decoration: BoxDecoration(
                                color: AppTheme.lightTheme.colorScheme.surface,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppTheme.lightTheme.colorScheme.outline,
                                ),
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
                            ),
                          ),
                        )),
                    SizedBox(height: 3.h),
                  ],

                  // Manual Input Section
                  Text(
                    'Manual SMS Entry',
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Container(
                    padding: EdgeInsets.all(3.w),
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Paste your bank transaction SMS below. We\'ll automatically extract the amount and merchant details.',
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.lightTheme.primaryColor,
                      ),
                    ),
                  ),

                  SizedBox(height: 2.h),

                  // SMS Input
                  TextField(
                    controller: _smsController,
                    onChanged: _parseSms,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Paste your bank SMS here...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),

                  SizedBox(height: 3.h),

                  // Sample SMS
                  Text(
                    'Sample SMS Formats',
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  ..._sampleSms.map((sms) => Container(
                        margin: EdgeInsets.only(bottom: 2.h),
                        child: GestureDetector(
                          onTap: () {
                            _smsController.text = sms["text"];
                            _parseSms(sms["text"]);
                          },
                          child: Container(
                            padding: EdgeInsets.all(3.w),
                            decoration: BoxDecoration(
                              color: AppTheme.lightTheme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppTheme.lightTheme.colorScheme.outline,
                              ),
                            ),
                            child: Text(
                              sms["text"],
                              style: AppTheme.lightTheme.textTheme.bodySmall,
                            ),
                          ),
                        ),
                      )),

                  // Parsed Data Display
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
                            'Parsed Transaction',
                            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.lightTheme.colorScheme.secondary,
                            ),
                          ),
                          SizedBox(height: 1.h),
                          Text(
                            'Amount: ₹${_parsedTransaction!.amount.toStringAsFixed(2)}',
                            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            'Merchant: ${_parsedTransaction!.merchant}',
                            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            'Category: ${_parsedTransaction!.category}',
                            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            'Bank: ${_parsedTransaction!.bankName}',
                            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Bottom buttons
          Container(
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _parsedTransaction != null ? _useParsedData : null,
                    child: const Text('Use Data'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _smsController.dispose();
    super.dispose();
  }
}

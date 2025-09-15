class Budget {
  final String? id;
  final String categoryId;
  final String name;
  final double amount;
  final DateTime startDate;
  final DateTime endDate;
  final double spentAmount;
  final bool isActive;
  final String period; // 'weekly', 'monthly', 'yearly', 'custom'
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? category; // For joined category data
  final String? userId;

  Budget({
    this.id,
    required this.categoryId,
    required this.name,
    required this.amount,
    required this.startDate,
    required this.endDate,
    this.spentAmount = 0.0,
    this.isActive = true,
    this.period = 'monthly',
    this.createdAt,
    this.updatedAt,
    this.category,
    this.userId,
  });

  // Convert Budget to Map for database operations
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category_id': categoryId,
      'name': name,
      'amount': amount,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'spent_amount': spentAmount,
      'is_active': isActive ? 1 : 0,
      'period': period,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'user_id': userId,
    };
  }

  // Create Budget from Map (database row)
  factory Budget.fromMap(Map<String, dynamic> map) {
    return Budget(
      id: map['id'] as String?,
      categoryId: map['category_id'] as String,
      name: map['name'] as String,
      amount: map['amount'] as double,
      startDate: DateTime.parse(map['start_date'] as String),
      endDate: DateTime.parse(map['end_date'] as String),
      spentAmount: map['spent_amount'] as double? ?? 0.0,
      isActive: (map['is_active'] as int? ?? 1) == 1,
      period: map['period'] as String? ?? 'monthly',
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
      category: map['categories'] as Map<String, dynamic>?,
      userId: map['user_id'] as String?,
    );
  }

  // Create Budget from JSON (Supabase response)
  factory Budget.fromJson(Map<String, dynamic> json) {
    return Budget(
      id: json['id'] as String?,
      categoryId: json['category_id'] as String,
      name: json['name'] as String,
      amount: (json['amount'] as num).toDouble(),
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      spentAmount: (json['spent_amount'] as num?)?.toDouble() ?? 0.0,
      isActive: json['is_active'] as bool? ?? true,
      period: json['period'] as String? ?? 'monthly',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      category: json['categories'] as Map<String, dynamic>?,
      userId: json['user_id'] as String?,
    );
  }

  // Create a copy of Budget with updated fields
  Budget copyWith({
    String? id,
    String? categoryId,
    String? name,
    double? amount,
    DateTime? startDate,
    DateTime? endDate,
    double? spentAmount,
    bool? isActive,
    String? period,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? category,
    String? userId,
  }) {
    return Budget(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      spentAmount: spentAmount ?? this.spentAmount,
      isActive: isActive ?? this.isActive,
      period: period ?? this.period,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      category: category ?? this.category,
      userId: userId ?? this.userId,
    );
  }

  // Calculate remaining budget
  double get remainingAmount => amount - spentAmount;

  // Calculate budget usage percentage
  double get usagePercentage => spentAmount / amount;

  // Check if budget is exceeded
  bool get isExceeded => spentAmount > amount;

  // Get budget status
  String get status {
    if (isExceeded) return 'exceeded';
    if (usagePercentage >= 0.9) return 'critical';
    if (usagePercentage >= 0.75) return 'warning';
    return 'good';
  }

  // Check if budget is active for current date
  bool isActiveForDate(DateTime date) {
    return isActive && date.isAfter(startDate.subtract(const Duration(days: 1))) &&
           date.isBefore(endDate.add(const Duration(days: 1)));
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Budget &&
        other.id == id &&
        other.categoryId == categoryId &&
        other.name == name &&
        other.amount == amount &&
        other.startDate == startDate &&
        other.endDate == endDate &&
        other.spentAmount == spentAmount &&
        other.isActive == isActive &&
        other.period == period;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      categoryId,
      name,
      amount,
      startDate,
      endDate,
      spentAmount,
      isActive,
      period,
    );
  }

  @override
  String toString() {
    return 'Budget{id: $id, name: $name, amount: $amount, spentAmount: $spentAmount, categoryId: $categoryId}';
  }
}

class Expense {
  final String? id;
  final String categoryId;
  final String description;
  final double amount;
  final DateTime date;
  final bool isRecurring;
  final String? note;
  final String? paymentMethod;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? category; // For joined category data
  final String? userId;

  Expense({
    this.id,
    required this.categoryId,
    required this.description,
    required this.amount,
    required this.date,
    this.isRecurring = false,
    this.note,
    this.paymentMethod,
    this.createdAt,
    this.updatedAt,
    this.category,
    this.userId,
  });

  // Convert Expense to Map for database operations
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category_id': categoryId,
      'description': description,
      'amount': amount,
      'date': date.toIso8601String(),
      'is_recurring': isRecurring ? 1 : 0,
      'note': note,
      'payment_method': paymentMethod,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'user_id': userId,
    };
  }

  // Create Expense from Map (database row)
  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as String?,
      categoryId: map['category_id'] as String,
      description: map['description'] as String,
      amount: map['amount'] as double,
      date: DateTime.parse(map['date'] as String),
      isRecurring: (map['is_recurring'] as int? ?? 0) == 1,
      note: map['note'] as String?,
      paymentMethod: map['payment_method'] as String?,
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

  // Create Expense from JSON (Supabase response)
  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] as String?,
      categoryId: json['category_id'] as String,
      description: json['description'] as String,
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      isRecurring: json['is_recurring'] as bool? ?? false,
      note: json['note'] as String?,
      paymentMethod: json['payment_method'] as String?,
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

  // Create a copy of Expense with updated fields
  Expense copyWith({
    String? id,
    String? categoryId,
    String? description,
    double? amount,
    DateTime? date,
    bool? isRecurring,
    String? note,
    String? paymentMethod,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? category,
    String? userId,
  }) {
    return Expense(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      isRecurring: isRecurring ?? this.isRecurring,
      note: note ?? this.note,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      category: category ?? this.category,
      userId: userId ?? this.userId,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Expense &&
        other.id == id &&
        other.categoryId == categoryId &&
        other.description == description &&
        other.amount == amount &&
        other.date == date &&
        other.isRecurring == isRecurring &&
        other.note == note &&
        other.paymentMethod == paymentMethod;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      categoryId,
      description,
      amount,
      date,
      isRecurring,
      note,
      paymentMethod,
    );
  }

  @override
  String toString() {
    return 'Expense{id: $id, description: $description, amount: $amount, categoryId: $categoryId, date: $date}';
  }
}

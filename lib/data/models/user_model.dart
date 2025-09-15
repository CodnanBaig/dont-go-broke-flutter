class User {
  final String? id;
  final String email;
  final String? name;
  final String? phoneNumber;
  final double? monthlySalary;
  final double? currentBalance;
  final bool hasCompletedOnboarding;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? lastLogin;
  final String? passwordHash;

  User({
    this.id,
    required this.email,
    this.name,
    this.phoneNumber,
    this.monthlySalary,
    this.currentBalance,
    this.hasCompletedOnboarding = false,
    this.createdAt,
    this.updatedAt,
    this.lastLogin,
    this.passwordHash,
  });

  // Convert User to Map for database operations
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'phone_number': phoneNumber,
      'monthly_salary': monthlySalary,
      'current_balance': currentBalance,
      'has_completed_onboarding': hasCompletedOnboarding ? 1 : 0,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'last_login': lastLogin?.toIso8601String(),
      'password_hash': passwordHash,
    };
  }

  // Create User from Map (database row)
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as String?,
      email: map['email'] as String,
      name: map['name'] as String?,
      phoneNumber: map['phone_number'] as String?,
      monthlySalary: map['monthly_salary'] as double?,
      currentBalance: map['current_balance'] as double?,
      hasCompletedOnboarding: (map['has_completed_onboarding'] as int? ?? 0) == 1,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
      lastLogin: map['last_login'] != null
          ? DateTime.parse(map['last_login'] as String)
          : null,
      passwordHash: map['password_hash'] as String?,
    );
  }

  // Create User from JSON (Supabase response)
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String?,
      email: json['email'] as String,
      name: json['name'] as String?,
      phoneNumber: json['phone_number'] as String?,
      monthlySalary: (json['monthly_salary'] as num?)?.toDouble(),
      currentBalance: (json['current_balance'] as num?)?.toDouble(),
      hasCompletedOnboarding: (json['has_completed_onboarding'] as int? ?? 0) == 1,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      lastLogin: json['last_login'] != null
          ? DateTime.parse(json['last_login'] as String)
          : null,
      passwordHash: json['password_hash'] as String?,
    );
  }

  // Create a copy of User with updated fields
  User copyWith({
    String? id,
    String? email,
    String? name,
    String? phoneNumber,
    double? monthlySalary,
    double? currentBalance,
    bool? hasCompletedOnboarding,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastLogin,
    String? passwordHash,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      monthlySalary: monthlySalary ?? this.monthlySalary,
      currentBalance: currentBalance ?? this.currentBalance,
      hasCompletedOnboarding: hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastLogin: lastLogin ?? this.lastLogin,
      passwordHash: passwordHash ?? this.passwordHash,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User &&
        other.id == id &&
        other.email == email &&
        other.name == name &&
        other.phoneNumber == phoneNumber &&
        other.monthlySalary == monthlySalary &&
        other.currentBalance == currentBalance &&
        other.hasCompletedOnboarding == hasCompletedOnboarding;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      email,
      name,
      phoneNumber,
      monthlySalary,
      currentBalance,
      hasCompletedOnboarding,
    );
  }

  @override
  String toString() {
    return 'User{id: $id, email: $email, name: $name, monthlySalary: $monthlySalary}';
  }
}

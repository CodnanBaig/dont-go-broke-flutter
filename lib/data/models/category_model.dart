class Category {
  final String? id;
  final String name;
  final String iconName;
  final String colorHex;
  final String icon; // Renamed from iconName for consistency
  final bool isDefault;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? userId;

  Category({
    this.id,
    required this.name,
    required this.iconName,
    required this.colorHex,
    String? icon,
    this.isDefault = false,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
    this.userId,
  }) : icon = icon ?? iconName;

  // Convert Category to Map for database operations
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon': iconName,
      'color': colorHex,
      'is_default': isDefault ? 1 : 0,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'user_id': userId,
    };
  }

  // Create Category from Map (database row)
  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as String?,
      name: map['name'] as String,
      iconName: map['icon'] as String? ?? 'category',
      colorHex: map['color'] as String,
      isDefault: (map['is_default'] as int? ?? 0) == 1,
      isActive: (map['is_active'] as int? ?? 1) == 1,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
      userId: map['user_id'] as String?,
    );
  }

  // Create Category from JSON (Supabase response)
  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String?,
      name: json['name'] as String,
      iconName: json['icon'] as String? ?? 'category',
      colorHex: json['color'] as String,
      isDefault: json['is_default'] as bool? ?? false,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      userId: json['user_id'] as String?,
    );
  }

  // Create a copy of Category with updated fields
  Category copyWith({
    String? id,
    String? name,
    String? iconName,
    String? colorHex,
    bool? isDefault,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? userId,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      iconName: iconName ?? this.iconName,
      colorHex: colorHex ?? this.colorHex,
      isDefault: isDefault ?? this.isDefault,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userId: userId ?? this.userId,
    );
  }

  @override
  String toString() {
    return 'Category{id: $id, name: $name, iconName: $iconName, isDefault: $isDefault}';
  }

  // Predefined default categories
  static List<Category> getDefaultCategories([String? userId]) {
    return [
      Category(
        name: 'Food',
        iconName: 'restaurant',
        colorHex: '#FF6B35',
        isDefault: true,
        userId: userId,
      ),
      Category(
        name: 'Transport',
        iconName: 'directions_car',
        colorHex: '#4CAF50',
        isDefault: true,
        userId: userId,
      ),
      Category(
        name: 'Shopping',
        iconName: 'shopping_bag',
        colorHex: '#2196F3',
        isDefault: true,
        userId: userId,
      ),
      Category(
        name: 'Entertainment',
        iconName: 'movie',
        colorHex: '#9C27B0',
        isDefault: true,
        userId: userId,
      ),
      Category(
        name: 'Bills',
        iconName: 'receipt',
        colorHex: '#FF9800',
        isDefault: true,
        userId: userId,
      ),
      Category(
        name: 'Health',
        iconName: 'local_hospital',
        colorHex: '#E91E63',
        isDefault: true,
        userId: userId,
      ),
      Category(
        name: 'Groceries',
        iconName: 'local_grocery_store',
        colorHex: '#00BCD4',
        isDefault: true,
        userId: userId,
      ),
      Category(
        name: 'Fuel',
        iconName: 'local_gas_station',
        colorHex: '#795548',
        isDefault: true,
        userId: userId,
      ),
      Category(
        name: 'Education',
        iconName: 'school',
        colorHex: '#607D8B',
        isDefault: true,
        userId: userId,
      ),
      Category(
        name: 'Others',
        iconName: 'more_horiz',
        colorHex: '#9E9E9E',
        isDefault: true,
        userId: userId,
      ),
    ];
  }
}

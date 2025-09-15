import 'package:flutter/material.dart';
import '../data/models/category_model.dart' as CategoryModel;
import '../services/supabase_database_service.dart';

class CategoriesProvider with ChangeNotifier {
  final SupabaseDatabaseService _databaseService = SupabaseDatabaseService();

  List<CategoryModel.Category> _categories = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<CategoryModel.Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Default categories for new users
  final List<Map<String, dynamic>> _defaultCategories = [
    {'name': 'Food', 'iconName': 'restaurant', 'colorHex': '#FF6B35'},
    {'name': 'Transport', 'iconName': 'directions_car', 'colorHex': '#4CAF50'},
    {'name': 'Shopping', 'iconName': 'shopping_bag', 'colorHex': '#2196F3'},
    {'name': 'Entertainment', 'iconName': 'movie', 'colorHex': '#9C27B0'},
    {'name': 'Bills', 'iconName': 'receipt', 'colorHex': '#FF9800'},
    {'name': 'Health', 'iconName': 'local_hospital', 'colorHex': '#E91E63'},
    {'name': 'Education', 'iconName': 'school', 'colorHex': '#607D8B'},
    {'name': 'Travel', 'iconName': 'flight', 'colorHex': '#3F51B5'},
  ];

  // Load categories for current user
  Future<void> loadCategories() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final userCategories = await _databaseService.getCategories();
      if (userCategories.isEmpty) {
        // Create default categories for new user
        await _createDefaultCategories();
        _categories = await _databaseService.getCategories();
      } else {
        _categories = userCategories;
      }
    } catch (e) {
      _error = 'Failed to load categories: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create default categories for new user
  Future<void> _createDefaultCategories() async {
    final defaultCategories = CategoryModel.Category.getDefaultCategories();
    for (final category in defaultCategories) {
      await _databaseService.createCategory(category);
    }
  }

  // Add new category
  Future<void> addCategory(CategoryModel.Category category) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final categoryId = await _databaseService.createCategory(category);
      if (categoryId != null) {
        final newCategory = category.copyWith(id: categoryId);
        _categories.add(newCategory);
      } else {
        _error = 'Failed to create category';
      }
    } catch (e) {
      _error = 'Failed to add category: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update category
  Future<void> updateCategory(CategoryModel.Category updatedCategory) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (updatedCategory.id != null) {
        final success = await _databaseService.updateCategory(updatedCategory.id!, updatedCategory);
        if (success) {
          final index = _categories.indexWhere((c) => c.id == updatedCategory.id);
          if (index != -1) {
            _categories[index] = updatedCategory;
          }
        } else {
          _error = 'Failed to update category';
        }
      }
    } catch (e) {
      _error = 'Failed to update category: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Delete category
  Future<void> deleteCategory(String categoryId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _databaseService.deleteCategory(categoryId);
      if (success) {
        _categories.removeWhere((c) => c.id == categoryId);
      } else {
        _error = 'Failed to delete category';
      }
    } catch (e) {
      _error = 'Failed to delete category: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get category by name
  CategoryModel.Category? getCategoryByName(String name) {
    try {
      return _categories.firstWhere(
        (category) => category.name.toLowerCase() == name.toLowerCase(),
      );
    } catch (e) {
      return CategoryModel.Category(
        name: name,
        iconName: 'category',
        colorHex: '#9E9E9E',
      );
    }
  }

  // Get category by id
  CategoryModel.Category? getCategoryById(String id) {
    try {
      return _categories.firstWhere(
        (category) => category.id == id,
      );
    } catch (e) {
      return null;
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}

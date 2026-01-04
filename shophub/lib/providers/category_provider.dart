// File: shophub/lib/providers/category_provider.dart
/// ShopHub - Category Admin Provider
import 'package:flutter/material.dart';
import '../services/category_service.dart';
import '../models/category.dart';

class CategoryProvider with ChangeNotifier {
  List<Category> _categories = [];
  bool _isLoading = false;
  String? _error;

  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;

  final CategoryService _service = CategoryService();

  Future<void> loadCategories() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _categories = await _service.getAllWithCount();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createCategory(String name) async {
    try {
      await _service.create(name);
      await loadCategories();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateCategory(int id, String name) async {
    try {
      await _service.update(id, name);
      await loadCategories();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteCategory(int id) async {
    try {
      await _service.delete(id);
      await loadCategories();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
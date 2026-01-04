// File: shophub/lib/providers/product_provider.dart
/// ShopHub - Product & Category State Management
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/product.dart';
import '../models/category.dart';

class ProductProvider with ChangeNotifier {
  List<Product> _products = [];
  List<Category> _categories = [];
  bool _isLoading = false;
  String? _error;

  List<Product> get products => _products;
  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadCategories() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _categories = await ApiService().getCategoriesDropdown();
      // Prepend "All Categories"
      _categories.insert(
        0,
        Category(categoryId: -999, categoryName: 'All Categories', productCount: 0),
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadProducts({String? search, int? categoryId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _products = await ApiService().getProducts(
        search: search,
        categoryId: categoryId == -999 ? null : categoryId,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
// File: shophub/lib/providers/product_admin_provider.dart
/// ShopHub - Admin Product Management Provider
import 'package:flutter/material.dart';
import '../services/product_service.dart';
import '../services/category_service.dart';
import '../models/product_admin.dart';
import '../models/category.dart';

class ProductAdminProvider with ChangeNotifier {
  List<ProductAdmin> _products = [];
  List<Category> _categories = [];
  bool _isLoading = false;
  String? _error;

  List<ProductAdmin> get products => _products;
  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;

  final ProductService _productService = ProductService();
  final CategoryService _categoryService = CategoryService();

  Future<void> loadData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.wait([
        _loadProducts(),
        _loadCategories(),
      ]);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadProducts() async {
    _products = await _productService.getProductsForAdmin();
  }

  Future<void> _loadCategories() async {
    _categories = await _categoryService.getForDropdown();
    _categories.insert(0, Category(categoryId: -999, categoryName: 'Uncategorized'));
  }

  Future<void> createProduct(ProductAdmin product) async {
    try {
      await _productService.create(product);
      await _loadProducts();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateProduct(int id, ProductAdmin product) async {
    try {
      await _productService.update(id, product);
      await _loadProducts();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteProduct(int id) async {
    try {
      await _productService.delete(id);
      await _loadProducts();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateStock(int id, int quantity, String action) async {
    try {
      await _productService.updateStock(id, quantity, action);
      await _loadProducts();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
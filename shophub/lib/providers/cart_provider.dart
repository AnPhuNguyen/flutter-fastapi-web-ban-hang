// File: shophub/lib/providers/cart_provider.dart
/// ShopHub - Cart State Management
/// Local cart for fast UI + sync with backend
import 'package:flutter/material.dart';
import '../services/cart_service.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider with ChangeNotifier {
  List<CartItem> _items = [];
  bool _isLoading = false;
  String? _error;

  List<CartItem> get items => _items;
  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);
  int get totalAmount => _items.fold(0, (sum, item) => sum + item.subtotal);
  bool get isLoading => _isLoading;
  String? get error => _error;

  final CartService _cartService = CartService();

  // Load cart from backend and convert to local model
  Future<void> loadCart() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _cartService.getCart();
      final List<dynamic> rawItems = data['items'] ?? [];

      _items = rawItems.map((item) {
        final product = Product.fromJson(item['product']);
        return CartItem(
          productId: product.productId,
          productName: product.productName,
          price: product.price,
          imageUrl: product.imageUrl,
          quantity: item['quantity'] as int,
        );
      }).toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addProduct(Product product, {int quantity = 1}) async {
    await _cartService.addToCart(product.productId, quantity: quantity);
    await loadCart(); // Refresh from server
  }

  Future<void> updateQuantity(int productId, int quantity) async {
    await _cartService.updateQuantity(productId, quantity);
    await loadCart();
  }

  Future<void> removeProduct(int productId) async {
    await updateQuantity(productId, 0);
  }

  Future<void> clearCart() async {
    await _cartService.clearCart();
    _items.clear();
    notifyListeners();
  }

  Future<Map<String, dynamic>> checkout() async {
    final result = await _cartService.checkout();
    _items.clear();
    notifyListeners();
    return result;
  }
}
// File: shophub/lib/services/cart_service.dart
/// ShopHub - Cart Service
/// Handles add, update, remove, clear, checkout
import 'api_client.dart';
import '../models/cart_item.dart';

class CartService {
  final _client = ApiClient();

  // Add or increase quantity
  Future<void> addToCart(int productId, {int quantity = 1}) async {
    await _client.post('/api/v1/orders/cart/add', body: {
      'product_id': productId,
      'quantity': quantity,
    });
  }

  // Update exact quantity (0 = remove)
  Future<void> updateQuantity(int productId, int quantity) async {
    await _client.post('/api/v1/orders/cart/update', body: {
      'product_id': productId,
      'quantity': quantity,
    });
  }

  // Clear entire cart
  Future<void> clearCart() async {
    await _client.post('/api/v1/orders/cart/clear');
  }

  // Get current cart with full details
  Future<Map<String, dynamic>> getCart() async {
    return await _client.getMap('/api/v1/orders/cart');
  }

  // Checkout
  Future<Map<String, dynamic>> checkout() async {
    return await _client.post('/api/v1/orders/checkout');
  }
}
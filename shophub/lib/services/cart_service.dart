// File: shophub/lib/services/cart_service.dart
import 'api_client.dart';

/// Updated CartService - Now uses POST for all operations (matches fixed backend)

class CartService {
  final _client = ApiClient();

  Future<void> addToCart(int productId, {int quantity = 1}) async {
    await _client.post(
      '/api/v1/cart/add',
      queryParams: {
        'product_id': productId.toString(),
        'quantity': quantity.toString(),
      },
    );
  }

  Future<void> updateQuantity(int productId, int quantity) async {
    await _client.post(
      '/api/v1/cart/update',
      queryParams: {
        'product_id': productId.toString(),
        'quantity': quantity.toString(),
      },
    );
  }

  Future<void> clearCart() async {
    await _client.post('/api/v1/cart/clear');
  }

  Future<Map<String, dynamic>> getCart() async {
    return await _client.getMap('/api/v1/cart');
  }

  Future<Map<String, dynamic>> checkout() async {
    return await _client.post('/api/v1/checkout');
  }
}
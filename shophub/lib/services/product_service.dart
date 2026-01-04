// File: shophub/lib/services/product_service.dart
/// ShopHub - Product Service - Returns correct type for each context
import 'api_client.dart';
import '../models/product.dart';
import '../models/product_admin.dart';

class ProductService {
  final _client = ApiClient();

  // For User (public)
  Future<List<Product>> getProductsForUser({
    String? search,
    int? categoryId,
  }) async {
    final data = await _client.getList(
      '/api/v1/products/',
      queryParams: {
        if (search != null && search.isNotEmpty) 'search': search,
        if (categoryId != null) 'category': categoryId.toString(),
      },
    );
    return data.map((json) => Product.fromJson(json)).toList();
  }

  // For Admin (list + CRUD)
  Future<List<ProductAdmin>> getProductsForAdmin() async {
    final data = await _client.getList('/api/v1/products/');
    return data.map((json) => ProductAdmin.fromJson(json)).toList();
  }

  Future<ProductAdmin> create(ProductAdmin product) async {
    final response = await _client.post(
      '/api/v1/products/',
      body: product.toJson(),
    );
    return ProductAdmin.fromJson(response);
  }

  Future<ProductAdmin> update(int id, ProductAdmin product) async {
    final response = await _client.put(
      '/api/v1/products/$id',
      body: product.toJson(),
    );
    return ProductAdmin.fromJson(response);
  }

  Future<void> delete(int id) async {
    await _client.delete('/api/v1/products/$id');
  }

  Future<void> updateStock(int id, int quantity, String action) async {
    await _client.put(
      '/api/v1/products/$id/stock',
      queryParams: {
        'quantity': quantity.toString(),
        'action': action,
      },
    );
  }
}
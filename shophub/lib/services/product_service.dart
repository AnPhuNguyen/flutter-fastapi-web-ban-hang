// File: shophub/lib/services/product_service.dart
/// ShopHub - Product Service
import 'api_client.dart';
import '../models/product.dart';

class ProductService {
  final _client = ApiClient();

  Future<List<Product>> getProducts({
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
}
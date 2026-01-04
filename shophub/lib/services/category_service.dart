// File: shophub/lib/services/category_service.dart
/// ShopHub - Category Service (Admin CRUD + Public)
import 'api_client.dart';
import '../models/category.dart';

class CategoryService {
  final _client = ApiClient();

  // Public: for dropdown and with count
  Future<List<Category>> getAllWithCount() async {
    final data = await _client.getList('/api/v1/categories/');
    return data.map((json) => Category.fromJson(json)).toList();
  }

  Future<List<Category>> getForDropdown() async {
    final data = await _client.getList('/api/v1/categories/dropdown');
    return data.map((json) => Category.fromJson(json)).toList();
  }

  // Admin CRUD
  Future<Category> create(String name) async {
    final response = await _client.post(
      '/api/v1/categories/',
      body: {'category_name': name},
    );
    return Category.fromJson(response);
  }

  Future<Category> update(int id, String name) async {
    final response = await _client.put(
      '/api/v1/categories/$id',
      body: {'category_name': name},
    );
    return Category.fromJson(response);
  }

  Future<void> delete(int id) async {
    await _client.delete('/api/v1/categories/$id');
  }
}
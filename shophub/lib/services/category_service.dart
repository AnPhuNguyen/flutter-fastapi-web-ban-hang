// File: shophub/lib/services/category_service.dart
/// ShopHub - Category Service
import 'api_client.dart';
import '../models/category.dart';

class CategoryService {
  final _client = ApiClient();

  Future<List<Category>> getAllWithCount() async {
    final data = await _client.getList('/api/v1/categories/');
    return data.map((json) => Category.fromJson(json)).toList();
  }

  Future<List<Category>> getForDropdown() async {
    final data = await _client.getList('/api/v1/categories/dropdown');
    return data.map((json) => Category.fromJson(json)).toList();
  }
}
// File: shophub/lib/services/admin_service.dart
/// ShopHub - Admin Service
import 'api_client.dart';
import '../models/admin_order.dart';

class AdminService {
  final _client = ApiClient();

  Future<List<AdminPurchasedOrder>> getPurchasedOrders() async {
    final data = await _client.getList('/api/v1/purchases/');
    return data.map((json) => AdminPurchasedOrder.fromJson(json)).toList();
  }

  Future<void> processOrder(int orderId) async {
    await _client.post('/api/v1/purchases/process/$orderId');
  }
}
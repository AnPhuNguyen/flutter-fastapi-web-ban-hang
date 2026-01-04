// File: shophub/lib/services/order_service.dart
/// ShopHub - Order Service
import 'api_client.dart';
import '../models/order.dart';

class OrderService {
  final _client = ApiClient();

  Future<List<OrderSummary>> getOrderHistory() async {
    final data = await _client.getList('/api/v1/orders/history');
    return data.map((json) => OrderSummary.fromJson(json)).toList();
  }

  Future<OrderDetail> getOrderDetail(int orderId) async {
    final data = await _client.getMap('/api/v1/orders/history/$orderId');
    return OrderDetail.fromJson(data);
  }
}
// File: shophub/lib/providers/order_provider.dart
/// ShopHub - Order History State Management
import 'package:flutter/material.dart';
import '../services/order_service.dart';
import '../models/order.dart';

class OrderProvider with ChangeNotifier {
  List<OrderSummary> _orders = [];
  OrderDetail? _selectedOrder;
  bool _isLoading = false;
  String? _error;

  List<OrderSummary> get orders => _orders;
  OrderDetail? get selectedOrder => _selectedOrder;
  bool get isLoading => _isLoading;
  String? get error => _error;

  final OrderService _orderService = OrderService();

  Future<void> loadOrderHistory() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await _orderService.getOrderHistory();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadOrderDetail(int orderId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedOrder = await _orderService.getOrderDetail(orderId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
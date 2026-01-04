// File: shophub/lib/providers/admin_provider.dart
/// ShopHub - Admin State Management
import 'package:flutter/material.dart';
import '../services/admin_service.dart';
import '../models/admin_order.dart';

class AdminProvider with ChangeNotifier {
  List<AdminPurchasedOrder> _orders = [];
  bool _isLoading = false;
  String? _error;

  List<AdminPurchasedOrder> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get error => _error;

  final AdminService _adminService = AdminService();

  Future<void> loadPurchasedOrders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await _adminService.getPurchasedOrders();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> processOrder(int orderId) async {
    try {
      await _adminService.processOrder(orderId);
      // Update local state
      final index = _orders.indexWhere((o) => o.orderId == orderId);
      if (index != -1) {
        _orders[index] = _orders[index].copyWith(processed: true);
        notifyListeners();
      }
      // Optionally show success
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}

extension on AdminPurchasedOrder {
  AdminPurchasedOrder copyWith({bool? processed}) {
    return AdminPurchasedOrder(
      orderId: orderId,
      userName: userName,
      createdAt: createdAt,
      totalAmount: totalAmount,
      processed: processed ?? this.processed,
    );
  }
}
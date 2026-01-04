// File: shophub/lib/models/admin_order.dart
/// ShopHub - Model for Admin Purchased Orders
class AdminPurchasedOrder {
  final int orderId;
  final String userName;
  final DateTime createdAt;
  final int totalAmount;
  final bool processed;

  AdminPurchasedOrder({
    required this.orderId,
    required this.userName,
    required this.createdAt,
    required this.totalAmount,
    required this.processed,
  });

  factory AdminPurchasedOrder.fromJson(Map<String, dynamic> json) {
    return AdminPurchasedOrder(
      orderId: json['order_id'] as int,
      userName: json['user_name'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      totalAmount: json['total_amount'] as int,
      processed: json['processed'] as bool,
    );
  }
}
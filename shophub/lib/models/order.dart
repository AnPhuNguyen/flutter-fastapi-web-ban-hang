// File: shophub/lib/models/order.dart
/// ShopHub - Order Models for History
class OrderSummary {
  final int orderId;
  final DateTime createdAt;
  final bool isPurchased;
  final int totalAmount;
  final int itemCount;

  OrderSummary({
    required this.orderId,
    required this.createdAt,
    required this.isPurchased,
    required this.totalAmount,
    required this.itemCount,
  });

  factory OrderSummary.fromJson(Map<String, dynamic> json) {
    return OrderSummary(
      orderId: json['order_id'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
      isPurchased: json['is_purchased'] as bool,
      totalAmount: json['total_amount'] as int,
      itemCount: json['item_count'] as int,
    );
  }
}

class OrderDetailItem {
  final int productId;
  final String productName;
  final int quantity;
  final int price;
  final int subtotal;

  OrderDetailItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
    required this.subtotal,
  });

  factory OrderDetailItem.fromJson(Map<String, dynamic> json) {
    return OrderDetailItem(
      productId: json['product_id'] as int,
      productName: json['product_name'] as String,
      quantity: json['quantity'] as int,
      price: json['price'] as int,
      subtotal: json['subtotal'] as int,
    );
  }
}

class OrderDetail {
  final int orderId;
  final DateTime createdAt;
  final bool isPurchased;
  final int totalAmount;
  final List<OrderDetailItem> items;

  OrderDetail({
    required this.orderId,
    required this.createdAt,
    required this.isPurchased,
    required this.totalAmount,
    required this.items,
  });

  factory OrderDetail.fromJson(Map<String, dynamic> json) {
    return OrderDetail(
      orderId: json['order_id'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
      isPurchased: json['is_purchased'] as bool,
      totalAmount: json['total_amount'] as int,
      items: (json['items'] as List<dynamic>)
          .map((item) => OrderDetailItem.fromJson(item))
          .toList(),
    );
  }
}
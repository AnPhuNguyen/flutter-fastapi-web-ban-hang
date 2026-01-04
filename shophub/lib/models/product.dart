// File: shophub/lib/models/product.dart
/// ShopHub - Product Model for User (public view)
class Product {
  final int productId;
  final String productName;
  final String? productDescription;
  final int price;
  final int stockQuantity;
  final String? imageUrl;
  final int? categoryId;
  final String categoryName;

  Product({
    required this.productId,
    required this.productName,
    this.productDescription,
    required this.price,
    required this.stockQuantity,
    this.imageUrl,
    this.categoryId,
    required this.categoryName,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      productId: json['product_id'] as int,
      productName: json['product_name'] as String,
      productDescription: json['product_description'] as String?,
      price: json['price'] as int,
      stockQuantity: json['stock_quantity'] as int,
      imageUrl: json['image_url'] as String?,
      categoryId: json['category_id'] as int?,
      categoryName: json['category_name'] as String? ?? 'Uncategorized',
    );
  }
}
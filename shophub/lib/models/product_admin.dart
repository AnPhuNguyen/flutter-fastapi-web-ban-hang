// File: shophub/lib/models/product_admin.dart
import 'product.dart';

/// ShopHub - Product Model for Admin (same structure as user, but kept separate for clarity)
/// We reuse the same fields - no difference needed
class ProductAdmin extends Product {
  ProductAdmin({
    required super.productId,
    required super.productName,
    super.productDescription,
    required super.price,
    required super.stockQuantity,
    super.imageUrl,
    super.categoryId,
    required super.categoryName,
  });

  factory ProductAdmin.fromJson(Map<String, dynamic> json) {
    return ProductAdmin(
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

  // For create/update - only needed fields
  Map<String, dynamic> toJson() => {
        'product_name': productName,
        'product_description': productDescription,
        'price': price,
        'stock_quantity': stockQuantity,
        'image_url': imageUrl,
        'category_id': categoryId,
      };
}
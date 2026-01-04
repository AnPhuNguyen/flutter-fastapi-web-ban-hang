// File: shophub/lib/models/category.dart
/// Updated Category Model - Used for both public and admin
class Category {
  final int categoryId;
  final String categoryName;
  final int productCount; // Only in get_all_with_count

  Category({
    required this.categoryId,
    required this.categoryName,
    this.productCount = 0,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      categoryId: json['category_id'] as int,
      categoryName: json['category_name'] as String,
      productCount: json['product_count'] as int? ?? 0,
    );
  }
}
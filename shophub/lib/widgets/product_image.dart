// File: shophub/lib/widgets/product_image.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProductImage extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;

  const ProductImage({
    super.key,
    this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  // You can change this URL or use local asset later
  static const String _placeholderUrl = 'https://skhcn.hatinh.gov.vn/storage/1_CLWG.jpg';

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: imageUrl ?? _placeholderUrl,
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) => const Center(
        child: CircularProgressIndicator(),
      ),
      errorWidget: (context, url, error) => Image.network(
        _placeholderUrl,
        width: width,
        height: height,
        fit: fit,
      ),
      // Optional: fade in animation when loaded
      fadeInDuration: const Duration(milliseconds: 300),
    );
  }
}
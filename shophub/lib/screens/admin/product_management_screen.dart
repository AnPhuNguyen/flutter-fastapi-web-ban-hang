// File: shophub/lib/screens/admin/product_management_screen.dart
/// ShopHub - Admin Product Management Screen (Full CRUD + Stock)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/product_admin_provider.dart';
import '../../models/product_admin.dart';
import '../../models/category.dart';
import '../../constants.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../widgets/product_image.dart';

class ProductManagementScreen extends StatefulWidget {
  const ProductManagementScreen({super.key});

  @override
  State<ProductManagementScreen> createState() =>
      _ProductManagementScreenState();
}

class _ProductManagementScreenState extends State<ProductManagementScreen> {
  @override
  void initState() {
    super.initState();
    Provider.of<ProductAdminProvider>(context, listen: false).loadData();
  }

  Future<void> _refreshProducts() async {
    await Provider.of<ProductAdminProvider>(context, listen: false).loadData();
  }

  void _showAddEditDialog({ProductAdmin? product}) {
    final isEdit = product != null;
    final nameController = TextEditingController(
      text: product?.productName ?? '',
    );
    final descController = TextEditingController(
      text: product?.productDescription ?? '',
    );
    final priceController = TextEditingController(
      text: product?.price.toString() ?? '',
    );
    final stockController = TextEditingController(
      text: product?.stockQuantity.toString() ?? '',
    );
    final imageController = TextEditingController(
      text: product?.imageUrl ?? '',
    );
    int? selectedCategoryId = product?.categoryId ?? -999;

    showDialog(
      context: context,
      builder: (ctx) {
        final provider = Provider.of<ProductAdminProvider>(
          context,
          listen: false,
        );

        return AlertDialog(
          title: Text(isEdit ? 'Edit Product' : 'Add New Product'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                ),
                TextField(
                  controller: priceController,
                  decoration: const InputDecoration(labelText: 'Price'),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: stockController,
                  decoration: const InputDecoration(labelText: 'Stock'),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: imageController,
                  decoration: const InputDecoration(labelText: 'Image URL'),
                ),
                DropdownButtonFormField<int>(
                  value: selectedCategoryId,
                  items: provider.categories
                      .map(
                        (cat) => DropdownMenuItem(
                          value: cat.categoryId,
                          child: Text(cat.categoryName),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => selectedCategoryId = val,
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                final desc = descController.text.trim();
                final priceText = priceController.text.trim();
                final stockText = stockController.text.trim();
                final image = imageController.text.trim().isEmpty
                    ? null
                    : imageController.text.trim();

                if (name.isEmpty || priceText.isEmpty || stockText.isEmpty)
                  return;

                final price = int.tryParse(priceText) ?? 0;
                final stock = int.tryParse(stockText) ?? 0;
                final categoryId = selectedCategoryId == -999
                    ? null
                    : selectedCategoryId;

                final newProduct = ProductAdmin(
                  productId: isEdit ? product!.productId : 0,
                  productName: name,
                  productDescription: desc.isEmpty ? null : desc,
                  price: price,
                  stockQuantity: stock,
                  imageUrl: image,
                  categoryId: categoryId,
                  categoryName: '',
                );

                if (isEdit) {
                  await provider.updateProduct(product!.productId, newProduct);
                } else {
                  await provider.createProduct(newProduct);
                }

                await _refreshProducts();
                if (context.mounted) Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(backgroundColor: primaryPurple),
              child: Text(
                isEdit ? 'Update' : 'Add',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showStockDialog(ProductAdmin product) {
    final quantityController = TextEditingController();
    String action = 'import';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Update Stock - ${product.productName}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: quantityController,
              decoration: const InputDecoration(labelText: 'Quantity'),
              keyboardType: TextInputType.number,
            ),
            DropdownButtonFormField<String>(
              value: action,
              items: const [
                DropdownMenuItem(value: 'import', child: Text('Import (Add)')),
                DropdownMenuItem(
                  value: 'export',
                  child: Text('Export (Subtract)'),
                ),
              ],
              onChanged: (val) => action = val!,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final qtyText = quantityController.text.trim();
              if (qtyText.isEmpty) return;
              final qty = int.tryParse(qtyText) ?? 0;
              if (qty <= 0) return;

              final provider = Provider.of<ProductAdminProvider>(
                context,
                listen: false,
              );
              await provider.updateStock(product.productId, qty, action);
              await _refreshProducts();
              if (context.mounted) Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: primaryPurple),
            child: const Text(
              'Update Stock',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductAdminProvider>(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryPurple,
        title: const Text(
          'Manage Products',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            tooltip: 'Add Product',
            onPressed: () => _showAddEditDialog(),
          ),
        ],
      ),

      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.error != null
          ? Center(child: Text('Error: ${provider.error}'))
          : provider.products.isEmpty
          ? const Center(child: Text('No products yet'))
          : RefreshIndicator(
              onRefresh: provider.loadData,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: provider.products.length,
                itemBuilder: (ctx, i) {
                  final prod = provider.products[i];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: ProductImage(
                            imageUrl: prod.imageUrl,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      title: Text(
                        prod.productName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Price: \$${prod.price} | Stock: ${prod.stockQuantity}',
                          ),
                          Text('Category: ${prod.categoryName}'),
                        ],
                      ),
                      trailing: PopupMenuButton(
                        itemBuilder: (ctx) => [
                          PopupMenuItem(
                            child: const Text('Edit'),
                            onTap: () => _showAddEditDialog(product: prod),
                          ),
                          PopupMenuItem(
                            child: const Text('Stock Update'),
                            onTap: () => _showStockDialog(prod),
                          ),
                          PopupMenuItem(
                            child: const Text(
                              'Delete',
                              style: TextStyle(color: Colors.red),
                            ),
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Delete Product?'),
                                  content: Text(
                                    'Delete "${prod.productName}"?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () async {
                                        await provider.deleteProduct(
                                          prod.productId,
                                        );
                                        await _refreshProducts();
                                        if (context.mounted) Navigator.pop(ctx);
                                      },
                                      child: const Text(
                                        'Delete',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

// File: shophub/lib/screens/user/home_screen.dart
/// ShopHub - User Home Screen (Temporary Version)
/// Product grid, search bar, category dropdown, cart icon with badge

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../constants.dart';

class UserHomeScreen extends StatelessWidget {
  const UserHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryPurple,
        title: const Text(
          'ShopHub',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart, color: Colors.white),
            onPressed: () {
              // TODO: Navigate to Cart Screen
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cart screen coming soon!')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await authProvider.logout();
              if (context.mounted) {
                Navigator.of(context).pushReplacementNamed('/login');
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Search Bar
            TextField(
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                // TODO: Implement search
              },
            ),
            const SizedBox(height: 16),

            // Category Filter
            Row(
              children: [
                const Icon(Icons.category_outlined),
                const SizedBox(width: 8),
                const Text('Category: ', style: TextStyle(fontSize: 16)),
                DropdownButton<String>(
                  value: 'All',
                  items: const [
                    DropdownMenuItem(value: 'All', child: Text('All Categories')),
                    DropdownMenuItem(value: 'Electronics', child: Text('Electronics')),
                    DropdownMenuItem(value: 'Clothing', child: Text('Clothing')),
                  ],
                  onChanged: (value) {
                    // TODO: Filter products by category
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Temporary Message + Placeholder Grid
            const Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.inventory_2_outlined, size: 100, color: Colors.grey),
                    SizedBox(height: 20),
                    Text(
                      'Product List Coming Soon!',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.grey),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Products will be loaded from API with search and category filter',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
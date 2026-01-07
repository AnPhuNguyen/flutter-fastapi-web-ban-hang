// File: shophub/lib/screens/admin/dashboard_screen.dart
/// ShopHub - Admin Dashboard Screen
/// Updated: All menu items now navigate to their respective screens

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../constants.dart';
import 'category_management_screen.dart';
import 'product_management_screen.dart';
import 'purchases_screen.dart';
import 'statistics_screen.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    final List<Map<String, dynamic>> menuItems = [
      {
        'icon': Icons.category,
        'title': 'Manage Categories',
        'color': Colors.deepPurple,
        'screen': const CategoryManagementScreen(),
      },
      {
        'icon': Icons.inventory,
        'title': 'Manage Products',
        'color': Colors.indigo,
        'screen': const ProductManagementScreen(),
      },
      {
        'icon': Icons.shopping_bag,
        'title': 'Purchased Orders',
        'color': Colors.purple,
        'screen': const AdminPurchasesScreen(),
      },
      {
        'icon': Icons.bar_chart,
        'title': 'Statistics',
        'color': Colors.blue,
        'screen': const StatisticsScreen(),
      },
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryPurple,
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await authProvider.logout();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Welcome back, Admin!',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Manage your ShopHub store from here',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 40),

            // Menu Grid
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1.3,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: menuItems.length,
                itemBuilder: (context, index) {
                  final item = menuItems[index];
                  final Widget? targetScreen = item['screen'] as Widget?;

                  return InkWell(
                    onTap: () {
                      if (targetScreen != null) {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => targetScreen),
                        );
                      } else {
                        // Only show snackbar for unimplemented screens (Statistics)
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${item['title']} screen coming soon!'),
                          ),
                        );
                      }
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: (item['color'] as Color).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: (item['color'] as Color).withOpacity(0.3)),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(item['icon'] as IconData, size: 50, color: item['color'] as Color),
                          const SizedBox(height: 12),
                          Text(
                            item['title'] as String,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: item['color'] as Color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
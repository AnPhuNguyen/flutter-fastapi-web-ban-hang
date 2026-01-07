// File: shophub/lib/screens/admin/statistics_screen.dart
/// ShopHub - Admin Statistics Screen
/// Simple overview with key metrics (total revenue, orders, items sold)

import 'package:flutter/material.dart';
import '../../constants.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Temporary placeholder data - replace with real API later
    final int totalRevenue = 450000000; // Example in VND or your currency
    final int totalOrders = 1250;
    final int totalItemsSold = 3420;
    final int totalUsers = 890;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryPurple,
        title: const Text('Statistics', style: TextStyle(color: Colors.white)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Shop Overview',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),

            // Stats Grid
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                childAspectRatio: 1.4,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildStatCard(
                    icon: Icons.attach_money,
                    title: 'Total Revenue',
                    value: '\$${totalRevenue.toStringAsFixed(0)}',
                    color: Colors.green,
                  ),
                  _buildStatCard(
                    icon: Icons.shopping_bag,
                    title: 'Total Orders',
                    value: totalOrders.toString(),
                    color: Colors.blue,
                  ),
                  _buildStatCard(
                    icon: Icons.inventory_2,
                    title: 'Items Sold',
                    value: totalItemsSold.toString(),
                    color: Colors.orange,
                  ),
                  _buildStatCard(
                    icon: Icons.people,
                    title: 'Total Users',
                    value: totalUsers.toString(),
                    color: Colors.purple,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            const Center(
              child: Text(
                'More detailed charts coming soon!',
                style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: color),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
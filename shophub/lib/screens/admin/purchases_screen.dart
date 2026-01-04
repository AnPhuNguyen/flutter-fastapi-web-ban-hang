// File: shophub/lib/screens/admin/purchases_screen.dart
/// ShopHub - Admin Purchased Orders Screen
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/admin_provider.dart';
import '../../constants.dart';

class AdminPurchasesScreen extends StatefulWidget {
  const AdminPurchasesScreen({super.key});

  @override
  State<AdminPurchasesScreen> createState() => _AdminPurchasesScreenState();
}

class _AdminPurchasesScreenState extends State<AdminPurchasesScreen> {
  @override
  void initState() {
    super.initState();
    Provider.of<AdminProvider>(context, listen: false).loadPurchasedOrders();
  }

  @override
  Widget build(BuildContext context) {
    final adminProvider = Provider.of<AdminProvider>(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryPurple,
        title: const Text(
          'Purchased Orders',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: adminProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : adminProvider.error != null
          ? Center(child: Text('Error: ${adminProvider.error}'))
          : adminProvider.orders.isEmpty
          ? const Center(child: Text('No purchased orders yet'))
          : RefreshIndicator(
              onRefresh: () => adminProvider.loadPurchasedOrders(),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: adminProvider.orders.length,
                itemBuilder: (ctx, i) {
                  final order = adminProvider.orders[i];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Order #${order.orderId}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              Chip(
                                label: Text(
                                  order.processed ? 'Processed' : 'Pending',
                                ),
                                backgroundColor: order.processed
                                    ? Colors.green
                                    : Colors.orange,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('Customer: ${order.userName}'),
                          Text(
                            'Date: ${DateFormat('dd MMM yyyy, HH:mm').format(order.createdAt)}',
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '\$${order.totalAmount}',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: primaryPurple,
                                ),
                              ),
                              if (!order.processed)
                                ElevatedButton(
                                  onPressed: () async {
                                    await adminProvider.processOrder(
                                      order.orderId,
                                    );
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Order marked as processed',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                  ),
                                  child: const Text(
                                    'Mark Processed',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                            ],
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

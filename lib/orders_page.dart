import 'package:flutter/material.dart';
import 'app_state.dart';

class OrdersPage extends StatelessWidget {
  final bool embedded;
  const OrdersPage({super.key, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: storeState,
      builder: (context, _) {
        final orders = storeState.orders;
        return Scaffold(
          appBar: AppBar(
            backgroundColor: shopeeOrange,
            foregroundColor: Colors.white,
            automaticallyImplyLeading: !embedded,
            title: Text('Riwayat Pesanan (${orders.length})'),
          ),
          body: orders.isEmpty
              ? const Center(child: Text('Belum ada transaksi pesanan.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: orders.length,
                  itemBuilder: (context, i) {
                    final o = orders[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  o.id,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Chip(
                                  label: Text(o.status),
                                  backgroundColor: shopeeLightOrange,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ...o.items.map(
                              (e) => Text(
                                '• ${e.product.title} x${e.quantity}',
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                            const Divider(),
                            Text(
                              'Total: ${storeState.formatPrice(o.totalUsd)}',
                              style: const TextStyle(
                                color: shopeeOrange,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
import 'package:flutter/material.dart';
import 'app_state.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: storeState,
      builder: (context, _) {
        final items = storeState.cart;
        return Scaffold(
          appBar: AppBar(
            backgroundColor: shopeeOrange,
            foregroundColor: Colors.white,
            title: Text('Keranjang Saya (${storeState.cartCount})'),
          ),
          body: items.isEmpty
              ? const Center(child: Text('Keranjang masih kosong'))
              : ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final entry = items[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: Image.network(
                          entry.product.thumbnail,
                          width: 54,
                          height: 54,
                          fit: BoxFit.cover,
                        ),
                        title: Text(entry.product.title),
                        subtitle: Text(
                          'Subtotal: ${storeState.formatPrice(entry.subtotal)}',
                          style: const TextStyle(
                            color: shopeeOrange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: () => storeState.updateQty(
                                entry.product.id,
                                -1,
                              ),
                            ),
                            Text('${entry.quantity}'),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () =>
                                  storeState.updateQty(entry.product.id, 1),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => storeState.removeFromCart(index),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
          bottomNavigationBar: Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total Pembayaran'),
                    Text(
                      storeState.formatPrice(storeState.cartTotalUsd),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: shopeeOrange,
                      ),
                    ),
                  ],
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: shopeeOrange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 14,
                    ),
                  ),
                  onPressed: items.isEmpty
                      ? null
                      : () {
                          final record = storeState.checkoutCart();
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Checkout Berhasil'),
                              content: Text(
                                'Invoice ${record.id} tersimpan ke Riwayat Pesanan.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    Navigator.pushReplacementNamed(
                                      context,
                                      '/orders',
                                    );
                                  },
                                  child: const Text('Lihat Pesanan'),
                                ),
                              ],
                            ),
                          );
                        },
                  child: const Text('Checkout'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
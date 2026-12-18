import 'package:flutter/material.dart';
import 'app_state.dart';
import 'detail_page.dart';

class WishlistPage extends StatelessWidget {
  final bool embedded;
  const WishlistPage({super.key, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: storeState,
      builder: (context, _) {
        final items = storeState.wishlist;
        return Scaffold(
          appBar: AppBar(
            backgroundColor: shopeeOrange,
            foregroundColor: Colors.white,
            automaticallyImplyLeading: !embedded,
            title: Text('Wishlist Saya (${items.length})'),
          ),
          body: items.isEmpty
              ? const Center(
                  child: Text('Belum ada produk di wishlist.'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: items.length,
                  itemBuilder: (context, idx) {
                    final p = items[idx];
                    return Card(
                      child: ListTile(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailPage(product: p),
                          ),
                        ),
                        leading: Image.network(
                          p.thumbnail,
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                        ),
                        title: Text(p.title),
                        subtitle: Text(
                          storeState.formatPrice(p.price),
                          style: const TextStyle(
                            color: shopeeOrange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        trailing: Wrap(
                          spacing: 6,
                          children: [
                            IconButton(
                              tooltip: 'Pindahkan ke Keranjang',
                              icon: const Icon(
                                Icons.add_shopping_cart,
                                color: shopeeOrange,
                              ),
                              onPressed: () {
                                storeState.addToCart(p);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Dipindahkan ke keranjang'),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              tooltip: 'Hapus',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => storeState.toggleWishlist(p),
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
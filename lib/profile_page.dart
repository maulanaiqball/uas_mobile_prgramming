import 'package:flutter/material.dart';
import 'app_state.dart';

class ProfilePage extends StatelessWidget {
  final bool embedded;
  const ProfilePage({super.key, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: storeState,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: shopeeOrange,
            foregroundColor: Colors.white,
            automaticallyImplyLeading: !embedded,
            title: const Text('Profil & Pengaturan'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: shopeeOrange,
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  title: Text(
                    storeState.buyerName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Wishlist: ${storeState.wishlist.length} • Pesanan: ${storeState.orders.length} • Keranjang: ${storeState.cartCount}',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      activeColor: shopeeOrange,
                      title: const Text('Tampilkan Harga dalam Rupiah (IDR)'),
                      subtitle: const Text('Matikan untuk menampilkan USD'),
                      value: storeState.useIdr,
                      onChanged: storeState.setUseIdr,
                    ),
                    SwitchListTile(
                      activeColor: shopeeOrange,
                      title: const Text('Grid Katalog Padat (6 Kolom Desktop)'),
                      value: storeState.compactGrid,
                      onChanged: storeState.setCompactGrid,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.shopping_cart),
                      title: const Text('Buka Keranjang'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.pushNamed(context, '/cart'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.receipt_long),
                      title: const Text('Buka Riwayat Pesanan'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.pushNamed(context, '/orders'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
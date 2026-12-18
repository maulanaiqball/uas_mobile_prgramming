import 'package:flutter/material.dart';
import 'app_state.dart';
import 'product_model.dart';

class DetailPage extends StatefulWidget {
  final Product product;
  const DetailPage({super.key, required this.product});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late String selectedImage;
  int quantity = 1;

  @override
  void initState() {
    super.initState();
    selectedImage = widget.product.thumbnail;
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 850;
    final gallery = widget.product.images.isNotEmpty
        ? widget.product.images
        : [widget.product.thumbnail];

    return AnimatedBuilder(
      animation: storeState,
      builder: (context, _) {
        final saved = storeState.isWishlisted(widget.product.id);
        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          appBar: AppBar(
            backgroundColor: shopeeOrange,
            foregroundColor: Colors.white,
            title: const Text('Rincian Produk'),
            actions: [
              IconButton(
                icon: Icon(saved ? Icons.favorite : Icons.favorite_border),
                onPressed: () => storeState.toggleWishlist(widget.product),
              ),
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                onPressed: () => Navigator.pushNamed(context, '/cart'),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1200),
                padding: const EdgeInsets.all(20),
                color: Colors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    isWide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildGallery(gallery),
                              const SizedBox(width: 32),
                              Expanded(child: _buildInfoPanel(context, saved)),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildGallery(gallery),
                              const SizedBox(height: 24),
                              _buildInfoPanel(context, saved),
                            ],
                          ),
                    const SizedBox(height: 36),
                    const Divider(),
                    const Text(
                      'SPESIFIKASI & DESKRIPSI PRODUK',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.product.description,
                      style: const TextStyle(fontSize: 15, height: 1.6),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGallery(List<String> gallery) {
    return SizedBox(
      width: 420,
      child: Column(
        children: [
          Container(
            height: 380,
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.withOpacity(0.2)),
            ),
            child: Image.network(selectedImage, fit: BoxFit.cover),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 76,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: gallery.length,
              itemBuilder: (context, idx) {
                final url = gallery[idx];
                final active = url == selectedImage;
                return GestureDetector(
                  onTap: () => setState(() => selectedImage = url),
                  child: Container(
                    width: 76,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: active ? shopeeOrange : Colors.grey.shade300,
                        width: active ? 2 : 1,
                      ),
                    ),
                    child: Image.network(url, fit: BoxFit.cover),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoPanel(BuildContext context, bool saved) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.product.title,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Kategori: ${widget.product.category} • ★ ${widget.product.rating}',
          style: const TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          color: shopeeLightOrange,
          child: Text(
            storeState.formatPrice(widget.product.price),
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: shopeeOrange,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            const SizedBox(width: 90, child: Text('Kuantitas')),
            IconButton(
              onPressed: () =>
                  setState(() => quantity = quantity > 1 ? quantity - 1 : 1),
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text('$quantity', style: const TextStyle(fontSize: 16)),
            IconButton(
              onPressed: () => setState(() => quantity++),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ElevatedButton.icon(
              onPressed: () {
                storeState.addToCart(widget.product, qty: quantity);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Ditambahkan ke keranjang')),
                );
              },
              icon: const Icon(Icons.add_shopping_cart, color: shopeeOrange),
              label: const Text(
                'Masukkan Keranjang',
                style: TextStyle(color: shopeeOrange),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: shopeeLightOrange,
                side: const BorderSide(color: shopeeOrange),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final order = storeState.buyNow(widget.product, quantity);
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Pesanan Dibuat'),
                    content: Text(
                      'No. Invoice: ${order.id}\nTotal: ${storeState.formatPrice(order.totalUsd)}',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.pushNamed(context, '/orders');
                        },
                        child: const Text('Lihat Pesanan'),
                      ),
                    ],
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: shopeeOrange,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              ),
              child: const Text('Beli Sekarang'),
            ),
            OutlinedButton.icon(
              onPressed: () => storeState.toggleWishlist(widget.product),
              icon: Icon(
                saved ? Icons.favorite : Icons.favorite_border,
                color: shopeeOrange,
              ),
              label: Text(saved ? 'Tersimpan' : 'Wishlist'),
            ),
          ],
        ),
      ],
    );
  }
}
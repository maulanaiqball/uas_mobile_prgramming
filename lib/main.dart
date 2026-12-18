import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'app_state.dart';
import 'cart_page.dart';
import 'category_page.dart';
import 'detail_page.dart';
import 'orders_page.dart';
import 'product_model.dart';
import 'profile_page.dart';
import 'wishlist_page.dart';

void main() {
  runApp(const ShopeeUasApp());
}

class ShopeeUasApp extends StatelessWidget {
  const ShopeeUasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: storeState,
      builder: (context, _) {
        return MaterialApp(
          title: 'Shopee Catalog - UAS Pemrograman Mobile',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            primaryColor: shopeeOrange,
            scaffoldBackgroundColor: const Color(0xFFF5F5F5),
            fontFamily: 'Roboto',
          ),
          home: const AppShell(),
          routes: {
            '/cart': (context) => const CartPage(),
            '/wishlist': (context) => const WishlistPage(),
            '/orders': (context) => const OrdersPage(),
            '/profile': (context) => const ProfilePage(),
          },
        );
      },
    );
  }
}

class AppShell extends StatefulWidget {
  final int initialIndex;
  const AppShell({super.key, this.initialIndex = 0});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _openTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 900;
    final pages = [
      CatalogPage(onNavigateTab: _openTab),
      const CategoryPage(),
      const WishlistPage(embedded: true),
      const OrdersPage(embedded: true),
      const ProfilePage(embedded: true),
    ];

    return AnimatedBuilder(
      animation: storeState,
      builder: (context, _) {
        return Scaffold(
          body: Row(
            children: [
              if (isDesktop)
                NavigationRail(
                  selectedIndex: _currentIndex,
                  onDestinationSelected: _openTab,
                  backgroundColor: Colors.white,
                  selectedIconTheme: const IconThemeData(color: shopeeOrange),
                  selectedLabelTextStyle: const TextStyle(
                    color: shopeeOrange,
                    fontWeight: FontWeight.bold,
                  ),
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    const NavigationRailDestination(
                      icon: Icon(Icons.storefront_outlined),
                      selectedIcon: Icon(Icons.storefront),
                      label: Text('Katalog'),
                    ),
                    const NavigationRailDestination(
                      icon: Icon(Icons.category_outlined),
                      selectedIcon: Icon(Icons.category),
                      label: Text('Kategori'),
                    ),
                    NavigationRailDestination(
                      icon: Badge(
                        isLabelVisible: storeState.wishlist.isNotEmpty,
                        label: Text('${storeState.wishlist.length}'),
                        child: const Icon(Icons.favorite_border),
                      ),
                      selectedIcon: const Icon(Icons.favorite),
                      label: const Text('Wishlist'),
                    ),
                    NavigationRailDestination(
                      icon: Badge(
                        isLabelVisible: storeState.orders.isNotEmpty,
                        label: Text('${storeState.orders.length}'),
                        child: const Icon(Icons.receipt_long_outlined),
                      ),
                      selectedIcon: const Icon(Icons.receipt_long),
                      label: const Text('Pesanan'),
                    ),
                    const NavigationRailDestination(
                      icon: Icon(Icons.person_outline),
                      selectedIcon: Icon(Icons.person),
                      label: Text('Profil'),
                    ),
                  ],
                ),
              Expanded(child: pages[_currentIndex]),
            ],
          ),
          bottomNavigationBar: isDesktop
              ? null
              : BottomNavigationBar(
                  currentIndex: _currentIndex,
                  onTap: _openTab,
                  type: BottomNavigationBarType.fixed,
                  selectedItemColor: shopeeOrange,
                  unselectedItemColor: Colors.grey[700],
                  items: [
                    const BottomNavigationBarItem(
                      icon: Icon(Icons.storefront),
                      label: 'Katalog',
                    ),
                    const BottomNavigationBarItem(
                      icon: Icon(Icons.category),
                      label: 'Kategori',
                    ),
                    BottomNavigationBarItem(
                      icon: Text(
                        '${storeState.wishlist.length}',
                        style: const TextStyle(fontSize: 10),
                      ),
                      activeIcon: const Icon(Icons.favorite),
                      label: 'Wishlist',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.receipt_long),
                      label: 'Pesanan',
                    ),
                    const BottomNavigationBarItem(
                      icon: Icon(Icons.person),
                      label: 'Profil',
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class CatalogPage extends StatefulWidget {
  final ValueChanged<int>? onNavigateTab;
  const CatalogPage({super.key, this.onNavigateTab});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  late Future<ProductResponse> futureProducts;
  String searchQuery = '';
  String sortBy = 'default';

  @override
  void initState() {
    super.initState();
    futureProducts = fetchProducts();
  }

  Future<ProductResponse> fetchProducts() async {
    final response =
        await http.get(Uri.parse('https://dummyjson.com/products?limit=60'));
    if (response.statusCode == 200) {
      return ProductResponse.fromJson(
        json.decode(response.body) as Map<String, dynamic>,
      );
    }
    throw Exception('Gagal memuat data produk (HTTP ${response.statusCode})');
  }

  PreferredSizeWidget _buildHeader(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return AppBar(
      backgroundColor: shopeeOrange,
      elevation: 0,
      title: Row(
        children: [
          const Text(
            'Shopee',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(2),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: TextField(
                        onChanged: (v) => setState(() => searchQuery = v),
                        decoration: const InputDecoration(
                          hintText: 'Cari produk, merek, dan kategori',
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: 56,
                    height: 34,
                    margin: const EdgeInsets.all(3),
                    color: shopeeOrange,
                    child: const Icon(Icons.search, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
          if (width >= 650) ...[
            const SizedBox(width: 12),
            TextButton.icon(
              onPressed: () => widget.onNavigateTab?.call(1),
              icon: const Icon(Icons.category, color: Colors.white, size: 18),
              label: const Text(
                'Kategori',
                style: TextStyle(color: Colors.white),
              ),
            ),
            TextButton.icon(
              onPressed: () => widget.onNavigateTab?.call(3),
              icon: const Icon(Icons.receipt_long, color: Colors.white, size: 18),
              label: const Text(
                'Pesanan',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ],
      ),
      actions: [
        AnimatedBuilder(
          animation: storeState,
          builder: (context, _) {
            return Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.shopping_cart_outlined,
                    color: Colors.white,
                    size: 26,
                  ),
                  onPressed: () => Navigator.pushNamed(context, '/cart'),
                ),
                if (storeState.cartCount > 0)
                  Positioned(
                    right: 6,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${storeState.cartCount}',
                        style: const TextStyle(
                          color: shopeeOrange,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(width: 12),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final columns = width >= 1150
        ? (storeState.compactGrid ? 6 : 4)
        : (width >= 720 ? 3 : 2);

    return Scaffold(
      appBar: _buildHeader(context),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                color: Colors.white,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    const Text(
                      'REKOMENDASI PRODUK',
                      style: TextStyle(
                        color: shopeeOrange,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Urutkan: ', style: TextStyle(fontSize: 13)),
                        DropdownButton<String>(
                          value: sortBy,
                          underline: const SizedBox(),
                          items: const [
                            DropdownMenuItem(
                              value: 'default',
                              child: Text('Default'),
                            ),
                            DropdownMenuItem(
                              value: 'price_asc',
                              child: Text('Harga Terendah'),
                            ),
                            DropdownMenuItem(
                              value: 'price_desc',
                              child: Text('Harga Tertinggi'),
                            ),
                            DropdownMenuItem(
                              value: 'rating_desc',
                              child: Text('Rating Tertinggi'),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => sortBy = val);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FutureBuilder<ProductResponse>(
                future: futureProducts,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(60),
                      child: Center(
                        child: CircularProgressIndicator(color: shopeeOrange),
                      ),
                    );
                  }
                  if (snapshot.hasError) {
                    return Container(
                      color: Colors.white,
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 48,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 12),
                          Text('${snapshot.error}', textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: shopeeOrange,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () {
                              setState(() {
                                futureProducts = fetchProducts();
                              });
                            },
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    );
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: Text('Tidak ada data'));
                  }

                  final items = snapshot.data!.products.where((p) {
                    final q = searchQuery.toLowerCase();
                    return p.title.toLowerCase().contains(q) ||
                        p.category.toLowerCase().contains(q);
                  }).toList();

                  if (sortBy == 'price_asc') {
                    items.sort((a, b) => a.price.compareTo(b.price));
                  } else if (sortBy == 'price_desc') {
                    items.sort((a, b) => b.price.compareTo(a.price));
                  } else if (sortBy == 'rating_desc') {
                    items.sort((a, b) => b.rating.compareTo(a.rating));
                  }

                  if (items.isEmpty) {
                    return Container(
                      color: Colors.white,
                      padding: const EdgeInsets.all(40),
                      child: const Center(
                        child: Text('Produk tidak ditemukan.'),
                      ),
                    );
                  }

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      childAspectRatio: 0.68,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final product = items[index];
                      return AnimatedBuilder(
                        animation: storeState,
                        builder: (context, _) {
                          final saved = storeState.isWishlisted(product.id);
                          return InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetailPage(product: product),
                                ),
                              );
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(
                                  color: Colors.grey.withOpacity(0.2),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Stack(
                                      children: [
                                        Positioned.fill(
                                          child: Image.network(
                                            product.thumbnail,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                const Center(
                                                  child: Icon(
                                                    Icons.broken_image,
                                                  ),
                                                ),
                                          ),
                                        ),
                                        Positioned(
                                          top: 6,
                                          right: 6,
                                          child: InkWell(
                                            onTap: () => storeState
                                                .toggleWishlist(product),
                                            child: CircleAvatar(
                                              radius: 15,
                                              backgroundColor: Colors.white
                                                  .withOpacity(0.9),
                                              child: Icon(
                                                saved
                                                    ? Icons.favorite
                                                    : Icons.favorite_border,
                                                size: 16,
                                                color: saved
                                                    ? shopeeOrange
                                                    : Colors.grey[700],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          product.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          storeState.formatPrice(product.price),
                                          style: const TextStyle(
                                            color: shopeeOrange,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '★ ${product.rating} • ${product.category}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

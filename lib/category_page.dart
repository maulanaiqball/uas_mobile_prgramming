import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'app_state.dart';
import 'detail_page.dart';
import 'product_model.dart';

class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  late Future<List<CategoryItem>> _categoriesFuture;
  CategoryItem? _selectedCategory;
  Future<ProductResponse>? _productsFuture;
  double _maxPriceUsd = 2000;

  @override
  void initState() {
    super.initState();
    _categoriesFuture = _fetchCategories();
  }

  Future<List<CategoryItem>> _fetchCategories() async {
    final res = await http
        .get(Uri.parse('https://dummyjson.com/products/categories'));
    if (res.statusCode != 200) {
      throw Exception('Gagal memuat daftar kategori (HTTP ${res.statusCode})');
    }
    final decoded = json.decode(res.body) as List;
    final items = decoded
        .map((e) => CategoryItem.fromJson(e as Map<String, dynamic>))
        .toList();
    if (items.isNotEmpty && _selectedCategory == null) {
      _selectedCategory = items.first;
      _productsFuture = _fetchProductsByCategory(items.first.slug);
    }
    return items;
  }

  Future<ProductResponse> _fetchProductsByCategory(String slug) async {
    final res = await http
        .get(Uri.parse('https://dummyjson.com/products/category/$slug'));
    if (res.statusCode != 200) {
      throw Exception(
        'Gagal memuat produk kategori $slug (HTTP ${res.statusCode})',
      );
    }
    return ProductResponse.fromJson(
      json.decode(res.body) as Map<String, dynamic>,
    );
  }

  void _selectCategory(CategoryItem cat) {
    setState(() {
      _selectedCategory = cat;
      _productsFuture = _fetchProductsByCategory(cat.slug);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: shopeeOrange,
        foregroundColor: Colors.white,
        title: const Text('Eksplorasi Kategori (API)'),
      ),
      body: FutureBuilder<List<CategoryItem>>(
        future: _categoriesFuture,
        builder: (context, catSnap) {
          if (catSnap.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: shopeeOrange),
            );
          }
          if (catSnap.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${catSnap.error}'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _categoriesFuture = _fetchCategories();
                      });
                    },
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final categories = catSnap.data ?? [];
          return Column(
            children: [
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: SizedBox(
                  height: 40,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      final active = _selectedCategory?.slug == cat.slug;
                      return ChoiceChip(
                        label: Text(cat.name),
                        selected: active,
                        selectedColor: shopeeOrange,
                        labelStyle: TextStyle(
                          color: active ? Colors.white : Colors.black87,
                        ),
                        onSelected: (_) => _selectCategory(cat),
                      );
                    },
                  ),
                ),
              ),
              Container(
                color: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Row(
                  children: [
                    Text(
                      'Batas Harga: ${storeState.formatPrice(_maxPriceUsd)}',
                      style: const TextStyle(fontSize: 13),
                    ),
                    Expanded(
                      child: Slider(
                        activeColor: shopeeOrange,
                        min: 50,
                        max: 2000,
                        value: _maxPriceUsd,
                        onChanged: (v) => setState(() => _maxPriceUsd = v),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _productsFuture == null
                    ? const Center(child: Text('Pilih kategori'))
                    : FutureBuilder<ProductResponse>(
                        future: _productsFuture,
                        builder: (context, prodSnap) {
                          if (prodSnap.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(
                                color: shopeeOrange,
                              ),
                            );
                          }
                          if (prodSnap.hasError) {
                            return Center(child: Text('${prodSnap.error}'));
                          }
                          final filtered = (prodSnap.data?.products ?? [])
                              .where((p) => p.price <= _maxPriceUsd)
                              .toList();
                          if (filtered.isEmpty) {
                            return const Center(
                              child: Text('Tidak ada produk pada rentang ini.'),
                            );
                          }
                          return GridView.builder(
                            padding: const EdgeInsets.all(16),
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 230,
                              childAspectRatio: 0.72,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                            ),
                            itemCount: filtered.length,
                            itemBuilder: (context, i) {
                              final p = filtered[i];
                              return InkWell(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => DetailPage(product: p),
                                  ),
                                ),
                                child: Card(
                                  color: Colors.white,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Image.network(
                                          p.thumbnail,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              p.title,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style:
                                                  const TextStyle(fontSize: 12),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              storeState.formatPrice(p.price),
                                              style: const TextStyle(
                                                color: shopeeOrange,
                                                fontWeight: FontWeight.bold,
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
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
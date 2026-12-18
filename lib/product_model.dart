class CategoryItem {
  final String slug;
  final String name;
  final String url;

  CategoryItem({
    required this.slug,
    required this.name,
    required this.url,
  });

  factory CategoryItem.fromJson(Map<String, dynamic> json) {
    return CategoryItem(
      slug: (json['slug'] ?? '').toString(),
      name: (json['name'] ?? json['slug'] ?? '').toString(),
      url: (json['url'] ?? '').toString(),
    );
  }
}

class ProductResponse {
  final List<Product> products;

  ProductResponse({required this.products});

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    final list = (json['products'] as List? ?? []);
    return ProductResponse(
      products: list
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Product {
  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double rating;
  final String thumbnail;
  final List<String> images;

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.rating,
    required this.thumbnail,
    required this.images,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      category: (json['category'] ?? 'general').toString(),
      price: (json['price'] as num?)?.toDouble() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      thumbnail: (json['thumbnail'] ?? '').toString(),
      images: List<String>.from(json['images'] ?? const []),
    );
  }
}
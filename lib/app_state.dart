import 'package:flutter/material.dart';
import 'product_model.dart';

const Color shopeeOrange = Color(0xFFEE4D2D);
const Color shopeeLightOrange = Color(0xFFFFF5F4);

class CartEntry {
  final Product product;
  int quantity;

  CartEntry({
    required this.product,
    this.quantity = 1,
  });

  double get subtotal => product.price * quantity;
}

class OrderRecord {
  final String id;
  final DateTime createdAt;
  final List<CartEntry> items;
  final double totalUsd;
  final String status;

  OrderRecord({
    required this.id,
    required this.createdAt,
    required this.items,
    required this.totalUsd,
    required this.status,
  });
}

class StoreState extends ChangeNotifier {
  final List<CartEntry> cart = [];
  final List<Product> wishlist = [];
  final List<OrderRecord> orders = [];

  bool useIdr = true;
  bool compactGrid = false;
  double usdToIdr = 15000;
  String buyerName = 'Maulana Muhammad Iqbal';

  String formatPrice(double usd) {
    if (useIdr) {
      final raw = (usd * usdToIdr).round().toString();
      final formatted = raw.replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]}.',
      );
      return 'Rp $formatted';
    }
    return '\$ ${usd.toStringAsFixed(2)}';
  }

  int get cartCount => cart.fold(0, (sum, e) => sum + e.quantity);
  double get cartTotalUsd => cart.fold(0, (sum, e) => sum + e.subtotal);

  void addToCart(Product product, {int qty = 1}) {
    final idx = cart.indexWhere((e) => e.product.id == product.id);
    if (idx >= 0) {
      cart[idx].quantity += qty;
    } else {
      cart.add(CartEntry(product: product, quantity: qty));
    }
    notifyListeners();
  }

  void updateQty(int productId, int delta) {
    final idx = cart.indexWhere((e) => e.product.id == productId);
    if (idx < 0) return;
    final next = cart[idx].quantity + delta;
    if (next <= 0) {
      cart.removeAt(idx);
    } else {
      cart[idx].quantity = next;
    }
    notifyListeners();
  }

  void removeFromCart(int index) {
    if (index < 0 || index >= cart.length) return;
    cart.removeAt(index);
    notifyListeners();
  }

  bool isWishlisted(int productId) => wishlist.any((p) => p.id == productId);

  void toggleWishlist(Product product) {
    final idx = wishlist.indexWhere((p) => p.id == product.id);
    if (idx >= 0) {
      wishlist.removeAt(idx);
    } else {
      wishlist.add(product);
    }
    notifyListeners();
  }

  OrderRecord checkoutCart() {
    final snapshot = cart
        .map((e) => CartEntry(product: e.product, quantity: e.quantity))
        .toList();
    final record = OrderRecord(
      id: 'INV-${DateTime.now().millisecondsSinceEpoch}',
      createdAt: DateTime.now(),
      items: snapshot,
      totalUsd: cartTotalUsd,
      status: 'Diproses',
    );
    orders.insert(0, record);
    cart.clear();
    notifyListeners();
    return record;
  }

  OrderRecord buyNow(Product product, int qty) {
    final record = OrderRecord(
      id: 'INV-${DateTime.now().millisecondsSinceEpoch}',
      createdAt: DateTime.now(),
      items: [CartEntry(product: product, quantity: qty)],
      totalUsd: product.price * qty,
      status: 'Diproses',
    );
    orders.insert(0, record);
    notifyListeners();
    return record;
  }

  void setUseIdr(bool value) {
    useIdr = value;
    notifyListeners();
  }

  void setCompactGrid(bool value) {
    compactGrid = value;
    notifyListeners();
  }
}

final StoreState storeState = StoreState();
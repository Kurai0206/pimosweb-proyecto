import 'package:flutter/foundation.dart';
import '../models/product_model.dart';

class CartItem {
  final ProductModel product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  double get subtotal => product.price * quantity;
}

class CartController extends ChangeNotifier {
  final Map<int, CartItem> _items = <int, CartItem>{};

  List<CartItem> get items => List<CartItem>.unmodifiable(_items.values);

  int get totalCount => _items.values.fold<int>(
        0,
        (int sum, CartItem item) => sum + item.quantity,
      );

  double get totalAmount => _items.values.fold<double>(
        0.0,
        (double sum, CartItem item) => sum + item.subtotal,
      );

  /// Alias para mantener compatibilidad con pantallas que consulten `subtotal`.
  double get subtotal => totalAmount;

  bool get isEmpty => _items.isEmpty;

  int quantityOf(int productId) => _items[productId]?.quantity ?? 0;

  void addProduct(ProductModel product) {
    if (!product.isAvailable) return;
    final CartItem? existing = _items[product.id];
    if (existing != null) {
      existing.quantity += 1;
    } else {
      _items[product.id] = CartItem(product: product, quantity: 1);
    }
    notifyListeners();
  }

  void decrementProduct(int productId) {
    final CartItem? existing = _items[productId];
    if (existing == null) return;
    if (existing.quantity > 1) {
      existing.quantity -= 1;
    } else {
      _items.remove(productId);
    }
    notifyListeners();
  }

  void removeProduct(int productId) {
    if (_items.remove(productId) != null) {
      notifyListeners();
    }
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }
}
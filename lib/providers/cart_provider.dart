import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/cart_item.dart';

class CartProvider with ChangeNotifier {
  final Map<String, CartItem> _items = {};
  Map<String, CartItem> get items => _items;
  int get itemCount => _items.length;

  double get totalAmount {
    var total = 0.0;
    _items.forEach((key, item) {
      if (item.isSelected) total += item.product.price * item.quantity;
    });
    return total;
  }

  void addItem(Product product) {
    if (_items.containsKey(product.id)) {
      _items.update(product.id, (existing) => CartItem(id: existing.id, product: existing.product, quantity: existing.quantity + 1, isSelected: existing.isSelected));
    } else {
      _items.putIfAbsent(product.id, () => CartItem(id: DateTime.now().toString(), product: product, quantity: 1));
    }
    notifyListeners();
  }

  void removeSingleItem(String productId) {
    if (!_items.containsKey(productId)) return;
    if (_items[productId]!.quantity > 1) {
      _items.update(productId, (existing) => CartItem(id: existing.id, product: existing.product, quantity: existing.quantity - 1, isSelected: existing.isSelected));
    } else {
      _items.remove(productId);
    }
    notifyListeners();
  }

  void removeItem(String productId) { _items.remove(productId); notifyListeners(); }
  
  void toggleSelection(String productId) {
    if (_items.containsKey(productId)) {
      _items.update(productId, (item) => CartItem(id: item.id, product: item.product, quantity: item.quantity, isSelected: !item.isSelected));
      notifyListeners();
    }
  }

  void clear() { _items.clear(); notifyListeners(); }
}
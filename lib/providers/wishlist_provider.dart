import 'package:flutter/material.dart';
import '../models/product_model.dart';

class WishlistProvider with ChangeNotifier {
  final Map<String, List<Product>> _userWishlists = {};

  List<Product> getItems(String userId) {
    return _userWishlists[userId] ?? [];
  }

  bool isWishlisted(String userId, String productId) {
    final userList = _userWishlists[userId];
    if (userList == null) return false;
    return userList.any((item) => item.id == productId);
  }

  void toggleWishlist(String userId, Product product) {
    if (!_userWishlists.containsKey(userId)) {
      _userWishlists[userId] = [];
    }
    final userList = _userWishlists[userId]!;
    
    if (userList.any((item) => item.id == product.id)) {
      userList.removeWhere((item) => item.id == product.id);
    } else {
      userList.add(product);
    }
    notifyListeners();
  }
}
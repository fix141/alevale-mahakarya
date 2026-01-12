import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../services/api_service.dart';

class OrderProvider with ChangeNotifier {
  List<OrderModel> _orders = [];
  List<OrderModel> get orders => _orders;

  Future<void> fetchOrders() async {
    _orders = await ApiService.fetchMyOrders();
    notifyListeners();
  }

  Future<bool> createOrder(Map<String, dynamic> orderData) async {
    final success = await ApiService.createOrder(orderData);
    if (success) await fetchOrders(); 
    return success;
  }
}
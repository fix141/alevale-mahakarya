import 'package:flutter/material.dart';
import '../models/review_model.dart';
import '../services/api_service.dart';

class ReviewProvider with ChangeNotifier {
  List<ReviewModel> _reviews = [];
  List<ReviewModel> get reviews => _reviews;
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> fetchReviews(String productId) async {
    _isLoading = true;
    _reviews = await ApiService.fetchReviews(productId);
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addReview(String productId, double rating, String comment) async {
    bool success = await ApiService.submitReview(productId, rating, comment);
    if (success) {
      await fetchReviews(productId); 
    }
    return success;
  }
}
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    final user = await ApiService.login(email, password);
    _isLoading = false;
    if (user != null) {
      _currentUser = user;
      notifyListeners();
      return true;
    }
    notifyListeners();
    return false;
  }

  Future<bool> register(
      String name, String email, String password, String address) async {
    _isLoading = true;
    notifyListeners();
    final success = await ApiService.register(name, email, password, address);
    _isLoading = false;
    notifyListeners();
    return success;
  }

  Future<bool> forgotPassword(String email) async {
    _isLoading = true;
    notifyListeners();
    final success = await ApiService.forgotPassword(email);
    _isLoading = false;
    notifyListeners();
    return success;
  }

  // UPDATE STATE USER SETELAH EDIT PROFILE
  Future<bool> updateUserInfo(
      {required String name,
      required String email,
      required String address,
      String? password,
      String? imagePath}) async {
    _isLoading = true;
    notifyListeners();

    // Panggil ApiService yang bener (pake POST multipart dengan _method PUT)
    final updatedUser = await ApiService.updateProfile(
        name: name,
        email: email,
        address: address,
        password: password,
        imagePath: imagePath);

    _isLoading = false;
    if (updatedUser != null) {
      _currentUser = updatedUser; // Update user di memori aplikasi
      notifyListeners();
      return true;
    }
    notifyListeners();
    return false;
  }

  void logout() {
    ApiService.logout();
    _currentUser = null;
    notifyListeners();
  }
}

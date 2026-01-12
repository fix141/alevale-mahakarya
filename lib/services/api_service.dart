import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';
import '../models/order_model.dart';
import '../models/review_model.dart';

class ApiService {
  static String? _token; 
  static void setToken(String token) { _token = token; }

  static Map<String, String> _getHeaders() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
  }

  // --- LOGIN & REGISTER ---
  static Future<UserModel?> login(String email, String password) async {
    final url = Uri.parse('${Constants.baseUrl}/login');
    try {
      final response = await http.post(url, headers: _getHeaders(), body: json.encode({'email': email, 'password': password}));
      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        if (body['success'] == true) {
          final data = body['data'];
          setToken(data['token']);
          return UserModel.fromJson(data['user'], token: data['token']);
        }
      }
    } catch (e) { print("Login Error: $e"); }
    return null;
  }

  static Future<bool> register(String name, String email, String password, String address) async {
    final url = Uri.parse('${Constants.baseUrl}/register');
    try {
      final response = await http.post(url, headers: _getHeaders(), body: json.encode({
        'name': name, 'email': email, 'password': password, 'password_confirmation': password, 'address': address
      }));
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) { return false; }
  }

  static Future<bool> forgotPassword(String email) async {
    final url = Uri.parse('${Constants.baseUrl}/forgot-password');
    try {
      final response = await http.post(url, headers: _getHeaders(), body: json.encode({'email': email}));
      return response.statusCode == 200;
    } catch (e) { return false; }
  }

  // --- UPDATE PROFILE (Multipart) ---
  static Future<UserModel?> updateProfile({required String name, required String email, required String address, String? password, String? imagePath}) async {
    final url = Uri.parse('${Constants.baseUrl}/user/update');
    var request = http.MultipartRequest('POST', url);
    request.headers.addAll({'Accept': 'application/json', if (_token != null) 'Authorization': 'Bearer $_token'});
    request.fields.addAll({'name': name, 'email': email, 'address': address, '_method': 'PUT'});
    if (password != null && password.isNotEmpty) {
      request.fields['password'] = password;
      request.fields['password_confirmation'] = password;
    }
    if (imagePath != null) {
      request.files.add(await http.MultipartFile.fromPath('photo', imagePath));
    }
    try {
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        return UserModel.fromJson(body['user'], token: _token ?? "");
      }
    } catch (e) { print("Update Profile Error: $e"); }
    return null;
  }

  // --- PAYMENT (FIXED) ---
  static Future<bool> uploadPaymentProof(int orderId, String filePath) async {
    final url = Uri.parse('${Constants.baseUrl}/orders/$orderId/upload-proof');
    try {
      var request = http.MultipartRequest('POST', url);
      request.headers.addAll({
        'Accept': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      });
      // Key 'payment_proof' harus sama dengan yang ada di Controller Laravel lo
      request.files.add(await http.MultipartFile.fromPath('payment_proof', filePath));
      
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      
      print("Upload Status: ${response.statusCode}");
      print("Upload Response: ${response.body}");
      
      return response.statusCode == 200;
    } catch (e) { 
      print("Payment Error: $e"); 
      return false; 
    }
  }

  // --- PRODUCTS & REVIEWS ---
  static Future<List<Product>> fetchProducts() async {
    final url = Uri.parse('${Constants.baseUrl}/products');
    try {
      final response = await http.get(url, headers: _getHeaders());
      if (response.statusCode == 200) {
        final dynamic body = json.decode(response.body);
        final List<dynamic> data = (body is Map && body.containsKey('data')) ? body['data'] : body;
        return data.map((json) => Product.fromJson(json)).toList();
      }
    } catch (e) { print(e); }
    return [];
  }

  static Future<List<ReviewModel>> fetchReviews(String productId) async {
    final url = Uri.parse('${Constants.baseUrl}/products/$productId/reviews');
    try {
      final response = await http.get(url, headers: _getHeaders());
      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final List<dynamic> data = body is Map ? (body['data'] ?? []) : body;
        return data.map((j) => ReviewModel.fromJson(j)).toList();
      }
    } catch (e) { print(e); }
    return [];
  }

  static Future<bool> submitReview(String productId, double rating, String comment) async {
    final url = Uri.parse('${Constants.baseUrl}/reviews');
    try {
      final response = await http.post(url, headers: _getHeaders(), body: json.encode({
        'product_id': productId, 'rating': rating, 'comment': comment
      }));
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) { return false; }
  }

  // --- ORDERS ---
  static Future<List<OrderModel>> fetchMyOrders() async {
    final url = Uri.parse('${Constants.baseUrl}/orders');
    try {
      final response = await http.get(url, headers: _getHeaders());
      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final List<dynamic> data = body is Map ? (body['data'] ?? []) : body;
        return data.map((json) => OrderModel.fromJson(json)).toList();
      }
    } catch (e) { print(e); }
    return [];
  }

  static Future<bool> createOrder(Map<String, dynamic> orderData) async {
    final url = Uri.parse('${Constants.baseUrl}/orders');
    try {
      final response = await http.post(url, headers: _getHeaders(), body: json.encode(orderData));
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) { return false; }
  }

  static Future<void> logout() async { _token = null; }
}
import 'dart:convert';

class ReviewModel {
  final String id;
  final String userName;
  final double rating;
  final String comment;
  final DateTime date;

  ReviewModel({required this.id, required this.userName, required this.rating, required this.comment, required this.date});

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'].toString(),
      userName: json['user'] != null ? json['user']['name'] : (json['user_name'] ?? 'Anonymous'),
      rating: double.tryParse(json['rating'].toString()) ?? 0.0,
      comment: json['comment'] ?? '',
      date: json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now(),
    );
  }
}
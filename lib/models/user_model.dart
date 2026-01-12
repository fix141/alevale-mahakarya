class UserModel {
  final int id;
  final String name;
  final String email;
  final String address;
  final String? profilePhoto;
  final String token;

  UserModel({required this.id, required this.name, required this.email, required this.address, this.profilePhoto, required this.token});

  factory UserModel.fromJson(Map<String, dynamic> json, {String token = ""}) {
    return UserModel(
      id: json['id'],
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      address: json['address'] ?? "",
      profilePhoto: json['profile_photo'],
      token: token,
    );
  }
}
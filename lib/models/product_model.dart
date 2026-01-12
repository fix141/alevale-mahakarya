import '../utils/constants.dart';

class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String image;
  final String category;

  Product({
    required this.id, 
    required this.name, 
    required this.description, 
    required this.price, 
    required this.image, 
    required this.category
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    String rawImage = json['image'] ?? '';
    String finalImageUrl = '';

    if (rawImage.isEmpty) {
      finalImageUrl = '';
    } else if (rawImage.startsWith('http')) {
      // Kasus 1: URL sudah lengkap (http://...)
      finalImageUrl = rawImage;
    } else {
      // Kasus 2: Path relatif. Kita bersihkan dulu dari prefix yang sering bikin dobel.
      String path = rawImage;
      
      // Hapus 'public/' jika ada (sering muncul kalau salah simpan di Laravel)
      if (path.startsWith('public/')) path = path.replaceFirst('public/', '');
      
      // Hapus 'storage/' jika ada (biar kita tambah manual secara konsisten)
      if (path.startsWith('storage/')) path = path.replaceFirst('storage/', '');
      
      // Hapus slash di awal jika ada
      if (path.startsWith('/')) path = path.substring(1);

      // Gabungkan secara bersih: HOST + /storage/ + PATH
      finalImageUrl = "${Constants.host}/storage/$path";
    }

    // DEBUG: Copy log ini di terminal VS Code untuk cek URL yang dihasilkan
    print("DEBUG IMAGE URL [ID ${json['id']}]: $finalImageUrl");

    return Product(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      image: finalImageUrl,
      category: json['category'] != null 
          ? (json['category'] is Map ? json['category']['name'] : json['category'].toString())
          : 'Uncategorized',
    );
  }
}
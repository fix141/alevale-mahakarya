class OrderItem {
  final String id;
  final String productId;
  final String title;
  final int quantity;
  final double price;

  OrderItem({required this.id, required this.productId, required this.title, required this.quantity, required this.price});

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'].toString(),
      productId: (json['product_id'] ?? json['product']['id']).toString(),
      title: json['product'] != null ? json['product']['name'] : 'Produk',
      quantity: int.tryParse(json['quantity'].toString()) ?? 1,
      price: double.tryParse(json['price'].toString()) ?? 0.0,
    );
  }
}

class OrderModel {
  final int id;
  final String? orderNumber;
  final String status;
  final double amount;
  final DateTime dateTime;
  final String? shippingAddress;
  final List<OrderItem> products;

  OrderModel({
    required this.id,
    this.orderNumber,
    required this.status,
    required this.amount,
    required this.dateTime,
    this.shippingAddress,
    this.products = const [],
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    var list = json['items'] as List? ?? [];
    List<OrderItem> productsList = list.map((i) => OrderItem.fromJson(i)).toList();

    return OrderModel(
      id: json['id'],
      orderNumber: json['order_number'],
      status: json['status'] ?? 'menunggu',
      amount: double.tryParse((json['total_price'] ?? 0).toString()) ?? 0.0,
      dateTime: json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now(),
      shippingAddress: json['address'] ?? json['shipping_address'],
      products: productsList,
    );
  }
}
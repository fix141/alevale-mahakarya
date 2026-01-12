import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/product_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/review_provider.dart';
import '../../utils/app_colors.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => Provider.of<ReviewProvider>(context, listen: false).fetchReviews(widget.product.id));
  }

  @override
  Widget build(BuildContext context) {
    final formatCurrency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0, foregroundColor: Colors.black),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    height: size.height * 0.35, width: double.infinity, padding: const EdgeInsets.all(20), color: Colors.white,
                    child: Image.network(widget.product.image, fit: BoxFit.contain, errorBuilder: (c, e, s) => const Icon(Icons.broken_image, size: 100)),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.product.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(formatCurrency.format(widget.product.price), style: const TextStyle(fontSize: 18, color: AppColors.primary, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        const Text("Deskripsi", style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(widget.product.description, textAlign: TextAlign.justify),
                        const SizedBox(height: 24),
                        const Divider(),
                        const Text("Ulasan Produk", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 10),
                        Consumer<ReviewProvider>(
                          builder: (ctx, reviewProv, _) {
                            if (reviewProv.isLoading) return const Center(child: CircularProgressIndicator());
                            final reviews = reviewProv.reviews;
                            if (reviews.isEmpty) return const Text("Belum ada ulasan.", style: TextStyle(color: Colors.grey));
                            return ListView.separated(
                              shrinkWrap: true, 
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: reviews.length,
                              separatorBuilder: (c,i) => const Divider(),
                              itemBuilder: (ctx, i) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(reviews[i].userName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                subtitle: Text(reviews[i].comment, style: const TextStyle(fontSize: 13)),
                                trailing: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.star, size: 14, color: Colors.amber), Text(reviews[i].rating.toString())]),
                              ),
                            );
                          },
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Provider.of<CartProvider>(context, listen: false).addItem(widget.product);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Berhasil ditambahkan ke keranjang")));
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                child: const Text("TAMBAHKAN KE KERANJANG", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/product_provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/product_card.dart';
import '../cart/cart_screen.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => Provider.of<ProductProvider>(context, listen: false).fetchProducts());
  }

  @override
  Widget build(BuildContext context) {
    final products = Provider.of<ProductProvider>(context).products;

    final List<Map<String, String>> testimonials = [
      {"name": "Budi Santoso", "review": "Barang bagus, pengiriman cepat!", "initial": "B"},
      {"name": "Siti Aminah", "review": "Kualitas anyaman rotannya rapi banget.", "initial": "S"},
      {"name": "Rahmat Hidayat", "review": "Packing aman, barang sesuai ekspektasi.", "initial": "R"},
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Alevale", style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textDark)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart, color: AppColors.primary),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen())),
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Image.network('https://images.unsplash.com/photo-1618220179428-22790b461013?auto=format&fit=crop&q=80', height: 250, width: double.infinity, fit: BoxFit.cover),
                Container(height: 250, width: double.infinity, color: Colors.black.withOpacity(0.3),
                  child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text("Keanggunan dalam\nSetiap Detail", textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, fontFamily: 'Serif')),
                      SizedBox(height: 10),
                      Text("Keindahan Abadi dalam Setiap Kreasi", style: TextStyle(color: Colors.white70)),
                  ]),
                ),
              ],
            ),
            const SizedBox(height: 30),
            const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text("Produk Unggulan", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
            const SizedBox(height: 10),
            SizedBox(height: 260, child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16), scrollDirection: Axis.horizontal,
                itemCount: products.length > 5 ? 5 : products.length,
                itemBuilder: (ctx, i) {
                  final p = products[i];
                  return Container(width: 160, margin: const EdgeInsets.only(right: 12, bottom: 10),
                    child: ProductCard(product: p, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p)))),
                  );
                },
              ),
            ),
            const SizedBox(height: 30),
            Container(color: const Color(0xFFF9F9F9), padding: const EdgeInsets.symmetric(vertical: 30), width: double.infinity,
              child: Column(children: [
                  const Text("Apa Kata Pelanggan", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'Serif')),
                  const SizedBox(height: 20),
                  SizedBox(height: 160, child: ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 16), scrollDirection: Axis.horizontal, itemCount: testimonials.length,
                      itemBuilder: (ctx, i) {
                        final t = testimonials[i];
                        return Container(width: 280, margin: const EdgeInsets.only(right: 16),
                          child: Card(elevation: 2, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: Padding(padding: const EdgeInsets.all(16.0), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                  CircleAvatar(backgroundColor: AppColors.primary, child: Text(t['initial']!, style: const TextStyle(color: Colors.white))),
                                  const SizedBox(height: 10),
                                  Text(t['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  Text('"${t['review']}"', textAlign: TextAlign.center, style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.grey, fontSize: 12)),
                            ])),
                          ),
                        );
                      },
                    ),
                  ),
              ]),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}
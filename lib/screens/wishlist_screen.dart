import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/product_card.dart';
import 'home/product_detail_screen.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).currentUser;
    final wishlistProvider = Provider.of<WishlistProvider>(context);
    final userItems = user != null ? wishlistProvider.getItems(user.id.toString()) : [];

    return Scaffold(
      appBar: AppBar(title: const Text("Wishlist Saya"), backgroundColor: Colors.white, elevation: 0),
      body: userItems.isEmpty ? const Center(child: Text("Belum ada produk favorit")) : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: 0.7),
              itemCount: userItems.length,
              itemBuilder: (ctx, index) => ProductCard(product: userItems[index], onTap: () => Navigator.push(context, MaterialPageRoute(builder: (ctx) => ProductDetailScreen(product: userItems[index])))),
            ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../utils/app_colors.dart';
import '../providers/wishlist_provider.dart';
import '../providers/auth_provider.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const ProductCard({super.key, required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final formatCurrency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final user = Provider.of<AuthProvider>(context).currentUser;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05), 
              blurRadius: 10, 
              offset: const Offset(0, 4)
            )
          ],
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.white, 
                      borderRadius: BorderRadius.vertical(top: Radius.circular(12))
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                      child: Image.network(
                        product.image, 
                        fit: BoxFit.cover, // Diubah ke cover agar card penuh dan cantik
                        errorBuilder: (ctx, err, stack) {
                          print("Error loading image: ${product.image}"); // Debug di terminal
                          return Container(
                            color: Colors.grey[200],
                            child: const Icon(Icons.broken_image, color: Colors.grey, size: 40),
                          );
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                  : null,
                              strokeWidth: 2,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name, 
                        maxLines: 1, 
                        overflow: TextOverflow.ellipsis, 
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textDark)
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatCurrency.format(product.price), 
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primary)
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Positioned(
              top: 5, 
              right: 5,
              child: Consumer<WishlistProvider>(
                builder: (ctx, wishlist, _) {
                  if (user == null) return const SizedBox();
                  final isWishlisted = wishlist.isWishlisted(user.id.toString(), product.id);
                  return CircleAvatar(
                    backgroundColor: Colors.white.withOpacity(0.9), 
                    radius: 18,
                    child: IconButton(
                      iconSize: 18,
                      icon: Icon(
                        isWishlisted ? Icons.favorite : Icons.favorite_border, 
                        color: isWishlisted ? Colors.red : Colors.grey
                      ),
                      onPressed: () => wishlist.toggleWishlist(user.id.toString(), product),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
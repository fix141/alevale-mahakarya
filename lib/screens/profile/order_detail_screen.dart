import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/order_model.dart';
import '../../providers/review_provider.dart';
import '../../utils/app_colors.dart';
import 'tracking_screen.dart';
import 'payment_screen.dart';

class OrderDetailScreen extends StatelessWidget {
  final OrderModel order;
  const OrderDetailScreen({super.key, required this.order});

  void _showReviewDialog(BuildContext context, String productId, String productTitle) {
    final commentController = TextEditingController();
    double selectedRating = 5.0;
    bool isSubmitting = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return AlertDialog(
            title: Text("Ulas $productTitle"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Beri Rating:"),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return IconButton(
                      icon: Icon(index < selectedRating ? Icons.star : Icons.star_border, color: Colors.amber),
                      onPressed: () => setModalState(() => selectedRating = index + 1.0),
                    );
                  }),
                ),
                TextField(
                  controller: commentController,
                  decoration: const InputDecoration(hintText: "Tulis ulasan Anda...", border: OutlineInputBorder()),
                  maxLines: 3,
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
              ElevatedButton(
                onPressed: isSubmitting ? null : () async {
                  if (commentController.text.isEmpty) return;
                  setModalState(() => isSubmitting = true);
                  bool success = await Provider.of<ReviewProvider>(context, listen: false).addReview(productId, selectedRating, commentController.text);
                  if (success) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Ulasan terkirim!")));
                  }
                  setModalState(() => isSubmitting = false);
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                child: isSubmitting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white)) : const Text("Kirim", style: TextStyle(color: Colors.white)),
              )
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final formatCurrency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(title: const Text("Detail Pesanan"), backgroundColor: Colors.white, elevation: 0, foregroundColor: Colors.black),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity, padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Column(children: [
                  const Text("Status Pesanan", style: TextStyle(color: Colors.grey)),
                  Text(order.status.toUpperCase(), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 18))
              ]),
            ),
            const SizedBox(height: 20),
            const Text("Alamat Pengiriman", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text(order.shippingAddress ?? "-"),
            const Divider(height: 30),
            const Text("Daftar Produk", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            ListView.builder(
              shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: order.products.length,
              itemBuilder: (ctx, i) {
                final item = order.products[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: Column(children: [
                      Row(children: [
                          Container(width: 50, height: 50, color: Colors.grey[200], child: const Icon(Icons.shopping_bag, color: Colors.grey)),
                          const SizedBox(width: 12),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                              Text("${item.quantity} x ${formatCurrency.format(item.price)}", style: const TextStyle(color: Colors.grey))
                          ])),
                      ]),
                      // TOMBOL REVIEW HANYA JIKA STATUS SELESAI
                      if (order.status.toLowerCase() == 'selesai')
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () => _showReviewDialog(context, item.productId, item.title),
                            icon: const Icon(Icons.rate_review, size: 16, color: Colors.amber),
                            label: const Text("Beri Ulasan", style: TextStyle(color: Colors.amber)),
                          ),
                        )
                  ]),
                );
              }
            ),
            const Divider(height: 30),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text("Total Bayar", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(formatCurrency.format(order.amount), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary))
            ]),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
        child: Row(children: [
            if (order.status.toLowerCase() == 'menunggu') 
              Expanded(child: Padding(padding: const EdgeInsets.only(right: 12), child: ElevatedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PaymentScreen(order: order))), style: ElevatedButton.styleFrom(backgroundColor: Colors.green[700], padding: const EdgeInsets.symmetric(vertical: 15)), child: const Text("Bayar", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))))),
            Expanded(child: ElevatedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TrackingScreen(orderId: order.id.toString(), currentStatus: order.status))), style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 15)), child: const Text("Lacak", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))),
        ]),
      ),
    );
  }
}
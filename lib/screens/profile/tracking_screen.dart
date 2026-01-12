import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

class TrackingScreen extends StatelessWidget {
  final String orderId;
  final String currentStatus;

  const TrackingScreen({super.key, required this.orderId, required this.currentStatus});

  @override
  Widget build(BuildContext context) {
    final status = currentStatus.toLowerCase();
    
    return Scaffold(
      appBar: AppBar(title: const Text("Lacak Pengiriman"), backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0),
      body: SingleChildScrollView(padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.05), borderRadius: BorderRadius.circular(15)),
              child: Row(children: [
                  const Icon(Icons.local_shipping, size: 40, color: AppColors.primary),
                  const SizedBox(width: 15),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text("No. Resi: JP${orderId.padLeft(8, '0')}ID", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text("Status: ${currentStatus.toUpperCase()}", style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                  ])
              ]),
            ),
            const SizedBox(height: 30),
            _buildStep("Pesanan Dibuat", "Menunggu pembayaran", true),
            _buildStep("Pembayaran Dikonfirmasi", "Penjual menyiapkan barang", status != 'menunggu'),
            _buildStep("Dalam Pengiriman", "Paket diserahkan ke kurir", status == 'dikirim' || status == 'selesai'),
            _buildStep("Pesanan Selesai", "Paket telah diterima", status == 'selesai', isLast: true),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(String title, String desc, bool isDone, {bool isLast = false}) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Column(children: [
            Container(width: 20, height: 20, decoration: BoxDecoration(color: isDone ? AppColors.primary : Colors.white, shape: BoxShape.circle, border: Border.all(color: isDone ? AppColors.primary : Colors.grey[300]!, width: 2)),
              child: isDone ? const Icon(Icons.check, size: 12, color: Colors.white) : null,
            ),
            if (!isLast) Container(width: 2, height: 60, color: isDone ? AppColors.primary : Colors.grey[300]),
        ]),
        const SizedBox(width: 15),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: isDone ? Colors.black : Colors.grey)),
              Text(desc, style: TextStyle(fontSize: 12, color: isDone ? Colors.black54 : Colors.grey[400])),
              const SizedBox(height: 20),
        ])),
    ]);
  }
}
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../models/order_model.dart';
import '../../utils/app_colors.dart';
import '../../services/api_service.dart';

class PaymentScreen extends StatefulWidget {
  final OrderModel order;
  const PaymentScreen({super.key, required this.order});
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) setState(() => _imageFile = File(pickedFile.path));
  }

  void _handleUpload() async {
    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Pilih bukti transfer terlebih dahulu")));
      return;
    }
    setState(() => _isUploading = true);
    // Kirim ID order mentah
    bool success = await ApiService.uploadPaymentProof(widget.order.id, _imageFile!.path);
    setState(() => _isUploading = false);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Berhasil Upload! Menunggu konfirmasi pen jual.")));
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Gagal mengunggah bukti. Cek koneksi Anda.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatCurrency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(title: const Text("Pembayaran"), backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24), 
        child: Column(children: [
          const Icon(Icons.account_balance_wallet, size: 50, color: AppColors.primary),
          const SizedBox(height: 10),
          Text("Order ID: #${widget.order.orderNumber ?? widget.order.id}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Text(formatCurrency.format(widget.order.amount), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.primary)),
          const SizedBox(height: 30),
          Container(
            width: double.infinity, padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10)),
            child: const Column(children: [
              Text("Silakan transfer ke rekening:", style: TextStyle(color: Colors.grey)),
              SizedBox(height: 10),
              Text("BCA: 1234567890", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              Text("a.n. Alevale Mahakarya", style: TextStyle(fontSize: 14)),
            ]),
          ),
          const SizedBox(height: 30),
          const Align(alignment: Alignment.centerLeft, child: Text("Upload Bukti Transfer", style: TextStyle(fontWeight: FontWeight.bold))),
          const SizedBox(height: 10),
          InkWell(
            onTap: _pickImage, 
            child: Container(
              padding: const EdgeInsets.all(16), 
              decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)), 
              child: Row(children: [
                Container(padding: const EdgeInsets.all(8), color: Colors.grey[700], child: const Text("Pilih File", style: TextStyle(color: Colors.white, fontSize: 12))),
                const SizedBox(width: 10),
                Expanded(child: Text(_imageFile != null ? _imageFile!.path.split('/').last : "Belum ada file", overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12))),
              ])
            )
          ),
          if (_imageFile != null) 
            Container(
              margin: const EdgeInsets.only(top: 20), 
              height: size.height * 0.25, 
              width: double.infinity,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(_imageFile!, fit: BoxFit.contain)
              ),
            ),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity, 
            child: ElevatedButton(
              onPressed: _isUploading ? null : _handleUpload, 
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4E342E), padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))), 
              child: _isUploading 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                : const Text("KONFIRMASI PEMBAYARAN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))
            )
          )
        ])
      ),
    );
  }
}
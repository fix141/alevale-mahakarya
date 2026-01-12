import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

class SupportInfoScreen extends StatelessWidget {
  final String title;
  final String type;

  const SupportInfoScreen({super.key, required this.title, required this.type});

  String _getContent() {
    switch (type) {
      case 'about': return "Alevale Mahakarya adalah brand fashion lokal modern dengan sentuhan kearifan lokal.";
      case 'faq': return "Q: Cara pesan?\nA: Masuk Katalog, Add to Cart, Checkout.\n\nQ: Berapa lama?\nA: 2-4 hari kerja.";
      case 'privacy': return "Data Anda aman bersama kami. Kami menggunakan data hanya untuk proses transaksi.";
      default: return "Informasi sedang diperbarui.";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), backgroundColor: Colors.white, elevation: 0, foregroundColor: Colors.black),
      body: Padding(padding: const EdgeInsets.all(20),
        child: Text(_getContent(), style: const TextStyle(fontSize: 16, height: 1.5)),
      ),
    );
  }
}
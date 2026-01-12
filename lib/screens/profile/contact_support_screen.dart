import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactSupportScreen extends StatelessWidget {
  const ContactSupportScreen({super.key});

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Hubungi CS", style: TextStyle(color: AppColors.textDark)), backgroundColor: Colors.white, elevation: 0, foregroundColor: Colors.black),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.support_agent, size: 100, color: AppColors.primary),
            const SizedBox(height: 20),
            const Text("Butuh Bantuan?", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text("Tim support kami siap membantu anda 24/7.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 30),
            ListTile(
              leading: const Icon(Icons.email, color: AppColors.primary), title: const Text("Email Support"), subtitle: const Text("support@alevale.com"),
              onTap: () => _launchUrl("mailto:support@alevale.com"),
            ),
            ListTile(
              leading: const Icon(Icons.phone, color: AppColors.primary), title: const Text("WhatsApp"), subtitle: const Text("+62 812-3456-7890"),
              onTap: () => _launchUrl("https://wa.me/6281234567890"),
            ),
          ],
        ),
      ),
    );
  }
}
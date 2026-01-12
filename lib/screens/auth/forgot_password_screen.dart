import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/custom_text_field.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();

  void _handleSubmit() async {
    if (_emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Masukkan email Anda"))
      );
      return;
    }

    // Panggil Provider
    final success = await Provider.of<AuthProvider>(context, listen: false)
        .forgotPassword(_emailController.text);

    if (!mounted) return;

    if (success) {
      // Tampilkan dialog sukses
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("Berhasil"),
          content: const Text(
            "Instruksi reset password telah dikirim ke email. Silakan cek inbox Mailtrap Anda."
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context); // Balik ke Login
              }, 
              child: const Text("OKE")
            )
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Email tidak ditemukan atau terjadi kesalahan server."))
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = Provider.of<AuthProvider>(context).isLoading;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent, 
        elevation: 0, 
        foregroundColor: AppColors.textDark
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: size.height * 0.05),
              const Text(
                "Lupa Password?", 
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textDark)
              ),
              const SizedBox(height: 10),
              const Text(
                "Kami akan mengirimkan link pemulihan ke email yang terdaftar di Alevale.", 
                style: TextStyle(color: Colors.grey)
              ),
              const SizedBox(height: 40),
              CustomTextField(
                label: "Email Terdaftar", 
                hint: "masukkan email...", 
                controller: _emailController
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary, 
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))
                  ),
                  child: isLoading 
                    ? const SizedBox(
                        width: 20, 
                        height: 20, 
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                      ) 
                    : const Text("KIRIM LINK PEMULIHAN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
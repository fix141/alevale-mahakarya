import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/custom_text_field.dart';
import '../../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _addressController = TextEditingController();
  bool _isObscure = true;

  void _handleRegister() async {
    if (_nameController.text.isEmpty || _emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Mohon lengkapi data")));
      return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Password tidak sama")));
      return;
    }
    final success = await Provider.of<AuthProvider>(context, listen: false).register(_nameController.text, _emailController.text, _passwordController.text, _addressController.text);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Registrasi Berhasil! Silakan Login.")));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Registrasi Gagal.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = Provider.of<AuthProvider>(context).isLoading;
    return Scaffold(appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0), backgroundColor: AppColors.background,
      body: SingleChildScrollView(padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10),
        child: Column(children: [
            const Text("Create Account", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            CustomTextField(label: "Nama", controller: _nameController),
            const SizedBox(height: 16),
            CustomTextField(label: "Email", controller: _emailController),
            const SizedBox(height: 16),
            CustomTextField(label: "Password", controller: _passwordController, isPassword: true, isObscure: _isObscure, onToggleVisibility: () => setState(() => _isObscure = !_isObscure)),
            const SizedBox(height: 16),
            CustomTextField(label: "Konfirmasi", controller: _confirmPasswordController, isPassword: true, isObscure: _isObscure, onToggleVisibility: () => setState(() => _isObscure = !_isObscure)),
            const SizedBox(height: 16),
            CustomTextField(label: "Alamat", controller: _addressController, maxLines: 2),
            const SizedBox(height: 30),
            SizedBox(width: double.infinity, child: ElevatedButton(onPressed: isLoading ? null : _handleRegister, style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 16)), child: isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("Register", style: TextStyle(color: Colors.white)))),
        ]),
      ),
    );
  }
}
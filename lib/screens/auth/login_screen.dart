import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/custom_text_field.dart';
import '../../providers/auth_provider.dart';
import '../main_nav_screen.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isObscure = true;

  void _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Mohon isi Email dan Password")));
      return;
    }
    final success = await Provider.of<AuthProvider>(context, listen: false).login(email, password);
    if (success) {
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MainNavScreen()));
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Login Gagal. Cek kredensial Anda.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = Provider.of<AuthProvider>(context).isLoading;
    return Scaffold(backgroundColor: AppColors.background,
      body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24),
          child: Column(children: [
              const Text("ALEVALE", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.textDark)),
              const SizedBox(height: 40),
              CustomTextField(label: "Email", hint: "email@contoh.com", controller: _emailController),
              const SizedBox(height: 16),
              CustomTextField(label: "Password", hint: "******", controller: _passwordController, isPassword: true, isObscure: _isObscure, onToggleVisibility: () => setState(() => _isObscure = !_isObscure)),
              Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordScreen())), child: const Text("Lupa Password?"))),
              const SizedBox(height: 10),
              SizedBox(width: double.infinity, child: ElevatedButton(onPressed: isLoading ? null : _handleLogin, style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 16)), child: isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("Login", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))),
              const SizedBox(height: 16),
              TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (ctx) => const RegisterScreen())), child: const Text("Belum punya akun? Daftar disini")),
          ]),
        ),
      ),
    );
  }
}
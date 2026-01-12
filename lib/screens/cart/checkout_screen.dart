import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/custom_text_field.dart';
import '../main_nav_screen.dart';
import '../auth/login_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool _isLoading = false;
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  String _paymentMethod = "Transfer Bank"; 

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
      if (user != null) {
        _nameController.text = user.name;
        _addressController.text = user.address;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final user = Provider.of<AuthProvider>(context).currentUser;
    final formatCurrency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    if (user == null) {
      return Scaffold(body: Center(child: ElevatedButton(onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen())), child: const Text("Login Kembali"))));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Checkout", style: TextStyle(color: AppColors.textDark)), backgroundColor: Colors.white, elevation: 0, foregroundColor: Colors.black),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Pengiriman", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            CustomTextField(label: "Nama Penerima", hint: "Nama", controller: _nameController),
            const SizedBox(height: 10),
            CustomTextField(label: "Alamat", hint: "Alamat", controller: _addressController, maxLines: 3),
            const SizedBox(height: 25),
            const Text("Pembayaran", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            DropdownButton<String>(
              isExpanded: true, value: _paymentMethod,
              items: ["Transfer Bank", "COD", "E-Wallet"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => _paymentMethod = val!),
            ),
            const SizedBox(height: 25),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text("Total Tagihan", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text(formatCurrency.format(cart.totalAmount), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
            ]),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : () async {
                  if(_nameController.text.isEmpty || _addressController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lengkapi Nama dan Alamat")));
                      return;
                  }
                  setState(() => _isLoading = true);
                  
                  Map<String, dynamic> orderData = {
                    'total_price': cart.totalAmount,
                    'address': _addressController.text,
                    'payment_method': _paymentMethod,
                    'items': cart.items.values.where((e) => e.isSelected).map((item) => {
                      'product_id': item.product.id,
                      'quantity': item.quantity,
                      'price': item.product.price,
                    }).toList(),
                  };

                  final success = await Provider.of<OrderProvider>(context, listen: false).createOrder(orderData);
                  setState(() => _isLoading = false);

                  if (success) {
                    cart.clear();
                    if (!mounted) return;
                    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => const MainNavScreen()), (route) => false);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Pesanan Berhasil Dibuat!")));
                  } else {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Gagal membuat pesanan.")));
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 16)),
                child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("Bayar Sekarang", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }
}
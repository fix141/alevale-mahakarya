import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_colors.dart';
import '../auth/login_screen.dart';
import 'edit_profile_screen.dart';
import 'order_status_screen.dart';
import 'contact_support_screen.dart';
import 'support_info_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).currentUser;
    if (user == null) return const Scaffold();

    return Scaffold(
      body: SingleChildScrollView(padding: const EdgeInsets.all(20),
        child: Column(children: [
            const SizedBox(height: 40),
            const CircleAvatar(radius: 50, backgroundColor: Colors.grey, child: Icon(Icons.person, size: 50, color: Colors.white)),
            const SizedBox(height: 10),
            Text(user.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(user.email, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 30),
            _buildItem(context, "Edit Profil", Icons.edit, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen()))),
            const Divider(),
            _buildItem(context, "Riwayat Pesanan", Icons.shopping_bag, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderStatusScreen()))),
            const Divider(),
            Theme(data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(leading: const Icon(Icons.help_outline, color: AppColors.primary), title: const Text("Dukungan & Info"),
                children: [
                  _buildSubMenu(context, "Hubungi CS", () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ContactSupportScreen()))),
                  _buildSubMenu(context, "Tentang Kami", () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SupportInfoScreen(title: "Tentang Kami", type: "about")))),
                  _buildSubMenu(context, "FAQ", () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SupportInfoScreen(title: "FAQ", type: "faq")))),
                  _buildSubMenu(context, "Kebijakan Privasi", () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SupportInfoScreen(title: "Kebijakan Privasi", type: "privacy")))),
                ],
              ),
            ),
            const Divider(),
            ListTile(leading: const Icon(Icons.logout, color: Colors.red), title: const Text("Keluar", style: TextStyle(color: Colors.red)),
              onTap: () { Provider.of<AuthProvider>(context, listen: false).logout(); Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false); },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItem(BuildContext context, String title, IconData icon, VoidCallback onTap) {
    return ListTile(leading: Icon(icon, color: AppColors.primary), title: Text(title), trailing: const Icon(Icons.arrow_forward_ios, size: 16), onTap: onTap);
  }

  Widget _buildSubMenu(BuildContext context, String title, VoidCallback onTap) {
    return ListTile(contentPadding: const EdgeInsets.only(left: 50), title: Text(title, style: const TextStyle(fontSize: 14)), onTap: onTap);
  }
}
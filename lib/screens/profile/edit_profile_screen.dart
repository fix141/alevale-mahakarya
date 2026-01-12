import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/custom_text_field.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _passController = TextEditingController();
  final _confirmPassController = TextEditingController();
  File? _imageFile;
  bool _isObscure = true;

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (user != null) {
      _nameController.text = user.name;
      _emailController.text = user.email;
      _addressController.text = user.address;
    }
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _imageFile = File(picked.path));
  }

  void _saveProfile() async {
    if (_passController.text.isNotEmpty && _passController.text != _confirmPassController.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Password tidak cocok!")));
      return;
    }

    final success = await Provider.of<AuthProvider>(context, listen: false).updateUserInfo(
      name: _nameController.text,
      email: _emailController.text,
      address: _addressController.text,
      password: _passController.text.isEmpty ? null : _passController.text,
      imagePath: _imageFile?.path,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Profil Berhasil Diupdate!")));
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Gagal update profil. Cek data Anda.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = Provider.of<AuthProvider>(context).isLoading;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(title: const Text("Edit Profil"), backgroundColor: Colors.white, elevation: 0, foregroundColor: Colors.black),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            SizedBox(height: size.height * 0.03),
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: size.width * 0.15,
                    backgroundColor: Colors.grey[200],
                    backgroundImage: _imageFile != null ? FileImage(_imageFile!) : null,
                    child: _imageFile == null ? Icon(Icons.person, size: size.width * 0.15, color: Colors.grey) : null,
                  ),
                  Positioned(bottom: 0, right: 0, child: InkWell(onTap: _pickImage, child: CircleAvatar(radius: size.width * 0.045, backgroundColor: AppColors.primary, child: const Icon(Icons.camera_alt, size: 18, color: Colors.white))))
                ],
              ),
            ),
            const SizedBox(height: 30),
            CustomTextField(label: "Nama Lengkap", controller: _nameController),
            const SizedBox(height: 15),
            CustomTextField(label: "Email", controller: _emailController),
            const SizedBox(height: 15),
            CustomTextField(label: "Alamat Pengiriman Default", controller: _addressController, maxLines: 3),
            const SizedBox(height: 30),
            const Align(alignment: Alignment.centerLeft, child: Text("GANTI PASSWORD (OPSIONAL)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
            const Divider(),
            CustomTextField(label: "Password Baru", controller: _passController, isPassword: true, isObscure: _isObscure, onToggleVisibility: () => setState(() => _isObscure = !_isObscure)),
            const SizedBox(height: 15),
            CustomTextField(label: "Konfirmasi Password", controller: _confirmPassController, isPassword: true, isObscure: _isObscure, onToggleVisibility: () => setState(() => _isObscure = !_isObscure)),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _saveProfile,
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                child: isLoading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white)) : const Text("SIMPAN PERUBAHAN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
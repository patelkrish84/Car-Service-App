import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import '../provider/provider_dashboard_screen.dart';
import 'login_screen.dart';
import '../../constants/app_colors.dart';

class RegisterProviderScreen extends StatefulWidget {
  const RegisterProviderScreen({super.key});

  @override
  State<RegisterProviderScreen> createState() => _RegisterProviderScreenState();
}

class _RegisterProviderScreenState extends State<RegisterProviderScreen> {
  final _shopNameCtrl = TextEditingController();
  final _ownerNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  bool _obscurePass = true;
  bool _isLoading = false;
  String? _imageB64;
  File? _selectedImage;

  String? _shopNameErr,
      _ownerNameErr,
      _phoneErr,
      _emailErr,
      _passErr,
      _addressErr,
      _descErr,
      _imageErr,
      _globalErr;

  @override
  void dispose() {
    _shopNameCtrl.dispose();
    _ownerNameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _addressCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
    );
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _selectedImage = File(picked.path);
        _imageB64 = base64Encode(bytes);
        _imageErr = null;
      });
    }
  }

  bool _validate() {
    bool isValid = true;
    setState(() {
      _shopNameErr = _shopNameCtrl.text.isEmpty ? 'Required' : null;
      _ownerNameErr = _ownerNameCtrl.text.isEmpty
          ? 'Required'
          : (RegExp(r'[0-9]').hasMatch(_ownerNameCtrl.text)
                ? 'No numbers'
                : null);
      _emailErr = _emailCtrl.text.isEmpty ? 'Required' : null;
      _phoneErr = _phoneCtrl.text.length != 10 ? '10 digits required' : null;
      _passErr = _passwordCtrl.text.length < 6 ? 'Min 6 chars' : null;
      _imageErr = _imageB64 == null ? 'Photo required' : null;
    });
    if (_shopNameErr != null ||
        _ownerNameErr != null ||
        _emailErr != null ||
        _phoneErr != null ||
        _passErr != null ||
        _imageErr != null) {
      isValid = false;
    }
    return isValid;
  }

  Future<void> _handleRegister() async {
    if (!_validate()) return;
    setState(() {
      _isLoading = true;
      _globalErr = null;
    });

    try {
      final email = _emailCtrl.text.trim().toLowerCase();
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: _passwordCtrl.text,
      );

      await FirebaseFirestore.instance
          .collection('providers')
          .doc(cred.user!.uid)
          .set({
            'uid': cred.user!.uid,
            'shop_name': _shopNameCtrl.text.trim(),
            'owner_name': _ownerNameCtrl.text.trim(),
            'email': email,
            'phone': _phoneCtrl.text.trim(),
            'address': _addressCtrl.text.trim(),
            'description': _descCtrl.text.trim(),
            'shop_image': _imageB64 ?? '',
            'owner_image': '',
            'role': 'provider',
            'is_active': true,
            'rating': 4.8,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });

      await FirebaseFirestore.instance
          .collection('users')
          .doc(cred.user!.uid)
          .set({
            'uid': cred.user!.uid,
            'full_name': _ownerNameCtrl.text.trim(),
            'email': email,
            'phone': _phoneCtrl.text.trim(),
            'role': 'provider',
            'profile_image': '',
            'updatedAt': FieldValue.serverTimestamp(),
          });

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const ProviderDashboardScreen()),
          (route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _globalErr = e.message);
    } catch (e) {
      setState(() => _globalErr = 'Error: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6FC),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 34),
        color: Colors.white,
        child: SizedBox(
          height: 54,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _handleRegister,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 0,
            ),
            child: _isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text(
                    'Create Business Profile',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Text(
                      'Register Business',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Text(
                    'Auto Care',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeroBanner(),
                    const SizedBox(height: 24),
                    _buildSectionHeader('IDENTITY', 'Basic Information'),
                    const SizedBox(height: 16),
                    _buildField(
                      'Shop Name',
                      'e.g. Precision Motors',
                      _shopNameCtrl,
                      error: _shopNameErr,
                    ),
                    _buildField(
                      'Owner Name',
                      'Full legal name',
                      _ownerNameCtrl,
                      error: _ownerNameErr,
                    ),
                    _buildField(
                      'Phone Number',
                      '10 digit number',
                      _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      error: _phoneErr,
                      formatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                    ),
                    _buildField(
                      'Owner Email',
                      'alex@example.com',
                      _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      error: _emailErr,
                    ),
                    _buildField(
                      'Password',
                      'Min 6 characters',
                      _passwordCtrl,
                      obscure: _obscurePass,
                      error: _passErr,
                      suffix: IconButton(
                        icon: Icon(
                          _obscurePass
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () =>
                            setState(() => _obscurePass = !_obscurePass),
                      ),
                    ),
                    _buildField(
                      'Business Address',
                      'Street, City, ZIP',
                      _addressCtrl,
                      error: _addressErr,
                    ),
                    _buildField(
                      'Shop Description',
                      'Describe your services...',
                      _descCtrl,
                      maxLines: 3,
                      error: _descErr,
                    ),
                    const SizedBox(height: 24),
                    _buildSectionHeader('VISUALS', 'Upload Shop Image'),
                    const SizedBox(height: 16),
                    _buildImagePicker(),
                    if (_imageErr != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          _imageErr!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    if (_globalErr != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Text(
                          _globalErr!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Already have an account? '),
                        GestureDetector(
                          onTap: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                          ),
                          child: const Text(
                            'Log In',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A3DB5), Color(0xFF1A56DB)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Register Your Business',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Join the elite network of professional auto services.',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          Icon(Icons.storefront, color: Colors.white54, size: 50),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String label, String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
            letterSpacing: 1.5,
          ),
        ),
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildField(
    String label,
    String hint,
    TextEditingController ctrl, {
    bool obscure = false,
    TextInputType keyboardType = TextInputType.text,
    String? error,
    Widget? suffix,
    int maxLines = 1,
    List<TextInputFormatter>? formatters,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textMedium,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF0F4FB),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: error != null ? Colors.red : const Color(0xFFE5E7EB),
            ),
          ),
          child: TextFormField(
            controller: ctrl,
            obscureText: obscure,
            keyboardType: keyboardType,
            maxLines: maxLines,
            inputFormatters: formatters,
            decoration: InputDecoration(
              hintText: hint,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
              suffixIcon: suffix,
            ),
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              error,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        width: double.infinity,
        height: 180,
        decoration: BoxDecoration(
          color: const Color(0xFFEFF2F8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _imageErr != null ? Colors.red : const Color(0xFFD1D5DB),
          ),
        ),
        child: _selectedImage != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.file(_selectedImage!, fit: BoxFit.cover),
              )
            : const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo, size: 40, color: AppColors.primary),
                  Text('Upload Photo'),
                ],
              ),
      ),
    );
  }
}

import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../constants/app_colors.dart';
import '../../services/app_repository.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/profile_avatar.dart';
import '../auth/login_screen.dart';

class ProviderProfileScreen extends StatelessWidget {
  const ProviderProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: AppRepository.instance.streamProviderProfile(uid),
          builder: (context, snapshot) {
            final data = snapshot.data?.data() ?? <String, dynamic>{};
            final ownerName = data['owner_name']?.toString() ?? 'Owner';
            final shopName = data['shop_name']?.toString() ?? 'Workshop';
            final phone = data['phone']?.toString() ?? '';
            final address = data['address']?.toString() ?? '';
            final description = data['description']?.toString() ?? '';
            final shopImage = data['shop_image']?.toString() ?? '';
            final ownerImage = data['owner_image']?.toString() ?? '';

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: Column(
                children: [
                  const BrandLogo(imageSize: 44, textSize: 28),
                  const SizedBox(height: 22),
                  ProfileAvatar(
                    imageBase64: ownerImage,
                    fallbackLabel: ownerName,
                    size: 106,
                    radius: 30,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    ownerName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    shopName,
                    style: const TextStyle(color: AppColors.textGray),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: _buildShopImage(shopImage),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Shop Photo',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                shopName,
                                style: const TextStyle(
                                  color: AppColors.textGray,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _ProviderStatTile(
                          title: 'PHONE',
                          value: phone.isEmpty ? '--' : phone,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ProviderStatTile(
                          title: 'STATUS',
                          value: data['is_active'] == false
                              ? 'Paused'
                              : 'Active',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _ProviderMenuCard(
                    icon: Icons.photo_camera_back_rounded,
                    label: 'Edit Owner Photo, Shop Photo & Profile',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => _EditProviderProfileScreen(
                          shopName: shopName,
                          ownerName: ownerName,
                          phone: phone,
                          address: address,
                          description: description,
                          shopImage: shopImage,
                          ownerImage: ownerImage,
                        ),
                      ),
                    ),
                  ),
                  _ProviderMenuCard(
                    icon: Icons.location_on_rounded,
                    label: address.isEmpty ? 'Add Address' : address,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => _EditProviderProfileScreen(
                          shopName: shopName,
                          ownerName: ownerName,
                          phone: phone,
                          address: address,
                          description: description,
                          shopImage: shopImage,
                          ownerImage: ownerImage,
                        ),
                      ),
                    ),
                  ),
                  _ProviderMenuCard(
                    icon: Icons.description_rounded,
                    label: description.isEmpty
                        ? 'Add Shop Description'
                        : 'Update Shop Description',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => _EditProviderProfileScreen(
                          shopName: shopName,
                          ownerName: ownerName,
                          phone: phone,
                          address: address,
                          description: description,
                          shopImage: shopImage,
                          ownerImage: ownerImage,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                        if (!context.mounted) return;
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                          (route) => false,
                        );
                      },
                      icon: const Icon(
                        Icons.logout_rounded,
                        color: AppColors.error,
                      ),
                      label: const Text(
                        'Logout',
                        style: TextStyle(
                          color: AppColors.error,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFF5C2C2)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildShopImage(String shopImage) {
    if (shopImage.isNotEmpty) {
      return Image.memory(
        base64Decode(shopImage),
        width: 92,
        height: 92,
        fit: BoxFit.cover,
      );
    }
    return Container(
      width: 92,
      height: 92,
      color: AppColors.primaryLight,
      child: const Icon(
        Icons.storefront_rounded,
        color: AppColors.primary,
        size: 36,
      ),
    );
  }
}

class _EditProviderProfileScreen extends StatefulWidget {
  final String shopName;
  final String ownerName;
  final String phone;
  final String address;
  final String description;
  final String shopImage;
  final String ownerImage;

  const _EditProviderProfileScreen({
    required this.shopName,
    required this.ownerName,
    required this.phone,
    required this.address,
    required this.description,
    required this.shopImage,
    required this.ownerImage,
  });

  @override
  State<_EditProviderProfileScreen> createState() =>
      _EditProviderProfileScreenState();
}

class _EditProviderProfileScreenState
    extends State<_EditProviderProfileScreen> {
  late final TextEditingController _shopNameController;
  late final TextEditingController _ownerNameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _descriptionController;
  String? _shopImageBase64;
  String? _ownerImageBase64;
  File? _selectedShopImage;
  File? _selectedOwnerImage;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _shopNameController = TextEditingController(text: widget.shopName);
    _ownerNameController = TextEditingController(text: widget.ownerName);
    _phoneController = TextEditingController(text: widget.phone);
    _addressController = TextEditingController(text: widget.address);
    _descriptionController = TextEditingController(text: widget.description);
    _shopImageBase64 = widget.shopImage;
    _ownerImageBase64 = widget.ownerImage;
  }

  @override
  void dispose() {
    _shopNameController.dispose();
    _ownerNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textDark,
        title: const Text(
          'Edit Workshop',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Owner Photo',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      ProfileAvatar(
                        imageBase64: _ownerImageBase64,
                        imageFile: _selectedOwnerImage,
                        fallbackLabel: _ownerNameController.text,
                        size: 102,
                        radius: 28,
                        showEditBadge: true,
                        onTap: () => _pickImage(isOwner: true),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Shop Photo',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: () => _pickImage(isOwner: false),
                        child: Container(
                          height: 102,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 16,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: _buildShopPreview(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),
            _ProviderField(label: 'Shop Name', controller: _shopNameController),
            const SizedBox(height: 16),
            _ProviderField(
              label: 'Owner Name',
              controller: _ownerNameController,
            ),
            const SizedBox(height: 16),
            _ProviderField(
              label: 'Phone',
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
            ),
            const SizedBox(height: 16),
            _ProviderField(label: 'Address', controller: _addressController),
            const SizedBox(height: 16),
            _ProviderField(
              label: 'Description',
              controller: _descriptionController,
              maxLines: 4,
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _saving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Save Changes',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage({required bool isOwner}) async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 60,
    );
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    setState(() {
      if (isOwner) {
        _selectedOwnerImage = File(picked.path);
        _ownerImageBase64 = base64Encode(bytes);
      } else {
        _selectedShopImage = File(picked.path);
        _shopImageBase64 = base64Encode(bytes);
      }
    });
  }

  Future<void> _save() async {
    if (_shopNameController.text.trim().isEmpty ||
        _ownerNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Shop name and owner name are required.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await AppRepository.instance.saveProviderProfile(
        shopName: _shopNameController.text,
        ownerName: _ownerNameController.text,
        phone: _phoneController.text,
        address: _addressController.text,
        description: _descriptionController.text,
        shopImage: _shopImageBase64,
        ownerImage: _ownerImageBase64,
      );

      if (!mounted) return;
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _buildShopPreview() {
    if (_selectedShopImage != null) {
      return Image.file(_selectedShopImage!, fit: BoxFit.cover);
    }
    if ((_shopImageBase64 ?? '').isNotEmpty) {
      return Image.memory(base64Decode(_shopImageBase64!), fit: BoxFit.cover);
    }
    return const Center(
      child: Icon(Icons.storefront_rounded, color: AppColors.primary, size: 34),
    );
  }
}

class _ProviderStatTile extends StatelessWidget {
  final String title;
  final String value;

  const _ProviderStatTile({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textLight,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProviderMenuCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ProviderMenuCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: AppColors.primary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textLight,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProviderField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;

  const _ProviderField({
    required this.label,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          maxLines: maxLines,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}

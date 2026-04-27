import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../constants/app_colors.dart';
import '../../services/app_repository.dart';
import '../../widgets/profile_avatar.dart';

const List<String> kCategories = [
  'Oil Change',
  'Washing',
  'Repair',
  'Battery',
  'AC Service',
];

const List<String> kVehicleTypes = [
  'Sedan',
  'SUV',
  'Hatchback',
  'Bike',
  'Truck',
];

class AddServiceScreen extends StatefulWidget {
  final String? existingDocId;
  final Map<String, dynamic>? existingData;

  const AddServiceScreen({super.key, this.existingDocId, this.existingData});

  @override
  State<AddServiceScreen> createState() => _AddServiceScreenState();
}

class _AddServiceScreenState extends State<AddServiceScreen> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _durationCtrl = TextEditingController(text: '45');

  String? _selectedCategory;
  String? _selectedVehicleType;
  String? _imageB64;
  bool _isLoading = false;

  bool get _isEditing => widget.existingDocId != null;

  @override
  void initState() {
    super.initState();
    final data = widget.existingData;
    if (data != null) {
      _nameCtrl.text = data['name']?.toString() ?? '';
      _descCtrl.text = data['description']?.toString() ?? '';
      _priceCtrl.text = data['price']?.toString() ?? '';
      _durationCtrl.text = data['duration']?.toString() ?? '45';
      _selectedCategory = data['category']?.toString();
      _selectedVehicleType = data['vehicle_type']?.toString();
      _imageB64 = data['image_base64']?.toString();
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _durationCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 60,
    );
    if (picked == null) {
      return;
    }

    final bytes = await picked.readAsBytes();
    setState(() => _imageB64 = base64Encode(bytes));
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty ||
        _selectedCategory == null ||
        _selectedVehicleType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all required fields.')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
      final price = double.tryParse(_priceCtrl.text.trim()) ?? 0;
      final duration = int.tryParse(_durationCtrl.text.trim()) ?? 45;

      final data = {
        'provider_uid': uid,
        'name': _nameCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'category': _selectedCategory,
        'category_key': AppRepository.normalizeCategory(_selectedCategory),
        'vehicle_type': _selectedVehicleType,
        'price': price,
        'duration': duration,
        'image_base64': _imageB64 ?? '',
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (_isEditing) {
        await FirebaseFirestore.instance
            .collection('provider_services')
            .doc(widget.existingDocId)
            .update(data);
      } else {
        await FirebaseFirestore.instance.collection('provider_services').add({
          ...data,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) {
        return;
      }
      Navigator.pop(context);
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $error')));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textDark,
        title: Text(
          _isEditing ? 'Edit Service' : 'Add Service',
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(
              child: ProfileAvatar(fallbackLabel: 'P', size: 40, radius: 14),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HeroBanner(imageBase64: _imageB64),
            const SizedBox(height: 26),
            const _SectionHeading(
              accentColor: AppColors.primary,
              title: 'Primary Details',
              subtitle: 'Define your service\'s identity and description.',
            ),
            const SizedBox(height: 16),
            _SectionCard(
              child: Column(
                children: [
                  _LabeledField(
                    label: 'Service Name',
                    child: TextField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        hintText: 'e.g. Full Synthetic Oil Change',
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _LabeledField(
                    label: 'Description',
                    child: TextField(
                      controller: _descCtrl,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText:
                            'Provide a detailed breakdown of what this service includes...',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            const _SectionHeading(
              accentColor: Color(0xFF64748B),
              title: 'Classification',
              subtitle: 'Select categories for better searchability.',
            ),
            const SizedBox(height: 16),
            _DropdownCard(
              label: 'CATEGORY',
              value: _selectedCategory,
              hint: 'Select Category',
              items: kCategories,
              onChanged: (value) => setState(() => _selectedCategory = value),
            ),
            const SizedBox(height: 14),
            _DropdownCard(
              label: 'VEHICLE TYPE',
              value: _selectedVehicleType,
              hint: 'Select Type',
              items: kVehicleTypes,
              onChanged: (value) =>
                  setState(() => _selectedVehicleType = value),
            ),
            const SizedBox(height: 26),
            const _SectionHeading(
              accentColor: Color(0xFF0EA5E9),
              title: 'Value & Time',
              subtitle: 'Financial and scheduling parameters.',
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _MetricInputCard(
                    label: 'Price',
                    prefix: '\$',
                    suffix: '',
                    controller: _priceCtrl,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _MetricInputCard(
                    label: 'Duration',
                    prefix: '',
                    suffix: 'mins',
                    controller: _durationCtrl,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),
            const _SectionHeading(
              accentColor: Color(0xFF64748B),
              title: 'Gallery',
              subtitle: 'Upload a representative image for this service.',
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: const Color(0xFFC9D4EA),
                    width: 1.5,
                    style: BorderStyle.solid,
                  ),
                ),
                child: _imageB64 == null || _imageB64!.isEmpty
                    ? const Column(
                        children: [
                          SizedBox(height: 18),
                          _UploadIcon(),
                          SizedBox(height: 18),
                          Text(
                            'Click to Upload',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textDark,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'PNG, JPG or WEBP (Max. 5MB)',
                            style: TextStyle(color: AppColors.textGray),
                          ),
                          SizedBox(height: 18),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.memory(
                          base64Decode(_imageB64!),
                          height: 220,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: SizedBox(
          height: 56,
          child: ElevatedButton.icon(
            onPressed: _isLoading ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            icon: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.add_rounded, color: Colors.white),
            label: Text(
              _isEditing ? 'Update Service' : 'Add Service',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  final String? imageBase64;

  const _HeroBanner({required this.imageBase64});

  @override
  Widget build(BuildContext context) {
    final hasImage = imageBase64 != null && imageBase64!.isNotEmpty;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 182,
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (hasImage)
              Image.memory(base64Decode(imageBase64!), fit: BoxFit.cover),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.2),
                    Colors.black.withValues(alpha: 0.72),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text(
                    'SERVICE MANAGEMENT',
                    style: TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.6,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    hasImage ? 'Visual Preview Ready' : 'Expansion Hub',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      height: 1.05,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final Color accentColor;
  final String title;
  final String subtitle;

  const _SectionHeading({
    required this.accentColor,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 4,
          height: 48,
          decoration: BoxDecoration(
            color: accentColor,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(color: AppColors.textGray, height: 1.4),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;

  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: child,
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final Widget child;

  const _LabeledField({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textMedium,
          ),
        ),
        const SizedBox(height: 10),
        Theme(
          data: Theme.of(context).copyWith(
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: const Color(0xFFF8FAFD),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
          ),
          child: child,
        ),
      ],
    );
  }
}

class _DropdownCard extends StatelessWidget {
  final String label;
  final String? value;
  final String hint;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _DropdownCard({
    required this.label,
    required this.value,
    required this.hint,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textGray,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
          DropdownButtonFormField<String>(
            initialValue: value,
            decoration: const InputDecoration(border: InputBorder.none),
            hint: Text(hint),
            icon: const Icon(Icons.keyboard_arrow_down_rounded),
            items: items
                .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                .toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _MetricInputCard extends StatelessWidget {
  final String label;
  final String prefix;
  final String suffix;
  final TextEditingController controller;
  final TextInputType keyboardType;

  const _MetricInputCard({
    required this.label,
    required this.prefix,
    required this.suffix,
    required this.controller,
    required this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textGray,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (prefix.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    prefix,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                  ),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              if (suffix.isNotEmpty)
                Text(
                  suffix,
                  style: const TextStyle(
                    color: AppColors.textGray,
                    fontSize: 18,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UploadIcon extends StatelessWidget {
  const _UploadIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Icon(
        Icons.upload_file_rounded,
        color: AppColors.primary,
        size: 34,
      ),
    );
  }
}

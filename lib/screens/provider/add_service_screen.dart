import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import '../../constants/app_colors.dart';
import '../../services/app_repository.dart';

const List<String> kCategories = [
  'Oil Change',
  'Washing',
  'Repair',
  'Battery',
  'AC Service',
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
  final _durationCtrl = TextEditingController();

  String? _selectedCategory;
  String? _imageB64;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingDocId != null && widget.existingData != null) {
      final d = widget.existingData!;
      _nameCtrl.text = d['name'] ?? '';
      _descCtrl.text = d['description'] ?? '';
      _priceCtrl.text = d['price']?.toString() ?? '';
      _durationCtrl.text = d['duration']?.toString() ?? '';
      _selectedCategory = d['category'];
      _imageB64 = d['image_base64'];
    }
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
        _imageB64 = base64Encode(bytes);
      });
    }
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty || _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill required fields')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
      final price = double.tryParse(_priceCtrl.text.trim()) ?? 0;
      final duration = int.tryParse(_durationCtrl.text.trim()) ?? 0;
      final data = {
        'provider_uid': uid,
        'name': _nameCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'category': _selectedCategory,
        'category_key': AppRepository.normalizeCategory(_selectedCategory),
        'price': price,
        'duration': duration,
        'image_base64': _imageB64 ?? '',
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (widget.existingDocId != null) {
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
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existingDocId != null ? 'Edit Service' : 'Add Service',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Service Name'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              hint: const Text('Select Category'),
              items: kCategories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedCategory = v),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descCtrl,
              decoration: const InputDecoration(labelText: 'Description'),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _priceCtrl,
                    decoration: const InputDecoration(labelText: 'Price (\$)'),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _durationCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Duration (mins)',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: _imageB64 != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(
                          base64Decode(_imageB64!),
                          fit: BoxFit.cover,
                        ),
                      )
                    : const Icon(Icons.add_a_photo, size: 40),
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Save Service',
                        style: TextStyle(color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

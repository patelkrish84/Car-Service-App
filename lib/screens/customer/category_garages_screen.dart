import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../services/app_repository.dart';
import 'garage_detail_screen.dart';

class CategoryGaragesScreen extends StatefulWidget {
  final String category;

  const CategoryGaragesScreen({super.key, required this.category});

  @override
  State<CategoryGaragesScreen> createState() => _CategoryGaragesScreenState();
}

class _CategoryGaragesScreenState extends State<CategoryGaragesScreen> {
  final _searchCtrl = TextEditingController();
  String _searchText = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.category == 'All'
              ? 'All Garages'
              : '${widget.category} Garages',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _searchText = v.trim()),
                decoration: const InputDecoration(
                  icon: Icon(Icons.search, color: Colors.blue),
                  hintText: 'Search garages in this category...',
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: AppRepository.instance.streamProviders(
                category: widget.category,
                searchText: _searchText,
                activeOnly: true,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final garages = snapshot.data ?? [];
                if (garages.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 60,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          widget.category == 'All'
                              ? 'No garages found.'
                              : 'No garages found for ${widget.category}.',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: garages.length,
                  itemBuilder: (context, index) {
                    return _GarageResultCard(
                      data: garages[index],
                      category: widget.category,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _GarageResultCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final String category;

  const _GarageResultCard({required this.data, required this.category});

  @override
  Widget build(BuildContext context) {
    final imgB64 = data['shop_image'] as String?;
    Uint8List? imgBytes;
    if (imgB64 != null && imgB64.isNotEmpty) {
      try {
        imgBytes = base64Decode(imgB64);
      } catch (_) {}
    }

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => GarageDetailScreen(
            providerId: data['doc_id']?.toString() ?? data['uid'].toString(),
            initialCategory: category,
          ),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              child: imgBytes != null
                  ? Image.memory(
                      imgBytes,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      height: 180,
                      width: double.infinity,
                      color: Colors.blue.shade50,
                      child: const Icon(
                        Icons.storefront,
                        size: 50,
                        color: Colors.blue,
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          data['shop_name'] ?? 'Garage',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star, size: 16, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(
                            ((data['rating'] as num?)?.toStringAsFixed(1) ??
                                '4.8'),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    data['description'] ?? '',
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          data['address'] ?? 'Address not available',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => GarageDetailScreen(
                              providerId:
                                  data['doc_id']?.toString() ??
                                  data['uid'].toString(),
                              initialCategory: category,
                            ),
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'Book Now',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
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

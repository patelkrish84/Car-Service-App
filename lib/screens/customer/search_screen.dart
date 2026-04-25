import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../services/app_repository.dart';
import 'garage_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  final String? initialQuery;

  const SearchScreen({super.key, this.initialQuery});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with SingleTickerProviderStateMixin {
  final _searchCtrl = TextEditingController();
  late final TabController _tabCtrl;
  String _query = '';

  List<Map<String, dynamic>> _allGarages = [];
  List<Map<String, dynamic>> _allServices = [];
  bool _loadingGarages = true;
  bool _loadingServices = true;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this)
      ..addListener(() {
        if (mounted) {
          setState(() {});
        }
      });
    if (widget.initialQuery != null) {
      _searchCtrl.text = widget.initialQuery!;
      _query = widget.initialQuery!;
    }
    _fetchAll();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchAll() async {
    FirebaseFirestore.instance.collection('providers').snapshots().listen((
      snap,
    ) {
      if (!mounted) {
        return;
      }
      setState(() {
        _allGarages = snap.docs
            .map((d) => {'doc_id': d.id, ...d.data()})
            .toList();
        _loadingGarages = false;
      });
    });

    FirebaseFirestore.instance
        .collection('provider_services')
        .snapshots()
        .listen((snap) {
          if (!mounted) {
            return;
          }
          setState(() {
            _allServices = snap.docs
                .map((d) => {'doc_id': d.id, ...d.data()})
                .toList();
            _loadingServices = false;
          });
        });
  }

  List<Map<String, dynamic>> get _filteredGarages {
    if (_query.trim().isEmpty) {
      return _allGarages;
    }
    final q = _query.toLowerCase();
    return _allGarages.where((g) {
      final values = [
        g['shop_name'],
        g['description'],
        g['address'],
        g['owner_name'],
      ];
      return values.any((value) => value.toString().toLowerCase().contains(q));
    }).toList();
  }

  List<Map<String, dynamic>> get _filteredServices {
    if (_query.trim().isEmpty) {
      return _allServices;
    }
    final q = _query.toLowerCase();
    return _allServices.where((s) {
      final values = [s['name'], s['description'], s['category']];
      return values.any((value) => value.toString().toLowerCase().contains(q));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final resultLabel = _tabCtrl.index == 0
        ? '${_filteredGarages.length} result(s) found'
        : '${_filteredServices.length} result(s) found';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 14, 16, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: AppColors.textDark,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(left: 12),
                            child: Icon(
                              Icons.search_rounded,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                          Expanded(
                            child: TextField(
                              controller: _searchCtrl,
                              autofocus: true,
                              onChanged: (v) => setState(() => _query = v),
                              style: const TextStyle(
                                fontSize: 15,
                                color: AppColors.textDark,
                              ),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: 'Search garages or services...',
                                hintStyle: TextStyle(
                                  color: AppColors.textLight,
                                  fontSize: 14,
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 14,
                                ),
                              ),
                            ),
                          ),
                          if (_query.isNotEmpty)
                            GestureDetector(
                              onTap: () {
                                _searchCtrl.clear();
                                setState(() => _query = '');
                              },
                              child: const Padding(
                                padding: EdgeInsets.only(right: 12),
                                child: Icon(
                                  Icons.close_rounded,
                                  color: AppColors.textLight,
                                  size: 18,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Container(
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: TabBar(
                  controller: _tabCtrl,
                  indicator: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelColor: Colors.white,
                  unselectedLabelColor: AppColors.textGray,
                  labelStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  dividerColor: Colors.transparent,
                  padding: const EdgeInsets.all(3),
                  tabs: const [
                    Tab(text: 'Garages'),
                    Tab(text: 'Services'),
                  ],
                ),
              ),
            ),
            if (_query.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    resultLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textGray,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            Expanded(
              child: TabBarView(
                controller: _tabCtrl,
                children: [
                  _loadingGarages
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        )
                      : _filteredGarages.isEmpty
                      ? _EmptyState(query: _query, label: 'garages')
                      : ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                          itemCount: _filteredGarages.length,
                          itemBuilder: (_, i) =>
                              _GarageSearchCard(data: _filteredGarages[i]),
                        ),
                  _loadingServices
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        )
                      : _filteredServices.isEmpty
                      ? _EmptyState(query: _query, label: 'services')
                      : ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                          itemCount: _filteredServices.length,
                          itemBuilder: (_, i) =>
                              _ServiceSearchCard(data: _filteredServices[i]),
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

class _GarageSearchCard extends StatelessWidget {
  final Map<String, dynamic> data;

  const _GarageSearchCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final name = data['shop_name'] ?? 'Garage';
    final desc = data['description'] ?? '';
    final rating = (data['rating'] as num?)?.toStringAsFixed(1) ?? '0.0';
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
          ),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: imgBytes != null
                  ? Image.memory(
                      imgBytes,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: 72,
                      height: 72,
                      color: AppColors.primaryLight,
                      child: const Icon(
                        Icons.storefront_rounded,
                        color: AppColors.primary,
                        size: 32,
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              size: 12,
                              color: Colors.amber,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              rating,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textGray,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    data['address']?.toString() ?? 'Address not available',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textGray,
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

class _ServiceSearchCard extends StatefulWidget {
  final Map<String, dynamic> data;

  const _ServiceSearchCard({required this.data});

  @override
  State<_ServiceSearchCard> createState() => _ServiceSearchCardState();
}

class _ServiceSearchCardState extends State<_ServiceSearchCard> {
  Map<String, dynamic>? _provider;

  @override
  void initState() {
    super.initState();
    _loadProvider();
  }

  Future<void> _loadProvider() async {
    final providerUid = widget.data['provider_uid']?.toString() ?? '';
    if (providerUid.isEmpty) {
      return;
    }
    final provider = await AppRepository.instance.getProvider(providerUid);
    if (mounted) {
      setState(() => _provider = provider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final name = data['name'] ?? 'Service';
    final desc = data['description'] ?? '';
    final category = data['category'] ?? '';
    final price = _price(data['price']);
    final duration = data['duration'] ?? 0;
    final imgB64 = data['image_base64'] as String?;

    Uint8List? imgBytes;
    if (imgB64 != null && imgB64.isNotEmpty) {
      try {
        imgBytes = base64Decode(imgB64);
      } catch (_) {}
    }

    return GestureDetector(
      onTap: _provider == null
          ? null
          : () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => GarageDetailScreen(
                  providerId:
                      _provider!['doc_id']?.toString() ??
                      _provider!['uid'].toString(),
                  initialCategory: category.toString(),
                ),
              ),
            ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: imgBytes != null
                  ? Image.memory(
                      imgBytes,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: 72,
                      height: 72,
                      color: AppColors.primaryLight,
                      child: const Icon(
                        Icons.miscellaneous_services_rounded,
                        color: AppColors.primary,
                        size: 30,
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          category,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textGray,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        '\$${price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.inputBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '$duration mins',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textGray,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_provider != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _provider!['shop_name']?.toString() ?? '',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textGray,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textLight,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  double _price(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}

class _EmptyState extends StatelessWidget {
  final String query;
  final String label;

  const _EmptyState({required this.query, required this.label});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.search_off_rounded,
              color: AppColors.primary,
              size: 36,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            query.isEmpty
                ? 'Start typing to search $label'
                : 'No $label found for "$query"',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            query.isEmpty
                ? 'Type a garage name or service type'
                : 'Try a different keyword',
            style: const TextStyle(fontSize: 13, color: AppColors.textGray),
          ),
        ],
      ),
    );
  }
}

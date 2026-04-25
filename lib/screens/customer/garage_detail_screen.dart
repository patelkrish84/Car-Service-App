import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../services/app_repository.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/profile_avatar.dart';
import 'service_detail_screen.dart';

class GarageDetailScreen extends StatelessWidget {
  final String providerId;
  final String? initialCategory;

  const GarageDetailScreen({
    super.key,
    required this.providerId,
    this.initialCategory,
  });

  @override
  Widget build(BuildContext context) {
    final repository = AppRepository.instance;

    return FutureBuilder<Map<String, dynamic>?>(
      future: repository.getProvider(providerId),
      builder: (context, providerSnapshot) {
        if (providerSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final provider = providerSnapshot.data;
        if (provider == null) {
          return const Scaffold(body: Center(child: Text('Garage not found.')));
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF4F7FB),
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                backgroundColor: Colors.white,
                leading: _CircleButton(
                  icon: Icons.arrow_back_rounded,
                  onTap: () => Navigator.pop(context),
                ),
                title: const BrandLogo(imageSize: 28, textSize: 18),
                flexibleSpace: FlexibleSpaceBar(
                  background: _GarageHero(provider: provider),
                ),
              ),
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF4F7FB),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _HeaderCard(provider: provider),
                      const SizedBox(height: 18),
                      _InfoTiles(provider: provider),
                      const SizedBox(height: 24),
                      const Text(
                        'About the garage',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        (provider['description'] ??
                                'Professional automotive care.')
                            .toString(),
                        style: const TextStyle(
                          color: AppColors.textGray,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Available services',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textDark,
                            ),
                          ),
                          if ((initialCategory ?? '').isNotEmpty &&
                              initialCategory != 'All')
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                initialCategory!,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      StreamBuilder<List<Map<String, dynamic>>>(
                        stream: repository.streamProviderServices(
                          providerId,
                          category: initialCategory,
                        ),
                        builder: (context, serviceSnapshot) {
                          if (serviceSnapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Padding(
                              padding: EdgeInsets.only(top: 40),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }

                          final services = serviceSnapshot.data ?? [];
                          if (services.isEmpty) {
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'No services added for this garage yet.',
                                style: TextStyle(color: AppColors.textGray),
                              ),
                            );
                          }

                          return Column(
                            children: services
                                .map(
                                  (service) => Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: _ServiceCard(
                                      provider: provider,
                                      service: service,
                                    ),
                                  ),
                                )
                                .toList(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GarageHero extends StatelessWidget {
  final Map<String, dynamic> provider;

  const _GarageHero({required this.provider});

  @override
  Widget build(BuildContext context) {
    final imageBytes = _decodeBase64(provider['shop_image']?.toString());

    return Stack(
      fit: StackFit.expand,
      children: [
        imageBytes != null
            ? Image.memory(imageBytes, fit: BoxFit.cover)
            : Container(
                color: AppColors.primaryLight,
                child: const Icon(
                  Icons.storefront_rounded,
                  size: 80,
                  color: AppColors.primary,
                ),
              ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.black.withValues(alpha: 0.12),
                Colors.black.withValues(alpha: 0.52),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final Map<String, dynamic> provider;

  const _HeaderCard({required this.provider});

  @override
  Widget build(BuildContext context) {
    final rating = (provider['rating'] as num?)?.toStringAsFixed(1) ?? '4.8';
    final shopImage = provider['shop_image']?.toString() ?? '';

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProfileAvatar(
                imageBase64: shopImage,
                fallbackLabel: provider['shop_name']?.toString() ?? 'G',
                size: 78,
                radius: 22,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'TOP GARAGE',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.star_rounded,
                          color: Colors.amber,
                          size: 18,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          rating,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      (provider['shop_name'] ?? 'Garage').toString(),
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textDark,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      (provider['address'] ?? 'Address not available')
                          .toString(),
                      style: const TextStyle(
                        color: AppColors.textGray,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoTiles extends StatelessWidget {
  final Map<String, dynamic> provider;

  const _InfoTiles({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: _InfoTile(
            icon: Icons.verified_rounded,
            title: 'Certified',
            subtitle: 'Trusted provider',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _InfoTile(
            icon: Icons.person_rounded,
            title: provider['owner_name']?.toString() ?? 'Owner',
            subtitle: 'Workshop owner',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _InfoTile(
            icon: Icons.call_rounded,
            title: provider['phone']?.toString() ?? '--',
            subtitle: 'Direct contact',
          ),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _InfoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(height: 18),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textGray,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final Map<String, dynamic> provider;
  final Map<String, dynamic> service;

  const _ServiceCard({required this.provider, required this.service});

  @override
  Widget build(BuildContext context) {
    final imageBytes = _decodeBase64(service['image_base64']?.toString());
    final price = _parsePrice(service['price']);
    final duration = service['duration']?.toString() ?? '0';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                ServiceDetailScreen(provider: provider, service: service),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: imageBytes != null
                    ? Image.memory(
                        imageBytes,
                        width: 78,
                        height: 78,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        width: 78,
                        height: 78,
                        color: AppColors.primaryLight,
                        child: const Icon(
                          Icons.build_circle_outlined,
                          color: AppColors.primary,
                          size: 36,
                        ),
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (service['name'] ?? 'Service').toString(),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      (service['description'] ??
                              'Professional workshop service.')
                          .toString(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textGray,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text(
                          '\$${price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F6FC),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '$duration min',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textGray,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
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
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Material(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(icon, color: AppColors.textDark),
          ),
        ),
      ),
    );
  }
}

Uint8List? _decodeBase64(String? raw) {
  if (raw == null || raw.isEmpty) {
    return null;
  }

  try {
    return base64Decode(raw);
  } catch (_) {
    return null;
  }
}

double _parsePrice(dynamic raw) {
  if (raw is num) {
    return raw.toDouble();
  }
  return double.tryParse(raw?.toString() ?? '') ?? 0;
}

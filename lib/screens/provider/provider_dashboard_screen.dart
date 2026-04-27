import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../models/booking_status.dart';
import '../../services/app_repository.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/profile_avatar.dart';
import 'provider_bookings_screen.dart';
import 'provider_profile_screen.dart';
import 'provider_report_screen.dart';
import 'provider_services_screen.dart';

class ProviderDashboardScreen extends StatefulWidget {
  const ProviderDashboardScreen({super.key});

  @override
  State<ProviderDashboardScreen> createState() =>
      _ProviderDashboardScreenState();
}

class _ProviderDashboardScreenState extends State<ProviderDashboardScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: const [
          _DashboardBody(),
          ProviderServicesScreen(),
          ProviderBookingsScreen(),
          ProviderReportScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textLight,
        showUnselectedLabels: true,
        backgroundColor: Colors.white,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_rounded),
            label: 'DASHBOARD',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.miscellaneous_services_rounded),
            label: 'SERVICES',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_rounded),
            label: 'BOOKINGS',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_rounded),
            label: 'REPORT',
          ),
        ],
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody();

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: AppRepository.instance.streamProviderProfile(uid),
      builder: (context, providerSnapshot) {
        final provider = providerSnapshot.data?.data() ?? <String, dynamic>{};
        final ownerName = provider['owner_name']?.toString() ?? 'Owner';
        final shopName = provider['shop_name']?.toString() ?? 'Your Shop';

        return StreamBuilder<List<Map<String, dynamic>>>(
          stream: AppRepository.instance.streamProviderBookings(),
          builder: (context, bookingSnapshot) {
            final bookings = bookingSnapshot.data ?? [];
            final pendingCount = bookings
                .where((b) => b['status'] == BookingStatus.pending)
                .length;
            final confirmedCount = bookings
                .where((b) => b['status'] == BookingStatus.confirmed)
                .length;
            final completedCount = bookings
                .where((b) => b['status'] == BookingStatus.completed)
                .length;
            final totalEarnings = bookings
                .where((b) => b['status'] == BookingStatus.completed)
                .fold<double>(
                  0,
                  (total, booking) => total + _price(booking['service_price']),
                );

            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('provider_services')
                  .where('provider_uid', isEqualTo: uid)
                  .snapshots(),
              builder: (context, serviceSnapshot) {
                final servicesCount = serviceSnapshot.data?.docs.length ?? 0;

                return Scaffold(
                  backgroundColor: AppColors.background,
                  body: SafeArea(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.menu_rounded,
                                color: AppColors.textDark,
                                size: 24,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const BrandLogo(
                                      imageSize: 28,
                                      textSize: 18,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      shopName,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textGray,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              GestureDetector(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const ProviderProfileScreen(),
                                  ),
                                ),
                                child: ProfileAvatar(
                                  imageBase64: provider['owner_image']
                                      ?.toString(),
                                  fallbackLabel: ownerName,
                                  size: 48,
                                  radius: 16,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          Text(
                            'Welcome back, ${ownerName.split(' ').first}',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Track requests, completion, and revenue for your workshop.',
                            style: TextStyle(color: AppColors.textGray),
                          ),
                          const SizedBox(height: 20),
                          _PrimarySummary(
                            pendingCount: pendingCount,
                            confirmedCount: confirmedCount,
                            completedCount: completedCount,
                            totalEarnings: totalEarnings,
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: _MiniStatCard(
                                  label: 'SERVICES',
                                  value: '$servicesCount',
                                  accent: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _MiniStatCard(
                                  label: 'TOTAL BOOKINGS',
                                  value: '${bookings.length}',
                                  accent: AppColors.success,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 26),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Recent Requests',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textDark,
                                ),
                              ),
                              Text(
                                '${bookings.length} total',
                                style: const TextStyle(
                                  color: AppColors.textGray,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          if (bookings.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(22),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: const Text(
                                'No customer requests yet.',
                                style: TextStyle(color: AppColors.textGray),
                              ),
                            )
                          else
                            ...bookings
                                .take(4)
                                .map(
                                  (booking) => Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: _RecentBookingCard(booking: booking),
                                  ),
                                ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  double _price(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}

class _PrimarySummary extends StatelessWidget {
  final int pendingCount;
  final int confirmedCount;
  final int completedCount;
  final double totalEarnings;

  const _PrimarySummary({
    required this.pendingCount,
    required this.confirmedCount,
    required this.completedCount,
    required this.totalEarnings,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A56DB), Color(0xFF3B82F6)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'WORKSHOP SNAPSHOT',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '$pendingCount pending request${pendingCount == 1 ? '' : 's'}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '$confirmedCount confirmed - $completedCount completed - \$${totalEarnings.toStringAsFixed(2)} revenue',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;

  const _MiniStatCard({
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textLight,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              color: accent,
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentBookingCard extends StatelessWidget {
  final Map<String, dynamic> booking;

  const _RecentBookingCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    final status = booking['status']?.toString() ?? BookingStatus.pending;
    final color = switch (status) {
      BookingStatus.confirmed => AppColors.primary,
      BookingStatus.completed => AppColors.success,
      BookingStatus.rejected => AppColors.error,
      _ => AppColors.warning,
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.person_rounded, color: AppColors.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (booking['customer_name'] ?? 'Customer').toString(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  (booking['service_name'] ?? 'Service').toString(),
                  style: const TextStyle(color: AppColors.textGray),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              BookingStatus.label(status).toUpperCase(),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

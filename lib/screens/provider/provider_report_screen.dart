import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../models/booking_status.dart';
import '../../services/app_repository.dart';
import '../../widgets/profile_avatar.dart';
import 'provider_bookings_screen.dart';
import 'provider_profile_screen.dart';

class ProviderReportScreen extends StatefulWidget {
  const ProviderReportScreen({super.key});

  @override
  State<ProviderReportScreen> createState() => _ProviderReportScreenState();
}

class _ProviderReportScreenState extends State<ProviderReportScreen> {
  _ReportRange _selectedRange = _ReportRange.week;

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: AppRepository.instance.streamProviderProfile(uid),
          builder: (context, providerSnapshot) {
            final provider =
                providerSnapshot.data?.data() ?? <String, dynamic>{};
            final ownerName = provider['owner_name']?.toString() ?? 'Owner';

            return StreamBuilder<List<Map<String, dynamic>>>(
              stream: AppRepository.instance.streamProviderBookings(),
              builder: (context, bookingSnapshot) {
                final bookings =
                    bookingSnapshot.data ?? <Map<String, dynamic>>[];
                final metrics = _ReportMetrics.fromBookings(
                  bookings: bookings,
                  selectedRange: _selectedRange,
                );

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.menu_rounded,
                            color: AppColors.textDark,
                            size: 28,
                          ),
                          const SizedBox(width: 16),
                          const Expanded(
                            child: Text(
                              'Report',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ProviderProfileScreen(),
                              ),
                            ),
                            child: ProfileAvatar(
                              imageBase64: provider['owner_image']?.toString(),
                              fallbackLabel: ownerName,
                              size: 50,
                              radius: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      _RevenueHeroCard(metrics: metrics),
                      const SizedBox(height: 22),
                      _TopServiceCard(metrics: metrics),
                      const SizedBox(height: 22),
                      _PerformanceCard(
                        selectedRange: _selectedRange,
                        metrics: metrics,
                        onRangeChanged: (range) {
                          setState(() => _selectedRange = range);
                        },
                        onBucketTap: (bucket) =>
                            _showBucketDetails(context, bucket),
                      ),
                      const SizedBox(height: 28),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Recent Transactions',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ProviderBookingsScreen(),
                              ),
                            ),
                            child: const Text(
                              'View All',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (metrics.recentTransactions.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Text(
                            'No transactions to show yet.',
                            style: TextStyle(color: AppColors.textGray),
                          ),
                        )
                      else
                        ...metrics.recentTransactions.map(
                          (booking) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _TransactionCard(booking: booking),
                          ),
                        ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> _showBucketDetails(
    BuildContext context,
    _PerformanceBucket bucket,
  ) async {
    if (bucket.serviceSummaries.isEmpty) {
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 54,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${bucket.title} Details',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Summary of ${bucket.completedCount} completed services',
                            style: const TextStyle(
                              color: AppColors.textGray,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.inputBgAlt,
                      ),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        ...bucket.serviceSummaries.map(
                          (summary) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _ServiceBreakdownCard(summary: summary),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7FAFF),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Total Revenue',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.textDark,
                                  ),
                                ),
                              ),
                              Text(
                                '\$${bucket.totalRevenue.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.inputBgAlt,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(
                                color: AppColors.textDark,
                                fontWeight: FontWeight.w800,
                              ),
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
        );
      },
    );
  }
}

enum _ReportRange { week, month, year }

class _ReportMetrics {
  final double totalRevenue;
  final double monthOverMonthDelta;
  final String topServiceName;
  final double topServiceRevenue;
  final String performanceTitle;
  final String performanceSubtitle;
  final List<_PerformanceBucket> performanceBuckets;
  final List<Map<String, dynamic>> recentTransactions;

  const _ReportMetrics({
    required this.totalRevenue,
    required this.monthOverMonthDelta,
    required this.topServiceName,
    required this.topServiceRevenue,
    required this.performanceTitle,
    required this.performanceSubtitle,
    required this.performanceBuckets,
    required this.recentTransactions,
  });

  factory _ReportMetrics.fromBookings({
    required List<Map<String, dynamic>> bookings,
    required _ReportRange selectedRange,
  }) {
    final now = DateTime.now();
    final completedBookings = bookings
        .where((booking) => booking['status'] == BookingStatus.completed)
        .toList();

    final totalRevenue = completedBookings.fold<double>(
      0,
      (runningTotal, booking) =>
          runningTotal + _priceOf(booking['service_price']),
    );

    final currentMonthStart = DateTime(now.year, now.month);
    final nextMonthStart = DateTime(now.year, now.month + 1);
    final previousMonthStart = DateTime(now.year, now.month - 1);

    final currentMonthRevenue = completedBookings
        .where((booking) {
          final date = _completedDateFor(booking);
          return !date.isBefore(currentMonthStart) &&
              date.isBefore(nextMonthStart);
        })
        .fold<double>(
          0,
          (runningTotal, booking) =>
              runningTotal + _priceOf(booking['service_price']),
        );

    final previousMonthRevenue = completedBookings
        .where((booking) {
          final date = _completedDateFor(booking);
          return !date.isBefore(previousMonthStart) &&
              date.isBefore(currentMonthStart);
        })
        .fold<double>(
          0,
          (runningTotal, booking) =>
              runningTotal + _priceOf(booking['service_price']),
        );

    final monthOverMonthDelta = previousMonthRevenue == 0
        ? (currentMonthRevenue > 0 ? 100.0 : 0.0)
        : ((currentMonthRevenue - previousMonthRevenue) /
                  previousMonthRevenue) *
              100;

    final weekStart = _startOfWeek(now);
    final weekBuckets = List.generate(7, (index) {
      final day = weekStart.add(Duration(days: index));
      final dayBookings = completedBookings
          .where((booking) => _isSameDay(_completedDateFor(booking), day))
          .toList();
      return _PerformanceBucket.fromPeriod(
        label: _weekdayLabel(day.weekday),
        title:
            '${_weekdayLong(day.weekday)}, ${_monthLong(day.month)} ${day.day}',
        subtitle: 'Completed services for this day',
        bookings: dayBookings,
      );
    });

    final monthBuckets = List.generate(12, (index) {
      final month = index + 1;
      final monthBookings = completedBookings.where((booking) {
        final date = _completedDateFor(booking);
        return date.year == now.year && date.month == month;
      }).toList();
      return _PerformanceBucket.fromPeriod(
        label: _monthShort(month).toUpperCase(),
        title: '${_monthLong(month)} ${now.year}',
        subtitle: 'Completed services for this month',
        bookings: monthBookings,
      );
    });

    final availableYears =
        completedBookings
            .map((booking) => _completedDateFor(booking).year)
            .toSet()
            .toList()
          ..sort();
    if (availableYears.isEmpty) {
      availableYears.add(now.year);
    }

    final yearBuckets = availableYears.map((year) {
      final yearBookings = completedBookings
          .where((booking) => _completedDateFor(booking).year == year)
          .toList();
      return _PerformanceBucket.fromPeriod(
        label: year.toString(),
        title: year.toString(),
        subtitle: 'Completed services for this year',
        bookings: yearBookings,
      );
    }).toList();

    final weekServiceRevenue = <String, double>{};
    for (final booking in completedBookings.where((booking) {
      final date = _completedDateFor(booking);
      return !date.isBefore(weekStart) &&
          date.isBefore(weekStart.add(const Duration(days: 7)));
    })) {
      final name = (booking['service_name'] ?? 'Service').toString();
      weekServiceRevenue[name] =
          (weekServiceRevenue[name] ?? 0) + _priceOf(booking['service_price']);
    }

    var topServiceName = 'No completed service yet';
    var topServiceRevenue = 0.0;
    weekServiceRevenue.forEach((name, value) {
      if (value >= topServiceRevenue) {
        topServiceName = name;
        topServiceRevenue = value;
      }
    });

    final recentTransactions = [
      ...bookings.where(
        (booking) =>
            booking['status'] != BookingStatus.rejected &&
            booking['status'] != BookingStatus.cancelled,
      ),
    ]..sort((a, b) => _transactionDateFor(b).compareTo(_transactionDateFor(a)));

    switch (selectedRange) {
      case _ReportRange.week:
        final weekEnd = weekStart.add(const Duration(days: 6));
        return _ReportMetrics(
          totalRevenue: totalRevenue,
          monthOverMonthDelta: monthOverMonthDelta,
          topServiceName: topServiceName,
          topServiceRevenue: topServiceRevenue,
          performanceTitle: 'Weekly Performance',
          performanceSubtitle:
              'Revenue distribution from ${_monthShort(weekStart.month)} ${weekStart.day} - ${_monthShort(weekEnd.month)} ${weekEnd.day}',
          performanceBuckets: weekBuckets,
          recentTransactions: recentTransactions.take(4).toList(),
        );
      case _ReportRange.month:
        return _ReportMetrics(
          totalRevenue: totalRevenue,
          monthOverMonthDelta: monthOverMonthDelta,
          topServiceName: topServiceName,
          topServiceRevenue: topServiceRevenue,
          performanceTitle: 'Monthly Performance',
          performanceSubtitle:
              'Tap a month to see only that month\'s completed services.',
          performanceBuckets: monthBuckets,
          recentTransactions: recentTransactions.take(4).toList(),
        );
      case _ReportRange.year:
        return _ReportMetrics(
          totalRevenue: totalRevenue,
          monthOverMonthDelta: monthOverMonthDelta,
          topServiceName: topServiceName,
          topServiceRevenue: topServiceRevenue,
          performanceTitle: 'Yearly Performance',
          performanceSubtitle:
              'Tap a year to see all completed services for that year.',
          performanceBuckets: yearBuckets,
          recentTransactions: recentTransactions.take(4).toList(),
        );
    }
  }

  static DateTime _startOfWeek(DateTime date) {
    return DateTime(
      date.year,
      date.month,
      date.day,
    ).subtract(Duration(days: date.weekday - 1));
  }

  static DateTime _completedDateFor(Map<String, dynamic> booking) {
    return _dateFromMap(booking, ['completedAt', 'updatedAt', 'scheduledAt']);
  }

  static DateTime _transactionDateFor(Map<String, dynamic> booking) {
    return _dateFromMap(booking, [
      'completedAt',
      'updatedAt',
      'confirmedAt',
      'createdAt',
      'scheduledAt',
    ]);
  }

  static DateTime _dateFromMap(
    Map<String, dynamic> booking,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = booking[key];
      if (value is Timestamp) {
        return value.toDate();
      }
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  static bool _isSameDay(DateTime left, DateTime right) {
    return left.year == right.year &&
        left.month == right.month &&
        left.day == right.day;
  }

  static double _priceOf(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String _monthShort(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  static String _monthLong(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }

  static String _weekdayLabel(int weekday) {
    const days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    return days[weekday - 1];
  }

  static String _weekdayLong(int weekday) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return days[weekday - 1];
  }
}

class _PerformanceBucket {
  final String label;
  final String title;
  final String subtitle;
  final double totalRevenue;
  final int completedCount;
  final List<Map<String, dynamic>> bookings;
  final List<_ServiceSummary> serviceSummaries;

  const _PerformanceBucket({
    required this.label,
    required this.title,
    required this.subtitle,
    required this.totalRevenue,
    required this.completedCount,
    required this.bookings,
    required this.serviceSummaries,
  });

  factory _PerformanceBucket.fromPeriod({
    required String label,
    required String title,
    required String subtitle,
    required List<Map<String, dynamic>> bookings,
  }) {
    final grouped = <String, _ServiceSummary>{};
    var totalRevenue = 0.0;

    for (final booking in bookings) {
      final serviceName = (booking['service_name'] ?? 'Service').toString();
      final revenue = _ReportMetrics._priceOf(booking['service_price']);
      totalRevenue += revenue;

      final current = grouped[serviceName];
      grouped[serviceName] = _ServiceSummary(
        serviceName: serviceName,
        completedCount: (current?.completedCount ?? 0) + 1,
        revenue: (current?.revenue ?? 0) + revenue,
      );
    }

    final serviceSummaries = grouped.values.toList()
      ..sort((a, b) => b.revenue.compareTo(a.revenue));

    return _PerformanceBucket(
      label: label,
      title: title,
      subtitle: subtitle,
      totalRevenue: totalRevenue,
      completedCount: bookings.length,
      bookings: bookings,
      serviceSummaries: serviceSummaries,
    );
  }
}

class _ServiceSummary {
  final String serviceName;
  final int completedCount;
  final double revenue;

  const _ServiceSummary({
    required this.serviceName,
    required this.completedCount,
    required this.revenue,
  });
}

class _RevenueHeroCard extends StatelessWidget {
  final _ReportMetrics metrics;

  const _RevenueHeroCard({required this.metrics});

  @override
  Widget build(BuildContext context) {
    final isPositive = metrics.monthOverMonthDelta >= 0;
    final delta = metrics.monthOverMonthDelta.abs().toStringAsFixed(0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(
            color: Color(0x110F172A),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'TOTAL REVENUE',
            style: TextStyle(
              color: AppColors.textGray,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '\$${metrics.totalRevenue.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w900,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isPositive
                      ? Icons.trending_up_rounded
                      : Icons.trending_down_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  '${isPositive ? '+' : '-'}$delta% vs last month',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopServiceCard extends StatelessWidget {
  final _ReportMetrics metrics;

  const _TopServiceCard({required this.metrics});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A56DB), Color(0xFF2D6BEE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 30),
          const SizedBox(height: 28),
          const Text(
            'Your top service this week:',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            metrics.topServiceName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w900,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 24),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.18)),
          const SizedBox(height: 24),
          Text(
            '\$${metrics.topServiceRevenue.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Generated from this category',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _PerformanceCard extends StatelessWidget {
  final _ReportRange selectedRange;
  final _ReportMetrics metrics;
  final ValueChanged<_ReportRange> onRangeChanged;
  final ValueChanged<_PerformanceBucket> onBucketTap;

  const _PerformanceCard({
    required this.selectedRange,
    required this.metrics,
    required this.onRangeChanged,
    required this.onBucketTap,
  });

  @override
  Widget build(BuildContext context) {
    final maxValue = metrics.performanceBuckets.isEmpty
        ? 1.0
        : metrics.performanceBuckets
              .map((item) => item.totalRevenue)
              .fold<double>(0, (max, value) => value > max ? value : max);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(
            color: Color(0x110F172A),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            metrics.performanceTitle,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            metrics.performanceSubtitle,
            style: const TextStyle(color: AppColors.textGray, height: 1.4),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _RangeChip(
                label: 'Week',
                selected: selectedRange == _ReportRange.week,
                onTap: () => onRangeChanged(_ReportRange.week),
              ),
              const SizedBox(width: 10),
              _RangeChip(
                label: 'Month',
                selected: selectedRange == _ReportRange.month,
                onTap: () => onRangeChanged(_ReportRange.month),
              ),
              const SizedBox(width: 10),
              _RangeChip(
                label: 'Year',
                selected: selectedRange == _ReportRange.year,
                onTap: () => onRangeChanged(_ReportRange.year),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: metrics.performanceBuckets
                  .map(
                    (bucket) => Padding(
                      padding: const EdgeInsets.only(right: 14),
                      child: _PerformanceBar(
                        bucket: bucket,
                        maxValue: maxValue <= 0 ? 1.0 : maxValue,
                        onTap: () => onBucketTap(bucket),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _RangeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RangeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? Colors.white : const Color(0xFFF4F7FB),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.border : Colors.transparent,
          ),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x100F172A),
                    blurRadius: 12,
                    offset: Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.textDark : AppColors.textGray,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _PerformanceBar extends StatelessWidget {
  final _PerformanceBucket bucket;
  final double maxValue;
  final VoidCallback onTap;

  const _PerformanceBar({
    required this.bucket,
    required this.maxValue,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final normalized = maxValue == 0 ? 0.0 : bucket.totalRevenue / maxValue;
    final barHeight = (26 + (normalized * 108)).toDouble();

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 38,
            height: 168,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Container(
                  width: 30,
                  height: 136,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                Container(
                  width: 30,
                  height: barHeight.clamp(18.0, 136.0),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x221A56DB),
                        blurRadius: 12,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            bucket.label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.textMedium,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceBreakdownCard extends StatelessWidget {
  final _ServiceSummary summary;

  const _ServiceBreakdownCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.inputBgAlt,
        borderRadius: BorderRadius.circular(22),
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
            child: Icon(
              _serviceIcon(summary.serviceName),
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  summary.serviceName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${summary.completedCount} COMPLETED',
                  style: const TextStyle(
                    color: AppColors.textGray,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '\$${summary.revenue.toStringAsFixed(2)}',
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

  IconData _serviceIcon(String name) {
    final text = name.toLowerCase();
    if (text.contains('diagnostic')) {
      return Icons.medical_services_rounded;
    }
    if (text.contains('oil')) {
      return Icons.oil_barrel_rounded;
    }
    if (text.contains('brake')) {
      return Icons.car_repair_rounded;
    }
    if (text.contains('detail') || text.contains('wash')) {
      return Icons.local_car_wash_rounded;
    }
    return Icons.miscellaneous_services_rounded;
  }
}

class _TransactionCard extends StatelessWidget {
  final Map<String, dynamic> booking;

  const _TransactionCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    final customerName = (booking['customer_name'] ?? 'Customer').toString();
    final serviceName = (booking['service_name'] ?? 'Service').toString();
    final amount = _ReportMetrics._priceOf(booking['service_price']);
    final status = (booking['status'] ?? BookingStatus.pending).toString();
    final color = switch (status) {
      BookingStatus.completed => AppColors.success,
      BookingStatus.confirmed => AppColors.primary,
      BookingStatus.pending => AppColors.warning,
      _ => AppColors.textGray,
    };
    final date = _ReportMetrics._transactionDateFor(booking);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C0F172A),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.inputBgAlt,
            child: Text(
              customerName.trim().isEmpty
                  ? 'C'
                  : customerName.trim().characters.first.toUpperCase(),
              style: const TextStyle(
                color: AppColors.textDark,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customerName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  serviceName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textGray,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_monthShort(date.month)} ${date.day}, ${date.year}',
                  style: const TextStyle(
                    color: AppColors.textLight,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$${amount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                BookingStatus.label(status).toUpperCase(),
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _monthShort(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }
}

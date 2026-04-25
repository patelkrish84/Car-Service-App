import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../models/booking_status.dart';
import '../../services/app_repository.dart';

class ProviderBookingsScreen extends StatelessWidget {
  const ProviderBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: BookingStatus.providerTabs.length,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F7FB),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 18, 20, 4),
                child: Text(
                  'Booking Requests',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Manage pending, confirmed, completed, and rejected requests for your shop.',
                  style: TextStyle(color: AppColors.textGray, height: 1.4),
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: TabBar(
                    isScrollable: true,
                    indicator: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    labelColor: Colors.white,
                    unselectedLabelColor: AppColors.textGray,
                    dividerColor: Colors.transparent,
                    tabs: BookingStatus.providerTabs
                        .map((status) => Tab(text: BookingStatus.label(status)))
                        .toList(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: StreamBuilder<List<Map<String, dynamic>>>(
                  stream: AppRepository.instance.streamProviderBookings(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final bookings = snapshot.data ?? [];
                    return TabBarView(
                      children: BookingStatus.providerTabs
                          .map(
                            (status) => _ProviderBookingList(
                              status: status,
                              bookings: bookings
                                  .where(
                                    (booking) =>
                                        booking['status']?.toString() == status,
                                  )
                                  .toList(),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProviderBookingList extends StatelessWidget {
  final String status;
  final List<Map<String, dynamic>> bookings;

  const _ProviderBookingList({required this.status, required this.bookings});

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return Center(
        child: Text(
          _emptyMessage(status),
          style: const TextStyle(color: AppColors.textGray),
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      itemCount: bookings.length,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: _ProviderBookingCard(booking: bookings[index]),
      ),
    );
  }

  String _emptyMessage(String status) {
    switch (status) {
      case BookingStatus.pending:
        return 'No pending requests right now.';
      case BookingStatus.confirmed:
        return 'No confirmed bookings yet.';
      case BookingStatus.completed:
        return 'Completed services will appear here.';
      case BookingStatus.rejected:
        return 'Rejected requests will appear here.';
      default:
        return 'No bookings found.';
    }
  }
}

class _ProviderBookingCard extends StatefulWidget {
  final Map<String, dynamic> booking;

  const _ProviderBookingCard({required this.booking});

  @override
  State<_ProviderBookingCard> createState() => _ProviderBookingCardState();
}

class _ProviderBookingCardState extends State<_ProviderBookingCard> {
  bool _updating = false;

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    final scheduledAt = booking['scheduledAt'];
    final date = scheduledAt is Timestamp
        ? scheduledAt.toDate()
        : DateTime.now();
    final status = booking['status']?.toString() ?? BookingStatus.pending;
    final statusColor = _statusColor(status);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120F172A),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: AppColors.primaryLight,
                child: Text(
                  _initialFrom(booking['customer_name']),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (booking['customer_name'] ?? 'Customer').toString(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${date.day}/${date.month}/${date.year} • ${booking['scheduled_time'] ?? '--'}',
                      style: const TextStyle(color: AppColors.textGray),
                    ),
                  ],
                ),
              ),
              _StatusBadge(status: status),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            (booking['service_name'] ?? 'Service').toString(),
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            (booking['notes']?.toString().isNotEmpty == true)
                ? booking['notes'].toString()
                : 'No extra notes from the customer.',
            style: const TextStyle(color: AppColors.textGray, height: 1.45),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _DetailPill(
                icon: Icons.payments_outlined,
                text:
                    '\$${_price(booking['service_price']).toStringAsFixed(2)}',
              ),
              _DetailPill(
                icon: Icons.timer_outlined,
                text: '${booking['service_duration'] ?? 0} min',
              ),
              _DetailPill(
                icon: Icons.phone_rounded,
                text: (booking['customer_phone'] ?? 'No phone').toString(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              _statusMessage(status),
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.w700,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (status == BookingStatus.pending) ...[
            _ActionButton(
              label: 'Accept Request',
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              busy: _updating,
              onPressed: () => _updateStatus(BookingStatus.confirmed),
            ),
            const SizedBox(height: 10),
            _ActionButton(
              label: 'Reject Request',
              backgroundColor: AppColors.errorLight,
              foregroundColor: AppColors.error,
              busy: false,
              onPressed: _updating
                  ? null
                  : () => _updateStatus(BookingStatus.rejected),
            ),
          ] else if (status == BookingStatus.confirmed) ...[
            _ActionButton(
              label: 'Complete Service',
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
              busy: _updating,
              onPressed: () => _updateStatus(BookingStatus.completed),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _updateStatus(String status) async {
    final bookingId = widget.booking['doc_id']?.toString();
    if (bookingId == null || bookingId.isEmpty || _updating) {
      return;
    }

    setState(() => _updating = true);
    try {
      await AppRepository.instance.updateBookingStatus(
        bookingId: bookingId,
        status: status,
      );
    } finally {
      if (mounted) {
        setState(() => _updating = false);
      }
    }
  }

  String _initialFrom(dynamic value) {
    final text = value?.toString().trim() ?? '';
    if (text.isEmpty) {
      return 'C';
    }
    return text.characters.first.toUpperCase();
  }

  String _statusMessage(String status) {
    switch (status) {
      case BookingStatus.pending:
        return 'Review this request and choose whether to confirm or reject it.';
      case BookingStatus.confirmed:
        return 'This job is scheduled. Mark it complete after the service is finished so revenue is counted correctly.';
      case BookingStatus.completed:
        return 'This service is complete and now included in your revenue summary.';
      case BookingStatus.rejected:
        return 'The customer has already been notified that this request was rejected.';
      default:
        return 'Booking status updated.';
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case BookingStatus.confirmed:
        return AppColors.primary;
      case BookingStatus.completed:
        return AppColors.success;
      case BookingStatus.rejected:
      case BookingStatus.cancelled:
        return AppColors.error;
      default:
        return AppColors.warning;
    }
  }

  double _price(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool busy;
  final VoidCallback? onPressed;

  const _ActionButton({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.busy,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: busy ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: busy
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: foregroundColor,
                ),
              )
            : Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      BookingStatus.confirmed => AppColors.primary,
      BookingStatus.rejected => AppColors.error,
      BookingStatus.completed => AppColors.success,
      _ => AppColors.warning,
    };

    return Container(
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
    );
  }
}

class _DetailPill extends StatelessWidget {
  final IconData icon;
  final String text;

  const _DetailPill({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F6FC),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: AppColors.textGray,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

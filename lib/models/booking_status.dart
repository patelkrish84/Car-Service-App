class BookingStatus {
  BookingStatus._();

  static const String pending = 'pending';
  static const String confirmed = 'confirmed';
  static const String completed = 'completed';
  static const String rejected = 'rejected';
  static const String cancelled = 'cancelled';

  static const List<String> providerTabs = <String>[
    pending,
    confirmed,
    completed,
    rejected,
  ];

  static bool isUpcoming(String status) {
    return status == pending || status == confirmed;
  }

  static bool isClosed(String status) {
    return status == rejected || status == cancelled;
  }

  static String label(String status) {
    switch (status) {
      case pending:
        return 'Pending';
      case confirmed:
        return 'Confirmed';
      case completed:
        return 'Completed';
      case rejected:
        return 'Rejected';
      case cancelled:
        return 'Cancelled';
      default:
        return 'Updated';
    }
  }

  static String notificationTitle(String status) {
    switch (status) {
      case confirmed:
        return 'Booking confirmed';
      case rejected:
        return 'Booking rejected';
      case completed:
        return 'Service completed';
      case cancelled:
        return 'Booking cancelled';
      default:
        return 'Booking updated';
    }
  }
}

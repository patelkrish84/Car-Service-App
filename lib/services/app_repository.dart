import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/booking_status.dart';

class AppRepository {
  AppRepository._();

  static final AppRepository instance = AppRepository._();

  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  String get currentUid => auth.currentUser?.uid ?? '';

  static String normalizeCategory(String? value) {
    return value?.trim().toLowerCase() ?? '';
  }

  Future<String?> getCurrentRole() async {
    final uid = currentUid;
    if (uid.isEmpty) {
      return null;
    }

    final userDoc = await firestore.collection('users').doc(uid).get();
    if (userDoc.exists) {
      final role = userDoc.data()?['role']?.toString();
      if (role != null && role.isNotEmpty) {
        return role;
      }
    }

    final providerDoc = await firestore.collection('providers').doc(uid).get();
    if (providerDoc.exists) {
      return 'provider';
    }

    return null;
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> streamProviderProfile(
    String providerUid,
  ) {
    return firestore.collection('providers').doc(providerUid).snapshots();
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> streamCustomerProfile(
    String customerUid,
  ) {
    return firestore.collection('users').doc(customerUid).snapshots();
  }

  Future<Map<String, dynamic>?> getProvider(String providerUid) async {
    final doc = await firestore.collection('providers').doc(providerUid).get();
    if (!doc.exists) {
      return null;
    }
    return {'doc_id': doc.id, ...doc.data()!};
  }

  Future<Map<String, dynamic>?> getService(String serviceId) async {
    final doc = await firestore
        .collection('provider_services')
        .doc(serviceId)
        .get();
    if (!doc.exists) {
      return null;
    }
    return {'doc_id': doc.id, ...doc.data()!};
  }

  Stream<List<Map<String, dynamic>>> streamProviders({
    String? category,
    String searchText = '',
    bool activeOnly = false,
  }) {
    final normalizedSearch = searchText.trim().toLowerCase();
    final normalizedCategory = normalizeCategory(category);

    if (normalizedCategory.isEmpty || normalizedCategory == 'all') {
      Query<Map<String, dynamic>> query = firestore.collection('providers');
      if (activeOnly) {
        query = query.where('is_active', isEqualTo: true);
      }

      return query.snapshots().map((snapshot) {
        final providers = snapshot.docs
            .map((doc) => {'doc_id': doc.id, ...doc.data()})
            .toList();

        return _filterProvidersByText(providers, normalizedSearch);
      });
    }

    return firestore.collection('provider_services').snapshots().asyncMap((
      serviceSnapshot,
    ) async {
      final matchingProviderIds = serviceSnapshot.docs
          .where(
            (doc) => _serviceMatchesCategory(doc.data(), normalizedCategory),
          )
          .map((doc) => doc.data()['provider_uid']?.toString() ?? '')
          .where((id) => id.isNotEmpty)
          .toSet()
          .toList();

      if (matchingProviderIds.isEmpty) {
        return <Map<String, dynamic>>[];
      }

      final providers = <Map<String, dynamic>>[];
      for (final batch in _chunked(matchingProviderIds, 10)) {
        final providerQuery = await firestore
            .collection('providers')
            .where(FieldPath.documentId, whereIn: batch)
            .get();

        providers.addAll(
          providerQuery.docs.map((doc) => {'doc_id': doc.id, ...doc.data()}),
        );
      }

      final filtered = activeOnly
          ? providers
                .where((provider) => provider['is_active'] != false)
                .toList()
          : providers;

      return _filterProvidersByText(filtered, normalizedSearch);
    });
  }

  Stream<List<Map<String, dynamic>>> streamProviderServices(
    String providerUid, {
    String? category,
  }) {
    final normalizedCategory = normalizeCategory(category);

    return firestore
        .collection('provider_services')
        .where('provider_uid', isEqualTo: providerUid)
        .snapshots()
        .map((snapshot) {
          final services =
              snapshot.docs
                  .map((doc) => {'doc_id': doc.id, ...doc.data()})
                  .where((service) {
                    if (normalizedCategory.isEmpty ||
                        normalizedCategory == 'all') {
                      return true;
                    }
                    return _serviceMatchesCategory(service, normalizedCategory);
                  })
                  .toList()
                ..sort(
                  (a, b) => (a['name'] ?? '')
                      .toString()
                      .toLowerCase()
                      .compareTo((b['name'] ?? '').toString().toLowerCase()),
                );
          return services;
        });
  }

  Stream<List<Map<String, dynamic>>> streamCustomerBookings() {
    return firestore
        .collection('bookings')
        .where('customer_uid', isEqualTo: currentUid)
        .snapshots()
        .map(_sortBookings);
  }

  Stream<List<Map<String, dynamic>>> streamProviderBookings() {
    return firestore
        .collection('bookings')
        .where('provider_uid', isEqualTo: currentUid)
        .snapshots()
        .map(_sortBookings);
  }

  Stream<List<Map<String, dynamic>>> streamNotifications() {
    return firestore
        .collection('notifications')
        .where('user_uid', isEqualTo: currentUid)
        .snapshots()
        .map((snapshot) {
          final notifications =
              snapshot.docs
                  .map((doc) => {'doc_id': doc.id, ...doc.data()})
                  .toList()
                ..sort(
                  (a, b) => _timestampFromMap(
                    b,
                    'createdAt',
                  ).compareTo(_timestampFromMap(a, 'createdAt')),
                );
          return notifications;
        });
  }

  Future<void> syncCurrentDeviceToken(String token) async {
    final uid = currentUid;
    final normalizedToken = token.trim();
    if (uid.isEmpty || normalizedToken.isEmpty) {
      return;
    }

    final tokenPayload = <String, dynamic>{
      'fcm_token': normalizedToken,
      'fcm_tokens': FieldValue.arrayUnion([normalizedToken]),
      'notificationUpdatedAt': FieldValue.serverTimestamp(),
    };

    final existingUserDocs = await firestore
        .collection('users')
        .where('fcm_tokens', arrayContains: normalizedToken)
        .get();
    for (final doc in existingUserDocs.docs) {
      if (doc.id == uid) {
        continue;
      }
      await doc.reference.update({
        'fcm_tokens': FieldValue.arrayRemove([normalizedToken]),
      });
    }

    final existingProviderDocs = await firestore
        .collection('providers')
        .where('fcm_tokens', arrayContains: normalizedToken)
        .get();
    for (final doc in existingProviderDocs.docs) {
      if (doc.id == uid) {
        continue;
      }
      await doc.reference.update({
        'fcm_tokens': FieldValue.arrayRemove([normalizedToken]),
      });
    }

    await firestore
        .collection('users')
        .doc(uid)
        .set(tokenPayload, SetOptions(merge: true));

    final providerDoc = await firestore.collection('providers').doc(uid).get();
    if (providerDoc.exists) {
      await providerDoc.reference.set(tokenPayload, SetOptions(merge: true));
    }
  }

  Future<void> saveCustomerProfile({
    required String fullName,
    required String phone,
    String? profileImage,
  }) async {
    final uid = currentUid;
    if (uid.isEmpty) {
      return;
    }

    final payload = <String, dynamic>{
      'uid': uid,
      'full_name': fullName.trim(),
      'phone': phone.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (profileImage != null && profileImage.isNotEmpty) {
      payload['profile_image'] = profileImage;
    }

    await firestore
        .collection('users')
        .doc(uid)
        .set(payload, SetOptions(merge: true));

    await auth.currentUser?.updateDisplayName(fullName.trim());
  }

  Future<void> saveProviderProfile({
    required String shopName,
    required String ownerName,
    required String phone,
    required String address,
    required String description,
    String? shopImage,
    String? ownerImage,
  }) async {
    final uid = currentUid;
    if (uid.isEmpty) {
      return;
    }

    final payload = <String, dynamic>{
      'uid': uid,
      'shop_name': shopName.trim(),
      'owner_name': ownerName.trim(),
      'phone': phone.trim(),
      'address': address.trim(),
      'description': description.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (shopImage != null && shopImage.isNotEmpty) {
      payload['shop_image'] = shopImage;
    }
    if (ownerImage != null && ownerImage.isNotEmpty) {
      payload['owner_image'] = ownerImage;
    }

    await firestore
        .collection('providers')
        .doc(uid)
        .set(payload, SetOptions(merge: true));

    final userPayload = <String, dynamic>{
      'uid': uid,
      'full_name': ownerName.trim(),
      'phone': phone.trim(),
      'role': 'provider',
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (ownerImage != null && ownerImage.isNotEmpty) {
      userPayload['profile_image'] = ownerImage;
    }

    await firestore
        .collection('users')
        .doc(uid)
        .set(userPayload, SetOptions(merge: true));

    await auth.currentUser?.updateDisplayName(ownerName.trim());
  }

  Future<void> createBooking({
    required String providerUid,
    required String serviceId,
    required DateTime selectedDate,
    required String selectedTime,
    String notes = '',
  }) async {
    final customerUid = currentUid;
    if (customerUid.isEmpty) {
      throw Exception('Please log in to continue.');
    }

    final customerDoc = await firestore
        .collection('users')
        .doc(customerUid)
        .get();
    final providerDoc = await firestore
        .collection('providers')
        .doc(providerUid)
        .get();
    final serviceDoc = await firestore
        .collection('provider_services')
        .doc(serviceId)
        .get();

    if (!customerDoc.exists || !providerDoc.exists || !serviceDoc.exists) {
      throw Exception('Booking data is missing. Please refresh and try again.');
    }

    final customer = customerDoc.data()!;
    final provider = providerDoc.data()!;
    final service = serviceDoc.data()!;
    final scheduledAt = _combineDateAndTime(selectedDate, selectedTime);

    await firestore.collection('bookings').add({
      'customer_uid': customerUid,
      'customer_name': customer['full_name'] ?? 'Customer',
      'customer_email': customer['email'] ?? auth.currentUser?.email ?? '',
      'customer_phone': customer['phone'] ?? '',
      'provider_uid': providerUid,
      'provider_shop_name': provider['shop_name'] ?? 'Garage',
      'provider_shop_image': provider['shop_image'] ?? '',
      'service_id': serviceId,
      'service_name': service['name'] ?? 'Service',
      'service_category': service['category'] ?? '',
      'service_description': service['description'] ?? '',
      'service_price': _toDouble(service['price']),
      'service_duration': _toInt(service['duration']),
      'scheduledAt': Timestamp.fromDate(scheduledAt),
      'scheduled_date_label': _formatDateLabel(selectedDate),
      'scheduled_time': selectedTime,
      'notes': notes.trim(),
      'status': BookingStatus.pending,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateBookingStatus({
    required String bookingId,
    required String status,
  }) async {
    final bookingDoc = await firestore
        .collection('bookings')
        .doc(bookingId)
        .get();
    if (!bookingDoc.exists) {
      return;
    }

    final booking = bookingDoc.data()!;
    final normalizedStatus = status.trim().toLowerCase();
    final updatePayload = <String, dynamic>{
      'status': normalizedStatus,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (normalizedStatus == BookingStatus.confirmed) {
      updatePayload['confirmedAt'] = FieldValue.serverTimestamp();
    } else if (normalizedStatus == BookingStatus.rejected) {
      updatePayload['rejectedAt'] = FieldValue.serverTimestamp();
    } else if (normalizedStatus == BookingStatus.completed) {
      updatePayload['completedAt'] = FieldValue.serverTimestamp();
    }

    await firestore.collection('bookings').doc(bookingId).update(updatePayload);

    await _createBookingNotification(
      bookingId: bookingId,
      booking: booking,
      status: normalizedStatus,
    );
  }

  Future<void> markNotificationRead(String notificationId) async {
    await firestore.collection('notifications').doc(notificationId).update({
      'is_read': true,
    });
  }

  Future<void> _createBookingNotification({
    required String bookingId,
    required Map<String, dynamic> booking,
    required String status,
  }) async {
    final serviceName = (booking['service_name'] ?? 'service').toString();
    final shopName = (booking['provider_shop_name'] ?? 'your garage')
        .toString();
    final title = BookingStatus.notificationTitle(status);
    final message = switch (status) {
      BookingStatus.confirmed =>
        'Your $serviceName booking with $shopName has been confirmed.',
      BookingStatus.rejected =>
        'Your $serviceName booking with $shopName has been rejected. Please choose another slot or garage.',
      BookingStatus.completed =>
        '$shopName marked your $serviceName service as completed. Thank you for choosing Auto Care.',
      BookingStatus.cancelled =>
        'Your $serviceName booking with $shopName has been cancelled.',
      _ => 'Your $serviceName booking with $shopName has been updated.',
    };

    await firestore.collection('notifications').add({
      'user_uid': booking['customer_uid'],
      'booking_id': bookingId,
      'provider_uid': booking['provider_uid'],
      'title': title,
      'message': message,
      'type': status,
      'push_title': title,
      'push_body': message,
      'is_read': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  bool _serviceMatchesCategory(
    Map<String, dynamic> service,
    String normalizedCategory,
  ) {
    final storedCategory = normalizeCategory(service['category']?.toString());
    final storedKey = normalizeCategory(service['category_key']?.toString());
    return storedCategory == normalizedCategory ||
        storedKey == normalizedCategory;
  }

  List<Map<String, dynamic>> _filterProvidersByText(
    List<Map<String, dynamic>> providers,
    String normalizedSearch,
  ) {
    if (normalizedSearch.isEmpty) {
      providers.sort(
        (a, b) => (a['shop_name'] ?? '').toString().toLowerCase().compareTo(
          (b['shop_name'] ?? '').toString().toLowerCase(),
        ),
      );
      return providers;
    }

    final filtered =
        providers.where((provider) {
          final values = [
            provider['shop_name'],
            provider['description'],
            provider['address'],
            provider['owner_name'],
          ];

          return values.any(
            (value) =>
                value.toString().toLowerCase().contains(normalizedSearch),
          );
        }).toList()..sort(
          (a, b) => (a['shop_name'] ?? '').toString().toLowerCase().compareTo(
            (b['shop_name'] ?? '').toString().toLowerCase(),
          ),
        );
    return filtered;
  }

  List<Map<String, dynamic>> _sortBookings(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    final bookings =
        snapshot.docs.map((doc) => {'doc_id': doc.id, ...doc.data()}).toList()
          ..sort(
            (a, b) => _timestampFromMap(
              b,
              'scheduledAt',
            ).compareTo(_timestampFromMap(a, 'scheduledAt')),
          );
    return bookings;
  }

  DateTime _timestampFromMap(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is Timestamp) {
      return value.toDate();
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  List<List<String>> _chunked(List<String> items, int size) {
    final chunks = <List<String>>[];
    for (var index = 0; index < items.length; index += size) {
      final end = (index + size > items.length) ? items.length : index + size;
      chunks.add(items.sublist(index, end));
    }
    return chunks;
  }

  double _toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  DateTime _combineDateAndTime(DateTime date, String timeLabel) {
    final match = RegExp(
      r'(\d{1,2}):(\d{2})\s*(AM|PM)',
      caseSensitive: false,
    ).firstMatch(timeLabel);
    if (match == null) {
      return DateTime(date.year, date.month, date.day, 9);
    }

    var hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    final meridiem = match.group(3)!.toUpperCase();

    if (meridiem == 'PM' && hour != 12) {
      hour += 12;
    }
    if (meridiem == 'AM' && hour == 12) {
      hour = 0;
    }

    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  String _formatDateLabel(DateTime date) {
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
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

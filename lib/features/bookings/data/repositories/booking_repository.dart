import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/booking_model.dart';
import '../../../maps/domain/models/location_model.dart';

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository(FirebaseFirestore.instance);
});

class BookingRepository {
  final FirebaseFirestore _firestore;

  BookingRepository(this._firestore);

  // Creates a new booking request
  Future<void> createBooking(BookingModel booking) async {
    await _firestore.collection('bookings').doc(booking.id).set(booking.toMap());
  }

  // Updates booking status and assigns a provider if accepting
  Future<void> updateBookingStatus({
    required String bookingId,
    required BookingStatus status,
    String? providerId,
  }) async {
    final Map<String, dynamic> data = {
      'status': status.name,
      'updatedAt': DateTime.now().toIso8601String(),
    };
    
    if (providerId != null) {
      data['providerId'] = providerId;
    }

    await _firestore.collection('bookings').doc(bookingId).update(data);
  }

  // Updates the provider's live location during an active booking
  Future<void> updateProviderLocation(String bookingId, LocationModel location) async {
    await _firestore.collection('bookings').doc(bookingId).update({
      'providerLocation': location.toMap(),
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  // Stream pending requests for providers
  Stream<List<BookingModel>> streamPendingBookings() {
    return _firestore
        .collection('bookings')
        .where('status', isEqualTo: BookingStatus.requested.name)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BookingModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Stream customer's active booking (not completed or cancelled)
  Stream<BookingModel?> streamCustomerActiveBooking(String customerId) {
    return _firestore
        .collection('bookings')
        .where('customerId', isEqualTo: customerId)
        .where('status', whereNotIn: [
          BookingStatus.completed.name,
          BookingStatus.cancelled.name,
        ])
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        return BookingModel.fromMap(snapshot.docs.first.data(), snapshot.docs.first.id);
      }
      return null;
    });
  }

  // Stream provider's active booking (not completed or cancelled)
  Stream<BookingModel?> streamProviderActiveBooking(String providerId) {
    return _firestore
        .collection('bookings')
        .where('providerId', isEqualTo: providerId)
        .where('status', whereNotIn: [
          BookingStatus.completed.name,
          BookingStatus.cancelled.name,
        ])
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        return BookingModel.fromMap(snapshot.docs.first.data(), snapshot.docs.first.id);
      }
      return null;
    });
  }

  // Stream all bookings for a customer (History)
  Stream<List<BookingModel>> streamCustomerBookingsHistory(String customerId) {
    return _firestore
        .collection('bookings')
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BookingModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Stream all bookings for a provider (History)
  Stream<List<BookingModel>> streamProviderBookingsHistory(String providerId) {
    return _firestore
        .collection('bookings')
        .where('providerId', isEqualTo: providerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BookingModel.fromMap(doc.data(), doc.id))
            .toList());
  }
}

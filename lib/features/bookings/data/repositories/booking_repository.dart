import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/booking_model.dart';
import '../../../maps/domain/models/location_model.dart';

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository();
});

class BookingRepository {
  // In-Memory storage
  final List<BookingModel> _mockBookings = [];
  final _bookingsController = StreamController<List<BookingModel>>.broadcast();

  BookingRepository() {
    _emitUpdate();
  }

  void _emitUpdate() {
    _bookingsController.add(List.unmodifiable(_mockBookings));
  }

  Future<void> createBooking(BookingModel booking) async {
    _mockBookings.add(booking);
    _emitUpdate();
  }

  Future<void> updateBookingStatus({
    required String bookingId,
    required BookingStatus status,
    String? providerId,
  }) async {
    final index = _mockBookings.indexWhere((b) => b.id == bookingId);
    if (index != -1) {
      final existing = _mockBookings[index];
      _mockBookings[index] = existing.copyWith(
        status: status,
        providerId: providerId ?? existing.providerId,
        updatedAt: DateTime.now(),
      );
      _emitUpdate();
    }
  }

  Future<void> updateProviderLocation(String bookingId, LocationModel location) async {
    final index = _mockBookings.indexWhere((b) => b.id == bookingId);
    if (index != -1) {
      _mockBookings[index] = _mockBookings[index].copyWith(
        providerLocation: location,
        updatedAt: DateTime.now(),
      );
      _emitUpdate();
    }
  }

  Stream<List<BookingModel>> streamPendingBookings() async* {
    yield _mockBookings.where((b) => b.status == BookingStatus.requested).toList();
    yield* _bookingsController.stream.map((bookings) => 
        bookings.where((b) => b.status == BookingStatus.requested).toList());
  }

  Stream<BookingModel?> streamCustomerActiveBooking(String customerId) async* {
    BookingModel? getActive(List<BookingModel> bookings) {
      try {
        return bookings.firstWhere(
          (b) => b.customerId == customerId && 
                 b.status != BookingStatus.completed && 
                 b.status != BookingStatus.cancelled
        );
      } catch (e) {
        return null; // Not found
      }
    }
    yield getActive(_mockBookings);
    yield* _bookingsController.stream.map(getActive);
  }

  Stream<BookingModel?> streamProviderActiveBooking(String providerId) async* {
    BookingModel? getActive(List<BookingModel> bookings) {
      try {
        return bookings.firstWhere(
          (b) => b.providerId == providerId && 
                 b.status != BookingStatus.completed && 
                 b.status != BookingStatus.cancelled
        );
      } catch (e) {
        return null;
      }
    }
    yield getActive(_mockBookings);
    yield* _bookingsController.stream.map(getActive);
  }

  Stream<List<BookingModel>> streamCustomerBookingsHistory(String customerId) async* {
    List<BookingModel> getHistory(List<BookingModel> bookings) {
      final customerBookings = bookings.where((b) => b.customerId == customerId).toList();
      customerBookings.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return customerBookings;
    }
    yield getHistory(_mockBookings);
    yield* _bookingsController.stream.map(getHistory);
  }

  Stream<List<BookingModel>> streamProviderBookingsHistory(String providerId) async* {
    List<BookingModel> getHistory(List<BookingModel> bookings) {
      final providerBookings = bookings.where((b) => b.providerId == providerId).toList();
      providerBookings.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return providerBookings;
    }
    yield getHistory(_mockBookings);
    yield* _bookingsController.stream.map(getHistory);
  }
}

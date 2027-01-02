import 'dart:developer';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/repositories/booking_repository.dart';
import '../domain/models/booking_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../maps/domain/models/location_model.dart';

final pendingBookingsStreamProvider = StreamProvider<List<BookingModel>>((ref) {
  final repository = ref.watch(bookingRepositoryProvider);
  return repository.streamPendingBookings();
});

final customerActiveBookingStreamProvider = StreamProvider<BookingModel?>((ref) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null) return const Stream.empty();
  
  final repository = ref.watch(bookingRepositoryProvider);
  return repository.streamCustomerActiveBooking(user.id);
});

final providerActiveBookingStreamProvider = StreamProvider<BookingModel?>((ref) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null) return const Stream.empty();
  
  final repository = ref.watch(bookingRepositoryProvider);
  return repository.streamProviderActiveBooking(user.id);
});

final customerBookingsHistoryProvider = StreamProvider<List<BookingModel>>((ref) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null) return const Stream.empty();
  
  final repository = ref.watch(bookingRepositoryProvider);
  return repository.streamCustomerBookingsHistory(user.id);
});

final bookingNotifierProvider = StateNotifierProvider<BookingNotifier, AsyncValue<void>>((ref) {
  return BookingNotifier(ref);
});

class BookingNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;

  BookingNotifier(this._ref) : super(const AsyncValue.data(null));

  Future<void> requestService({
    required ServiceType type,
    required VehicleCategory vehicleCategory,
    required LocationModel pickup,
    required LocationModel destination,
    required double estimatedFare,
  }) async {
    state = const AsyncValue.loading();
    try {
      final user = _ref.read(currentUserProvider).value;
      if (user == null) throw Exception("User not found");

      final booking = BookingModel(
        id: const Uuid().v4(),
        customerId: user.id,
        status: BookingStatus.requested,
        pickupLocation: pickup,
        destinationLocation: destination,
        distance: 5.0, // Mock distance
        estimatedFare: estimatedFare,
        serviceType: type,
        vehicleCategory: vehicleCategory,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _ref.read(bookingRepositoryProvider).createBooking(booking);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> acceptBooking(String bookingId) async {
    state = const AsyncValue.loading();
    try {
      final user = _ref.read(currentUserProvider).value;
      if (user == null) throw Exception("User not found");

      await _ref.read(bookingRepositoryProvider).updateBookingStatus(
        bookingId: bookingId,
        status: BookingStatus.accepted,
        providerId: user.id,
      );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateStatus(String bookingId, BookingStatus newStatus) async {
    state = const AsyncValue.loading();
    try {
      await _ref.read(bookingRepositoryProvider).updateBookingStatus(
        bookingId: bookingId,
        status: newStatus,
      );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateProviderLocation(String bookingId, LocationModel location) async {
    try {
      await _ref.read(bookingRepositoryProvider).updateProviderLocation(
        bookingId,
        location,
      );
    } catch (e) {
      // Don't update state to error for background location updates to avoid UI jank
      log("Failed to update provider location: $e");
    }
  }
}

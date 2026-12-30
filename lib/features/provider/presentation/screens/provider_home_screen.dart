import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/glass_button.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../maps/presentation/widgets/custom_map_widget.dart';
import '../../../maps/providers/location_provider.dart';
import '../../../bookings/providers/booking_provider.dart';
import '../../../bookings/domain/models/booking_model.dart';
import '../../../bookings/presentation/widgets/active_booking_card.dart';

class ProviderHomeScreen extends ConsumerStatefulWidget {
  const ProviderHomeScreen({super.key});

  @override
  ConsumerState<ProviderHomeScreen> createState() => _ProviderHomeScreenState();
}

class _ProviderHomeScreenState extends ConsumerState<ProviderHomeScreen> {
  bool _isOnline = false;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).value;
    final activeBookingAsync = ref.watch(providerActiveBookingStreamProvider);
    final pendingBookingsAsync = ref.watch(pendingBookingsStreamProvider);
    
    // Automatically sync location if there's an active booking that requires it
    ref.listen(locationStreamProvider, (previous, next) {
      if (_isOnline && next.value != null) {
        final activeBooking = activeBookingAsync.valueOrNull;
        if (activeBooking != null && 
            (activeBooking.status == BookingStatus.accepted || 
             activeBooking.status == BookingStatus.enRoute || 
             activeBooking.status == BookingStatus.inProgress)) {
          ref.read(bookingNotifierProvider.notifier).updateProviderLocation(
            activeBooking.id, 
            next.value!
          );
        }
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text('Driver: ${user?.name ?? 'User'}'),
        actions: [
          Row(
            children: [
              Text(_isOnline ? 'ONLINE' : 'OFFLINE', 
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _isOnline ? Colors.green : Colors.grey,
                ),
              ),
              Switch(
                value: _isOnline,
                activeThumbColor: Colors.green,
                onChanged: (val) {
                  setState(() {
                    _isOnline = val;
                  });
                },
              ),
            ],
          )
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF8FAFC), Color(0xFFE2E8F0)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            Row(
              children: [
                Expanded(
                  child: GlassCard(
                    child: Column(
                      children: [
                        const Text('Today\'s Earnings', style: TextStyle(color: Colors.grey)),
                        const SizedBox(height: 8),
                        Text('\$0.00', style: Theme.of(context).textTheme.headlineMedium),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: GlassCard(
                    child: Column(
                      children: [
                        const Text('Completed Jobs', style: TextStyle(color: Colors.grey)),
                        const SizedBox(height: 8),
                        Text('0', style: Theme.of(context).textTheme.headlineMedium),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Placeholder for Google Map tracking
            GlassCard(
              height: 200,
              padding: EdgeInsets.zero,
              child: const ClipRRect(
                borderRadius: BorderRadius.all(Radius.circular(16)),
                child: CustomMapWidget(),
              ),
            ),
            const SizedBox(height: 24),
            
            activeBookingAsync.when(
              data: (booking) {
                if (booking != null) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Active Booking',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      ActiveBookingCard(booking: booking, isProvider: true),
                    ],
                  );
                }

                // If no active booking, show pending requests
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Incoming Requests',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    if (!_isOnline)
                      const GlassCard(
                        child: Center(
                          child: Text('Go online to receive ride and delivery requests.'),
                        ),
                      )
                    else
                      pendingBookingsAsync.when(
                        data: (bookings) {
                          if (bookings.isEmpty) {
                            return const GlassCard(
                              child: Center(
                                child: Text('Searching for nearby requests...'),
                              ),
                            );
                          }
                          return Column(
                            children: bookings.map((b) => _buildRequestCard(b, ref)).toList(),
                          );
                        },
                        loading: () => const Center(child: CircularProgressIndicator()),
                        error: (e, st) => Text('Error loading requests: $e'),
                      ),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Text('Error loading active booking: $e'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestCard(BookingModel booking, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  booking.serviceType == ServiceType.ride ? 'Ride Request' : 'Delivery Request',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                Text(
                  '\$${booking.estimatedFare.toStringAsFixed(2)}',
                  style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('${booking.distance.toStringAsFixed(1)} km away'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: GlassButton(
                    text: 'Accept',
                    onPressed: () {
                      ref.read(bookingNotifierProvider.notifier).acceptBooking(booking.id);
                    },
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

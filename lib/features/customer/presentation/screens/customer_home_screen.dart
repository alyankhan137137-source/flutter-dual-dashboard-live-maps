import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../maps/presentation/widgets/custom_map_widget.dart';
import '../../../maps/providers/location_provider.dart';
import '../../../bookings/providers/booking_provider.dart';
import '../../../bookings/domain/models/booking_model.dart';
import '../../../bookings/presentation/widgets/active_booking_card.dart';

class CustomerHomeScreen extends ConsumerWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    final activeBookingAsync = ref.watch(customerActiveBookingStreamProvider);
    final currentLocation = ref.watch(currentLocationProvider).value;

    Set<Marker> extraMarkers = {};
    if (activeBookingAsync.valueOrNull?.providerLocation != null) {
      final pLoc = activeBookingAsync.valueOrNull!.providerLocation!;
      extraMarkers.add(
        Marker(
          markerId: const MarkerId('provider_location'),
          position: LatLng(pLoc.latitude, pLoc.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(title: 'Provider Location'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome, ${user?.name ?? 'User'}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {},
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
            // Placeholder for Google Map
            GlassCard(
              height: 250,
              padding: EdgeInsets.zero,
              child: Stack(
                children: [
                  CustomMapWidget(
                    extraMarkers: extraMarkers,
                  ),
                  Positioned(
                    bottom: 16,
                    left: 16,
                    right: 16,
                    child: GlassCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const Icon(Icons.location_on, color: Colors.blueAccent),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Where to?',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.search),
                            onPressed: () {},
                          )
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Show Active Booking if it exists
            activeBookingAsync.when(
              data: (booking) {
                if (booking != null) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 24.0),
                    child: ActiveBookingCard(booking: booking, isProvider: false),
                  );
                }
                
                // Else show service selection
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Our Services',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: GlassCard(
                            onTap: () {
                              if (currentLocation != null) {
                                ref.read(bookingNotifierProvider.notifier).requestService(
                                  type: ServiceType.ride,
                                  pickup: currentLocation,
                                  destination: currentLocation, // Mock destination for Phase 5
                                );
                              }
                            },
                            child: const Column(
                              children: [
                                Icon(Icons.directions_car, size: 48, color: Colors.indigo),
                                SizedBox(height: 8),
                                Text('Ride', style: TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: GlassCard(
                            onTap: () {
                              if (currentLocation != null) {
                                ref.read(bookingNotifierProvider.notifier).requestService(
                                  type: ServiceType.delivery,
                                  pickup: currentLocation,
                                  destination: currentLocation, // Mock destination
                                );
                              }
                            },
                            child: const Column(
                              children: [
                                Icon(Icons.local_shipping, size: 48, color: Colors.teal),
                                SizedBox(height: 8),
                                Text('Delivery', style: TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Text('Error: $e'),
            ),
            
            const SizedBox(height: 24),
            const Text(
              'Recent Bookings',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const GlassCard(
              child: Center(child: Text('No recent bookings.')),
            )
          ],
        ),
      ),
    );
  }
}

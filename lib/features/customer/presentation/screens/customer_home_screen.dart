import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../maps/presentation/widgets/custom_map_widget.dart';
import '../../../maps/providers/location_provider.dart';
import '../../../bookings/providers/booking_provider.dart';
import '../../../bookings/domain/models/booking_model.dart';
import '../../../bookings/presentation/widgets/active_booking_card.dart';
import '../../../bookings/presentation/widgets/service_selection_sheet.dart';

class CustomerHomeScreen extends ConsumerWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    final activeBookingAsync = ref.watch(customerActiveBookingStreamProvider);
    final currentLocation = ref.watch(currentLocationProvider).value;

    List<Marker> extraMarkers = [];
    if (activeBookingAsync.valueOrNull?.providerLocation != null) {
      final pLoc = activeBookingAsync.valueOrNull!.providerLocation!;
      extraMarkers.add(
        Marker(
          width: 40.0,
          height: 40.0,
          point: LatLng(pLoc.latitude, pLoc.longitude),
          child: const Icon(
            Icons.directions_car,
            color: Colors.redAccent,
            size: 30,
          ),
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
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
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
          activeBookingAsync.when(
            data: (booking) {
              if (booking != null) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 24.0),
                  child: ActiveBookingCard(booking: booking, isProvider: false),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Request Service',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  GlassCard(
                    onTap: () {
                      if (currentLocation != null) {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (ctx) => ServiceSelectionSheet(
                            pickup: currentLocation,
                            destination: currentLocation,
                          ),
                        );
                      }
                    },
                    padding: const EdgeInsets.all(24),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_circle_outline, size: 32),
                        SizedBox(width: 16),
                        Text('Book a Ride or Delivery', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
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
          ),
        ],
      ),
    );
  }
}

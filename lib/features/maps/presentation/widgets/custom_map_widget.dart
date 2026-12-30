import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../domain/models/location_model.dart';
import '../../providers/location_provider.dart';

class CustomMapWidget extends ConsumerStatefulWidget {
  final Set<Marker>? extraMarkers;
  final Set<Polyline>? polylines;
  final bool showUserLocation;
  
  const CustomMapWidget({
    super.key,
    this.extraMarkers,
    this.polylines,
    this.showUserLocation = true,
  });

  @override
  ConsumerState<CustomMapWidget> createState() => _CustomMapWidgetState();
}

class _CustomMapWidgetState extends ConsumerState<CustomMapWidget> {
  GoogleMapController? _mapController;

  @override
  Widget build(BuildContext context) {
    final currentLocationAsync = ref.watch(currentLocationProvider);
    final locationStreamAsync = ref.watch(locationStreamProvider);

    return currentLocationAsync.when(
      data: (initialLocation) {
        if (initialLocation == null) {
          return const Center(
            child: Text('Location permission denied or unavailable.'),
          );
        }

        // Live location update via stream
        LocationModel? liveLocation;
        if (widget.showUserLocation) {
          liveLocation = locationStreamAsync.valueOrNull;
          
          if (liveLocation != null && _mapController != null) {
            // Optional: animate camera to follow user
            // _mapController!.animateCamera(CameraUpdate.newLatLng(
            //   LatLng(liveLocation.latitude, liveLocation.longitude)
            // ));
          }
        }

        final targetLatLng = liveLocation != null 
            ? LatLng(liveLocation.latitude, liveLocation.longitude)
            : LatLng(initialLocation.latitude, initialLocation.longitude);

        final Set<Marker> allMarkers = {};
        
        if (widget.showUserLocation) {
          allMarkers.add(
            Marker(
              markerId: const MarkerId('current_location'),
              position: targetLatLng,
              infoWindow: const InfoWindow(title: 'You are here'),
            ),
          );
        }

        if (widget.extraMarkers != null) {
          allMarkers.addAll(widget.extraMarkers!);
        }

        return GoogleMap(
          initialCameraPosition: CameraPosition(
            target: targetLatLng,
            zoom: 15.0,
          ),
          myLocationEnabled: false, // Custom implementation instead
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,
          markers: allMarkers,
          polylines: widget.polylines ?? {},
          onMapCreated: (controller) {
            _mapController = controller;
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text('Error loading map: $e')),
    );
  }
}

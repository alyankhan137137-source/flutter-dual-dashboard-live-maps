import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../providers/location_provider.dart';

class CustomMapWidget extends ConsumerStatefulWidget {
  final List<Marker>? extraMarkers;
  final List<Polyline>? polylines;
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
  final MapController _mapController = MapController();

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
        LatLng targetLatLng = LatLng(initialLocation.latitude, initialLocation.longitude);
        if (widget.showUserLocation) {
          final liveLocation = locationStreamAsync.valueOrNull;
          if (liveLocation != null) {
            targetLatLng = LatLng(liveLocation.latitude, liveLocation.longitude);
          }
        }

        final List<Marker> allMarkers = [];
        
        if (widget.showUserLocation) {
          allMarkers.add(
            Marker(
              width: 40.0,
              height: 40.0,
              point: targetLatLng,
              child: const Icon(
                Icons.my_location,
                color: Colors.blueAccent,
                size: 30,
              ),
            ),
          );
        }

        if (widget.extraMarkers != null) {
          allMarkers.addAll(widget.extraMarkers!);
        }

        return FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: targetLatLng,
            initialZoom: 15.0,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.swift_ride_tracker',
            ),
            if (widget.polylines != null && widget.polylines!.isNotEmpty)
              PolylineLayer(
                polylines: widget.polylines!,
              ),
            MarkerLayer(
              markers: allMarkers,
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text('Error loading map: $e')),
    );
  }
}

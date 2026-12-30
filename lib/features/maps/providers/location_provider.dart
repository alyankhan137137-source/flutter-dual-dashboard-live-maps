import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/location_repository.dart';
import '../domain/models/location_model.dart';

// Stream provider that listens to live location updates
final locationStreamProvider = StreamProvider<LocationModel>((ref) {
  final repository = ref.watch(locationRepositoryProvider);
  return repository.getLocationStream();
});

// Future provider for one-off location fetching (e.g. initial load)
final currentLocationProvider = FutureProvider<LocationModel?>((ref) async {
  final repository = ref.watch(locationRepositoryProvider);
  return repository.getCurrentLocation();
});

// State notifier to explicitly hold and update a location selected by the user
final selectedLocationProvider = StateNotifierProvider<SelectedLocationNotifier, LocationModel?>((ref) {
  return SelectedLocationNotifier();
});

class SelectedLocationNotifier extends StateNotifier<LocationModel?> {
  SelectedLocationNotifier() : super(null);

  void setLocation(LocationModel location) {
    state = location;
  }
}

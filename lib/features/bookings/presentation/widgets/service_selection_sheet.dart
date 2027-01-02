import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/glass_button.dart';
import '../../domain/models/booking_model.dart';
import '../../providers/booking_provider.dart';
import '../../../maps/domain/models/location_model.dart';

class ServiceSelectionSheet extends ConsumerStatefulWidget {
  final LocationModel pickup;
  final LocationModel destination;
  
  const ServiceSelectionSheet({
    super.key,
    required this.pickup,
    required this.destination,
  });

  @override
  ConsumerState<ServiceSelectionSheet> createState() => _ServiceSelectionSheetState();
}

class _ServiceSelectionSheetState extends ConsumerState<ServiceSelectionSheet> {
  ServiceType _selectedType = ServiceType.ride;
  VehicleCategory _selectedCategory = VehicleCategory.standard;

  double _calculateFare() {
    double base = 10.0;
    if (_selectedType == ServiceType.delivery) {
      if (_selectedCategory == VehicleCategory.bike) return 8.0;
      if (_selectedCategory == VehicleCategory.van) return 25.0;
      return 15.0;
    } else {
      if (_selectedCategory == VehicleCategory.premium) return 25.0;
      if (_selectedCategory == VehicleCategory.xl) return 35.0;
      return 15.0; // Standard ride
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Service',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Text('Ride'),
                    selected: _selectedType == ServiceType.ride,
                    onSelected: (val) {
                      if (val) {
                        setState(() {
                          _selectedType = ServiceType.ride;
                          _selectedCategory = VehicleCategory.standard;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ChoiceChip(
                    label: const Text('Delivery'),
                    selected: _selectedType == ServiceType.delivery,
                    onSelected: (val) {
                      if (val) {
                        setState(() {
                          _selectedType = ServiceType.delivery;
                          _selectedCategory = VehicleCategory.bike;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Available Options',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (_selectedType == ServiceType.ride) ...[
              _buildOptionCard(VehicleCategory.standard, 'Standard', '4 seats', 15.0, Icons.directions_car),
              _buildOptionCard(VehicleCategory.premium, 'Premium', 'Luxury vehicles', 25.0, Icons.car_rental),
              _buildOptionCard(VehicleCategory.xl, 'XL', 'Up to 6 seats', 35.0, Icons.airport_shuttle),
            ] else ...[
              _buildOptionCard(VehicleCategory.bike, 'Bike', 'Small parcels', 8.0, Icons.two_wheeler),
              _buildOptionCard(VehicleCategory.standard, 'Car', 'Medium boxes', 15.0, Icons.directions_car),
              _buildOptionCard(VehicleCategory.van, 'Van', 'Large items', 25.0, Icons.local_shipping),
            ],
            const SizedBox(height: 24),
            GlassButton(
              text: 'Confirm (\$${_calculateFare().toStringAsFixed(2)})',
              onPressed: () {
                ref.read(bookingNotifierProvider.notifier).requestService(
                  type: _selectedType,
                  vehicleCategory: _selectedCategory,
                  pickup: widget.pickup,
                  destination: widget.destination,
                  estimatedFare: _calculateFare(),
                );
                Navigator.pop(context);
              },
            )
          ],
        ),
      ),
    );
  }

  Widget _buildOptionCard(VehicleCategory category, String title, String subtitle, double fare, IconData icon) {
    final isSelected = _selectedCategory == category;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: GlassCard(
        onTap: () {
          setState(() {
            _selectedCategory = category;
          });
        },
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(icon, size: 32, color: isSelected ? Colors.blueAccent : Colors.grey),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            Text('\$${fare.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(width: 12),
            if (isSelected) const Icon(Icons.check_circle, color: Colors.green)
          ],
        ),
      ),
    );
  }
}

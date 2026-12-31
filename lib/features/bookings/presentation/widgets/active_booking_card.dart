import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/glass_button.dart';
import '../../domain/models/booking_model.dart';
import '../../providers/booking_provider.dart';

class ActiveBookingCard extends ConsumerWidget {
  final BookingModel booking;
  final bool isProvider;

  const ActiveBookingCard({
    super.key,
    required this.booking,
    required this.isProvider,
  });

  String _getStatusText(BookingStatus status) {
    switch (status) {
      case BookingStatus.requested: return "Looking for providers...";
      case BookingStatus.accepted: return "Provider is on the way";
      case BookingStatus.enRoute: return "Provider en route to pickup";
      case BookingStatus.arrived: return "Provider has arrived";
      case BookingStatus.inProgress: return "Service in progress";
      case BookingStatus.paymentPending: return "Awaiting payment";
      default: return status.name;
    }
  }

  Widget _getStatusIcon(BookingStatus status) {
    IconData iconData;
    switch (status) {
      case BookingStatus.requested: iconData = Icons.search; break;
      case BookingStatus.accepted: iconData = Icons.check_circle_outline; break;
      case BookingStatus.enRoute: iconData = Icons.directions_car; break;
      case BookingStatus.arrived: iconData = Icons.location_on; break;
      case BookingStatus.inProgress: iconData = Icons.play_circle_outline; break;
      case BookingStatus.paymentPending: iconData = Icons.payment; break;
      default: iconData = Icons.info_outline;
    }
    return Icon(iconData, size: 16, color: Colors.blueAccent);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(bookingNotifierProvider.notifier);

    return GlassCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                booking.serviceType == ServiceType.ride ? 'Ride Active' : 'Delivery Active',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.blueAccent.withValues(alpha: 0.1),
                  border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.3)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _getStatusIcon(booking.status),
                    const SizedBox(width: 6),
                    Text(
                      _getStatusText(booking.status),
                      style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 16),
          if (isProvider) ...[
            _buildProviderActions(booking.status, booking.id, notifier),
          ] else ...[
            if (booking.status == BookingStatus.requested)
              TextButton(
                onPressed: () => notifier.updateStatus(booking.id, BookingStatus.cancelled),
                child: const Text('Cancel Request', style: TextStyle(color: Colors.red)),
              ),
            if (booking.status == BookingStatus.paymentPending)
              GlassButton(
                text: 'Proceed to Checkout',
                onPressed: () {
                  context.push('/checkout', extra: booking);
                },
              )
          ]
        ],
      ),
    );
  }

  Widget _buildProviderActions(BookingStatus status, String id, BookingNotifier notifier) {
    switch (status) {
      case BookingStatus.accepted:
        return GlassButton(
          text: 'Mark as En Route',
          onPressed: () => notifier.updateStatus(id, BookingStatus.enRoute),
        );
      case BookingStatus.enRoute:
        return GlassButton(
          text: 'Mark as Arrived',
          onPressed: () => notifier.updateStatus(id, BookingStatus.arrived),
        );
      case BookingStatus.arrived:
        return GlassButton(
          text: 'Start Service',
          onPressed: () => notifier.updateStatus(id, BookingStatus.inProgress),
        );
      case BookingStatus.inProgress:
        return GlassButton(
          text: 'Complete Service',
          onPressed: () => notifier.updateStatus(id, BookingStatus.paymentPending),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

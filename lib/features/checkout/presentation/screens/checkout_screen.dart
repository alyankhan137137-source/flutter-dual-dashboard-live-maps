import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/glass_button.dart';
import '../../../bookings/domain/models/booking_model.dart';
import '../../../bookings/providers/booking_provider.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  final BookingModel booking;
  const CheckoutScreen({super.key, required this.booking});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  String _selectedPaymentMethod = 'digital';
  bool _isProcessing = false;

  void _processPayment() async {
    setState(() {
      _isProcessing = true;
    });

    // Simulate payment gateway processing delay
    await Future.delayed(const Duration(seconds: 2));

    try {
      await ref.read(bookingNotifierProvider.notifier).updateStatus(
        widget.booking.id, 
        BookingStatus.completed
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment Successful! Thank you for using Swift Ride Tracker.')),
        );
        // Pop back to home after successful payment
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Payment failed: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final double serviceFee = widget.booking.estimatedFare * 0.15;
    final double totalAmount = widget.booking.estimatedFare + serviceFee;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF8FAFC), Color(0xFFE2E8F0)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            const Text(
              'Booking Summary',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                children: [
                  _buildSummaryRow('Base Fare', '\$${widget.booking.estimatedFare.toStringAsFixed(2)}'),
                  const SizedBox(height: 8),
                  _buildSummaryRow('Service Fee', '\$${serviceFee.toStringAsFixed(2)}'),
                  const Divider(height: 32),
                  _buildSummaryRow(
                    'Total Amount', 
                    '\$${totalAmount.toStringAsFixed(2)}', 
                    isTotal: true
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Payment Method',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            GlassCard(
              onTap: () {
                setState(() => _selectedPaymentMethod = 'digital');
              },
              padding: const EdgeInsets.all(8),
              child: ListTile(
                leading: const Icon(Icons.credit_card, color: Colors.blueAccent),
                title: const Text('Credit/Debit Card (Mock)'),
                trailing: _selectedPaymentMethod == 'digital' 
                    ? const Icon(Icons.check_circle, color: Colors.green) 
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              onTap: () {
                setState(() => _selectedPaymentMethod = 'cash');
              },
              padding: const EdgeInsets.all(8),
              child: ListTile(
                leading: const Icon(Icons.money, color: Colors.green),
                title: const Text('Cash'),
                trailing: _selectedPaymentMethod == 'cash' 
                    ? const Icon(Icons.check_circle, color: Colors.green) 
                    : null,
              ),
            ),
            const SizedBox(height: 48),
            GlassButton(
              text: _selectedPaymentMethod == 'cash' ? 'Confirm Cash Payment' : 'Pay Now',
              isLoading: _isProcessing,
              onPressed: _processPayment,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 18 : 16,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 20 : 16,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? Colors.blueAccent : null,
          ),
        ),
      ],
    );
  }
}

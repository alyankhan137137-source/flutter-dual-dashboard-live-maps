import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../domain/models/user_model.dart';
import '../../providers/auth_provider.dart';

class RoleSelectionScreen extends ConsumerWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose Your Role')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'How would you like to use Swift Ride Tracker?',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            GlassCard(
              onTap: () {
                ref.read(authNotifierProvider.notifier).selectRole(UserRole.customer);
              },
              padding: const EdgeInsets.all(24),
              child: const Row(
                children: [
                  Icon(Icons.person, size: 48, color: Colors.blueAccent),
                  SizedBox(width: 24),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('I need a ride/delivery',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text('Book rides and delivery services.'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            GlassCard(
              onTap: () {
                ref.read(authNotifierProvider.notifier).selectRole(UserRole.provider);
              },
              padding: const EdgeInsets.all(24),
              child: const Row(
                children: [
                  Icon(Icons.local_taxi, size: 48, color: Colors.purpleAccent),
                  SizedBox(width: 24),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('I want to provide services',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text('Earn money by driving or delivering.'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/glass_button.dart';
import '../../providers/auth_provider.dart';

class CustomerOnboardingScreen extends ConsumerWidget {
  const CustomerOnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Customer Setup')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person_pin_circle, size: 80, color: Colors.blueAccent),
            const SizedBox(height: 24),
            const Text(
              'Welcome, Customer!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Just a few more details to set up your profile...',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            GlassButton(
              text: 'Complete Setup',
              onPressed: () {
                ref.read(authNotifierProvider.notifier).completeOnboarding();
              },
            ),
          ],
        ),
      ),
    );
  }
}

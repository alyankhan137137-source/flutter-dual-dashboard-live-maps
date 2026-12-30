import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/glass_button.dart';
import '../../providers/auth_provider.dart';

class ProviderOnboardingScreen extends ConsumerWidget {
  const ProviderOnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Provider Setup')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.drive_eta, size: 80, color: Colors.purpleAccent),
            const SizedBox(height: 24),
            const Text(
              'Welcome, Provider!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Please add your vehicle details to start accepting requests.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            // We would have forms here for vehicle info.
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

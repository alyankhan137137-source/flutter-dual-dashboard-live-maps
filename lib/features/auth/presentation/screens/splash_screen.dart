import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Hero(
              tag: 'app_logo',
              child: Image.asset(
                'assets/images/logo.png',
                width: 120,
                height: 120,
                // Invert logo for dark mode if it's a black PNG
                color: isDark ? Colors.white : Colors.black, 
              ),
            )
            .animate()
            .scale(duration: 600.ms, curve: Curves.easeOutBack)
            .fadeIn(duration: 400.ms),
            
            const SizedBox(height: 24),
            
            const Text(
              'Swift Ride',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.0,
              ),
            )
            .animate()
            .slideY(begin: 0.5, duration: 500.ms, curve: Curves.easeOutQuad, delay: 200.ms)
            .fadeIn(delay: 200.ms),
            
            const SizedBox(height: 48),
            
            const CircularProgressIndicator(
              strokeWidth: 2,
            )
            .animate()
            .fadeIn(delay: 600.ms),
          ],
        ),
      ),
    );
  }
}

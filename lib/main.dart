import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// // Firebase Core & Messaging removed for offline mock mode
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Firebase initialization removed

  runApp(
    const ProviderScope(
      child: SwiftRideTrackerApp(),
    ),
  );
}
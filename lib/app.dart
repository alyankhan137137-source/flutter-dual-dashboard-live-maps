import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/routing/app_router.dart';
// import 'features/notifications/services/fcm_service.dart';

class SwiftRideTrackerApp extends ConsumerStatefulWidget {
  const SwiftRideTrackerApp({super.key});

  @override
  ConsumerState<SwiftRideTrackerApp> createState() => _SwiftRideTrackerAppState();
}

class _SwiftRideTrackerAppState extends ConsumerState<SwiftRideTrackerApp> {
  
  @override
  void initState() {
    super.initState();
    // Initialize notifications when app starts (delay slightly to ensure Firebase is ready)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // In a real environment with Firebase configured, uncomment this:
      // ref.read(fcmServiceProvider).initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: 'Swift Ride Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}


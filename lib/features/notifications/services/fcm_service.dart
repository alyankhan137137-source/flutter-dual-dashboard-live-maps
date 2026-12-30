import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'local_notification_service.dart';
import '../../auth/providers/auth_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:developer';

final fcmServiceProvider = Provider<FCMService>((ref) {
  final localNotificationService = ref.watch(localNotificationServiceProvider);
  return FCMService(localNotificationService, ref);
});

class FCMService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final LocalNotificationService _localNotificationService;
  final Ref _ref;

  FCMService(this._localNotificationService, this._ref);

  Future<void> initialize() async {
    // Request permission (mostly for iOS)
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      log('User granted permission');
      
      // Initialize local notifications
      await _localNotificationService.initialize();

      // Update token in Firestore
      await _updateFCMToken();

      // Listen to token refresh
      _messaging.onTokenRefresh.listen((newToken) {
         _saveTokenToFirestore(newToken);
      });

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        log('Got a message whilst in the foreground!');
        log('Message data: ${message.data}');

        if (message.notification != null) {
          _localNotificationService.showNotification(
            id: message.hashCode,
            title: message.notification!.title ?? 'New Notification',
            body: message.notification!.body ?? '',
            payload: message.data['route'], // For navigation
          );
        }
      });
      
      // Setup handling of interaction when app is in background/terminated
      setupInteractedMessage();
      
    } else {
      log('User declined or has not accepted permission');
    }
  }

  Future<void> setupInteractedMessage() async {
    // Get any messages which caused the application to open from
    // a terminated state.
    RemoteMessage? initialMessage = await _messaging.getInitialMessage();

    if (initialMessage != null) {
      _handleMessage(initialMessage);
    }

    // Also handle any interaction when the app is in the background via a
    // Stream listener
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessage);
  }
  
  void _handleMessage(RemoteMessage message) {
    // e.g., if (message.data['type'] == 'booking') { router.go('/booking') }
    log('Message interacted! ${message.data}');
  }

  Future<void> _updateFCMToken() async {
    try {
      String? token = await _messaging.getToken();
      if (token != null) {
        await _saveTokenToFirestore(token);
      }
    } catch (e) {
      log("Error fetching FCM token: $e");
    }
  }

  Future<void> _saveTokenToFirestore(String token) async {
    final user = _ref.read(currentUserProvider).value;
    if (user != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.id)
          .update({'fcmToken': token});
    }
  }
}

// Global background handler (Must be a top-level function)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // If you're going to use other Firebase services in the background, such as Firestore,
  // make sure you call `initializeApp` before using other Firebase services.
  log("Handling a background message: ${message.messageId}");
}

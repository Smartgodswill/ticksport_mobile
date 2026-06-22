import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/dio_client.dart';
import '../constants/api_constants.dart';
import '../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../features/auth/presentation/providers/auth_state.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  final service = NotificationService(ref);
  
  // Listen to auth state changes to register FCM token when user logs in.
  ref.listen<AuthState>(authNotifierProvider, (previous, next) {
    if (next.status == AuthStatus.authenticated && next.user != null) {
      service.registerNotifications();
    }
  });

  return service;
});

class NotificationService {
  final Ref _ref;
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  bool _initialized = false;
  bool _registered = false;

  NotificationService(this._ref);

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    try {
      // Foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('FCM Foreground: ${message.notification?.title}');
      });

      // Notification tap while app is in background
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint('FCM Opened: ${message.data}');
        _handleNotificationClick(message);
      });

      // App launched from a terminated-state notification tap
      final initialMessage = await _fcm.getInitialMessage();
      if (initialMessage != null) {
        debugPrint('FCM Initial: ${initialMessage.data}');
        _handleNotificationClick(initialMessage);
      }

      // Token refresh
      _fcm.onTokenRefresh.listen(_uploadTokenToBackend);
    } catch (e) {
      debugPrint('FCM init error: $e');
    }
  }

  Future<void> registerNotifications() async {
    if (_registered) return;
    _registered = true;
    try {
      final settings = await _fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        debugPrint('FCM permission granted.');
        final token = await _fcm.getToken();
        if (token != null) await _uploadTokenToBackend(token);
        await _fcm.subscribeToTopic('news');
        await _fcm.subscribeToTopic('matches');
        await _fcm.subscribeToTopic('all_users');
      } else {
        debugPrint('FCM permission denied.');
      }
    } catch (e) {
      debugPrint('FCM registerNotifications error: $e');
    }
  }

  Future<void> _uploadTokenToBackend(String token) async {
    final authState = _ref.read(authNotifierProvider);
    if (authState.status != AuthStatus.authenticated) {
      debugPrint('FCM Skip token upload - User not authenticated.');
      return;
    }

    try {
      final dio = _ref.read(dioClientProvider);
      await dio.post(
        ApiConstants.registerFcmToken,
        data: {'token': token},
      );
      debugPrint('FCM Token successfully uploaded to backend.');
    } catch (e) {
      debugPrint('FCM Error uploading token to backend: $e');
    }
  }

  void _handleNotificationClick(RemoteMessage message) {
    // Redirection can be handled here in the future if desired
  }
}


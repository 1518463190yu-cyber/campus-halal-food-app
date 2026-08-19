/// notification_service.dart
/// Handles Firebase Cloud Messaging (FCM) push notifications.
/// Configures permissions, token management, foreground/background handlers,
/// and local notification display.

import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_service.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final FirebaseMessaging _messaging = FirebaseService.messaging;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  // Callback for notification tap
  static void Function(String? payload)? onNotificationTap;

  // ---------------------------------------------------------------------------
  // Initialize
  // ---------------------------------------------------------------------------
  Future<void> initialize() async {
    if (_initialized) return;

    // Request permission
    await _requestPermission();

    // Setup local notifications for foreground display
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (onNotificationTap != null && response.payload != null) {
          onNotificationTap!(response.payload);
        }
      },
    );

    // Create Android notification channel
    await _createAndroidChannel();

    // Set foreground notification presentation
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // Set foreground message handler
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Set background message handler (must be top-level function)
    FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);

    _initialized = true;
  }

  // ---------------------------------------------------------------------------
  // Request Permission
  // ---------------------------------------------------------------------------
  Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      // Permission granted
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      // Provisional permission granted
    }
  }

  // ---------------------------------------------------------------------------
  // Create Android Notification Channel
  // ---------------------------------------------------------------------------
  Future<void> _createAndroidChannel() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'campus_food_orders',
      'Order Notifications',
      description: 'Notifications for order status updates',
      importance: Importance.high,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    // Promotional notifications channel
    const AndroidNotificationChannel promoChannel =
        AndroidNotificationChannel(
      'campus_food_promo',
      'Promotions & Rewards',
      description: 'Notifications for coupons and reward updates',
      importance: Importance.default,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(promoChannel);
  }

  // ---------------------------------------------------------------------------
  // FCM Token Management
  // ---------------------------------------------------------------------------
  Future<String?> getToken() async {
    return await _messaging.getToken();
  }

  Future<void> saveTokenToUser(String userId) async {
    final token = await _messaging.getToken();
    if (token != null) {
      await FirebaseService.usersRef.doc(userId).update({
        'fcmToken': token,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> onTokenRefresh(String userId) async {
    _messaging.onTokenRefresh.listen((token) {
      FirebaseService.usersRef.doc(userId).update({
        'fcmToken': token,
      });
    });
  }

  // ---------------------------------------------------------------------------
  // Subscribe to Topics
  // ---------------------------------------------------------------------------
  Future<void> subscribeToCampus(String campusId) async {
    await _messaging.subscribeToTopic('campus_$campusId');
  }

  Future<void> subscribeToStall(String stallId) async {
    await _messaging.subscribeToTopic('stall_$stallId');
  }

  Future<void> unsubscribeFromStall(String stallId) async {
    await _messaging.unsubscribeFromTopic('stall_$stallId');
  }

  Future<void> subscribeToPromotions() async {
    await _messaging.subscribeToTopic('promotions');
  }

  // ---------------------------------------------------------------------------
  // Foreground Message Handler
  // ---------------------------------------------------------------------------
  void _handleForegroundMessage(RemoteMessage message) {
    final notification = message.notification;
    final android = message.notification?.android;

    if (notification != null && android != null) {
      _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            android.channelId ?? 'campus_food_orders',
            'Order Notifications',
            icon: '@mipmap/ic_launcher',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: jsonEncode(message.data),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Send Local Notification
  // ---------------------------------------------------------------------------
  Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
    String channelId = 'campus_food_orders',
  }) async {
    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      channelId,
      channelId == 'campus_food_promo'
          ? 'Promotions & Rewards'
          : 'Order Notifications',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    await _localNotifications.show(
      title.hashCode,
      title,
      body,
      NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      ),
      payload: payload,
    );
  }

  // ---------------------------------------------------------------------------
  // Store notification to Firestore
  // ---------------------------------------------------------------------------
  Future<void> storeNotification({
    required String userId,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    await FirebaseService.notificationsRef.add({
      'userId': userId,
      'title': title,
      'body': body,
      'data': data ?? {},
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ---------------------------------------------------------------------------
  // Get initial message (app launched from notification)
  // ---------------------------------------------------------------------------
  Future<RemoteMessage?> getInitialMessage() async {
    return await _messaging.getInitialMessage();
  }
}

// ---------------------------------------------------------------------------
// Background Message Handler (must be top-level)
// ---------------------------------------------------------------------------
@pragma('vm:entry-point')
Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {
  // Handle background messages here
  // Cannot use plugins that interact with UI
}

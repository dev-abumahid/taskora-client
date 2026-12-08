import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:service_marketplace_au_frontend/routing/mobile_router.dart';

// Top level function for background messages
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Ensure Firebase is initialized
  await Firebase.initializeApp();
  if (kDebugMode) {
    print("Handling a background message: ${message.messageId}");
  }
}

class PushNotificationService {
  PushNotificationService._();
  static final PushNotificationService instance = PushNotificationService._();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;

    try {
      // 1. Request permissions for iOS and Web
      await _requestPermissions();

      // 2. Configure local notifications for foreground messages
      await _setupLocalNotifications();

      // 3. Setup message handlers
      _setupMessageHandlers();

      // 4. Get FCM Token
      await getAndSaveToken();

      _isInitialized = true;
    } catch (e) {
      if (kDebugMode) {
        print('Error initializing PushNotificationService: $e');
      }
    }
  }

  Future<void> _requestPermissions() async {
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (kDebugMode) {
      print('User granted permission: ${settings.authorizationStatus}');
    }
  }

  Future<void> _setupLocalNotifications() async {
    // Only initialize local notifications for Android/iOS, not web
    if (kIsWeb) return;

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        );

    final InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsDarwin,
        );

    await _localNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (kDebugMode) {
          print('Notification clicked: ${response.payload}');
        }
        if (response.payload != null && !kIsWeb) {
          try {
            final data = jsonDecode(response.payload!);
            if (data['type'] == 'new_message' &&
                data['conversationId'] != null) {
              mobileRouter.push(
                '/general-conversation/${data['conversationId']}',
              );
            }
          } catch (e) {
            if (kDebugMode) print('Error parsing payload: $e');
          }
        }
      },
    );

    // Create a high importance channel for Android
    if (defaultTargetPlatform == TargetPlatform.android) {
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        'high_importance_channel', // id
        'High Importance Notifications', // title
        description:
            'This channel is used for important notifications.', // description
        importance: Importance.max,
      );

      await _localNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(channel);
    }
  }

  void _setupMessageHandlers() {
    // Foreground messaging
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('Got a message whilst in the foreground!');
        print('Message data: ${message.data}');
      }

      if (message.notification != null) {
        if (kDebugMode) {
          print(
            'Message also contained a notification: ${message.notification}',
          );
        }
        _showLocalNotification(message);
      }
    });

    // When the app is opened from a background state
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('A new onMessageOpenedApp event was published!');
      }
      if (!kIsWeb && message.data['type'] == 'new_message') {
        final conversationId = message.data['conversationId'];
        if (conversationId != null) {
          mobileRouter.push('/general-conversation/$conversationId');
        }
      }
    });
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    if (kIsWeb) return; // Web uses service worker for notifications

    RemoteNotification? notification = message.notification;
    if (notification != null) {
      await _localNotificationsPlugin.show(
        id: notification.hashCode,
        title: notification.title,
        body: notification.body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'high_importance_channel', // Must match the channel ID created above
            'High Importance Notifications',
            channelDescription:
                'This channel is used for important notifications.',
            icon: '@mipmap/ic_launcher',
            importance: Importance.max,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: jsonEncode(message.data), // Pass data to click handler
      );
    }
  }

  Future<String?> getAndSaveToken() async {
    try {
      // For Web, a VAPID key (Web Push certificate) is required.
      // Generate one in Firebase Console → Project Settings → Cloud Messaging
      // → Web configuration → Generate key pair, then paste it below.
      const String vapidKey =
          'BHZYmLRz-f6xbKyGFRYh8A2n26UqtcWVN_qdrbbPZGdO24NWvddKINR0aQKUgesDpC4srHQ0k8Coh1vVWiYixOw'; // ← Replace with your VAPID key
      String? token = await _firebaseMessaging.getToken(
        vapidKey: kIsWeb ? vapidKey : null,
      );
      if (kDebugMode) {
        print("FCM Token: $token");
      }

      // TODO: Save token to your backend or Supabase user metadata here

      // Listen to token refresh
      _firebaseMessaging.onTokenRefresh.listen((newToken) {
        if (kDebugMode) {
          print("FCM Token Refreshed: $newToken");
        }
        // TODO: Update token in your backend
      });

      return token;
    } catch (e) {
      if (kDebugMode) {
        print("Failed to get FCM token: $e");
      }
      return null;
    }
  }
}

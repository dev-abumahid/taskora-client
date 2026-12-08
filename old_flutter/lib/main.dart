import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/http_overrides.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:service_marketplace_au_frontend/app/mobile_app.dart';

import 'package:service_marketplace_au_frontend/app/web_app_stub.dart'
    if (dart.library.html) 'package:service_marketplace_au_frontend/app/web_app.dart';
import 'package:service_marketplace_au_frontend/core/config/supabase_config.dart';
import 'package:service_marketplace_au_frontend/core/services/auth_listener_service.dart';
import 'package:service_marketplace_au_frontend/core/services/push_notification_service.dart';
import 'package:service_marketplace_au_frontend/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS)) {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
  }

  if (kDebugMode && !kIsWeb) {
    HttpOverrides.global = MyHttpOverrides();
  }

  // Attempt to load .env if present (e.g. during local development).
  // In production builds, variables are securely baked in via --dart-define-from-file=.env
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // Graceful fallback when .env is not shipped as a public asset
  }

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.anonKey,
  );

  try {
    // Initialize Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Mobile-only setup (Background messaging throws on Web)
    if (!kIsWeb) {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      await PushNotificationService.instance.init();
    } else {
      // Optional: Web-specific FCM initialization if needed
      await PushNotificationService.instance.init();
    }
  } catch (e) {
    if (kDebugMode) {
      print('Firebase init error: $e');
    }
  }

  runApp(const ProviderScope(child: RootApp()));

  // Wait until the Flutter widget tree and native plugins are attached before
  // the auth listener can persist the current session.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    AuthListenerService.instance.init();
  });
}

class RootApp extends StatelessWidget {
  const RootApp({super.key});

  @override
  Widget build(BuildContext context) {
    return kIsWeb ? const WebApp() : const MobileApp();
  }
}

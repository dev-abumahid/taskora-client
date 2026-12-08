import 'dart:developer';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';

class FcmService {
  FcmService({FirebaseMessaging? firebaseMessaging})
    : _firebaseMessaging = firebaseMessaging ?? FirebaseMessaging.instance;

  final FirebaseMessaging _firebaseMessaging;

  /// Returns FCM token for Android devices.
  Future<String?> getFcmToken() async {
    if (!Platform.isAndroid) return null;

    try {
      final token = await _firebaseMessaging.getToken();
      log('$runtimeType: @getFcmToken => $token');

      return token;
    } catch (e) {
      log('$runtimeType: @getFcmToken => $e');
      return null;
    }
  }

  /// Returns APNs token for iOS devices.
  Future<String?> getAPNsToken() async {
    if (!Platform.isIOS) return null;

    try {
      final token = await _firebaseMessaging.getAPNSToken();
      log('$runtimeType: @getAPNsToken => $token');

      return token;
    } catch (e) {
      log('$runtimeType: @getAPNsToken => $e');
      return null;
    }
  }

  /// Returns platform-specific token:
  /// - Android -> FCM Token
  /// - iOS -> APNs Token
  Future<String?> getToken() async {
    if (Platform.isAndroid) {
      return getFcmToken();
    }

    if (Platform.isIOS) {
      return getAPNsToken();
    }

    return null;
  }
}

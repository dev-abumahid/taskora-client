import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Snapshot of device security settings relevant to release-mode restrictions.
class DeviceSecurityStatus {
  final bool developerModeEnabled;
  final bool usbDebuggingEnabled;
  final bool isRooted;

  const DeviceSecurityStatus({
    required this.developerModeEnabled,
    required this.usbDebuggingEnabled,
    this.isRooted = false,
  });

  static const safe = DeviceSecurityStatus(
    developerModeEnabled: false,
    usbDebuggingEnabled: false,
    isRooted: false,
  );

  bool get isRestricted =>
      isRooted || developerModeEnabled || usbDebuggingEnabled;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeviceSecurityStatus &&
          developerModeEnabled == other.developerModeEnabled &&
          usbDebuggingEnabled == other.usbDebuggingEnabled &&
          isRooted == other.isRooted;

  @override
  int get hashCode =>
      Object.hash(developerModeEnabled, usbDebuggingEnabled, isRooted);
}

/// Checks Android Root status, Developer Mode, and USB Debugging in release
/// builds and opens device Developer Options when requested.
class DeviceSecurityService {
  static const MethodChannel _defaultChannel = MethodChannel(
    'au.com.taskoraservices.mobile/security',
  );

  final MethodChannel _channel;
  final bool _enforceRestriction;

  DeviceSecurityService({MethodChannel? channel, bool? enforceRestriction})
    : _channel = channel ?? _defaultChannel,
      _enforceRestriction =
          enforceRestriction ??
          (kReleaseMode &&
              !kIsWeb &&
              defaultTargetPlatform == TargetPlatform.android);

  bool get isEnforced => _enforceRestriction;

  /// Returns [DeviceSecurityStatus.safe] in debug/profile/web/non-Android
  /// builds so local development is never blocked.
  Future<DeviceSecurityStatus> checkStatus() async {
    if (!_enforceRestriction) {
      return DeviceSecurityStatus.safe;
    }

    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'getSecurityStatus',
      );
      if (result == null) return DeviceSecurityStatus.safe;

      return DeviceSecurityStatus(
        developerModeEnabled: result['developerModeEnabled'] == true,
        usbDebuggingEnabled: result['usbDebuggingEnabled'] == true,
        isRooted: result['isRooted'] == true,
      );
    } on PlatformException {
      return DeviceSecurityStatus.safe;
    } on MissingPluginException {
      return DeviceSecurityStatus.safe;
    }
  }

  /// Navigates directly to Android Developer Options (with a Settings fallback).
  Future<bool> openDeveloperSettings() async {
    try {
      final opened = await _channel.invokeMethod<bool>('openDeveloperSettings');
      return opened ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Exits the application cleanly on Android.
  Future<void> exitApp() async {
    await SystemNavigator.pop();
  }
}

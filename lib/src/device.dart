import 'package:flutter/services.dart';

/// Native Android helpers via platform channel (no extra packages):
/// device IANA time zone and one-time location for prayer times.
/// Location is read once when the user taps "Allow location" and stored
/// only on the phone — no tracking, nothing is sent anywhere.
class DeviceService {
  static const _channel = MethodChannel('hilalwake/device');

  /// e.g. "Asia/Karachi", "Europe/London". Null if unavailable.
  Future<String?> timeZoneId() async {
    try {
      return await _channel.invokeMethod<String>('timeZoneId');
    } catch (_) {
      return null;
    }
  }

  /// Set this window's screen brightness (0.05-1.0), or pass null to go
  /// back to the system brightness. Used by Quran reading options.
  Future<void> setBrightness(double? value) async {
    try {
      await _channel.invokeMethod<void>('setBrightness', {'value': value});
    } catch (_) {
      // Brightness is best-effort; never break reading over it.
    }
  }

  /// Play the full recorded azan (2 min 34 s) inside the app, e.g. from
  /// Settings "Listen to azan". Returns true if playback started.
  Future<bool> playAzan() async {
    try {
      return await _channel.invokeMethod<bool>('playAzan') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Stop azan playback started with [playAzan].
  Future<void> stopAzan() async {
    try {
      await _channel.invokeMethod<void>('stopAzan');
    } catch (_) {}
  }

  Future<bool> isAzanPlaying() async {
    try {
      return await _channel.invokeMethod<bool>('isAzanPlaying') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Save the latest dates/times for the Android home-screen widget and
  /// ask Android to refresh it.
  Future<void> updateHomeWidget(Map<String, String> data) async {
    try {
      await _channel.invokeMethod<void>('updateWidget', data);
    } catch (_) {
      // Widget is best-effort; never break the app over it.
    }
  }

  /// Ask Android (12+) to pin the HilalWake widget to the home screen.
  /// Returns true when the system pin dialog was shown.
  Future<bool> requestPinWidget() async {
    try {
      return await _channel.invokeMethod<bool>('requestPinWidget') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Ask location permission and return coordinates, or null if the user
  /// declines / location is off / no fix is available. Native side uses
  /// last-known location or actively requests a fix (~10s); the extra
  /// Dart-side timeout guarantees the UI never hangs forever.
  Future<({double lat, double lng})?> requestLocation() async {
    try {
      final result = await _channel
          .invokeMapMethod<String, dynamic>('requestLocation')
          .timeout(const Duration(seconds: 20), onTimeout: () => null);
      if (result == null) return null;
      final lat = (result['lat'] as num?)?.toDouble();
      final lng = (result['lng'] as num?)?.toDouble();
      if (lat == null || lng == null) return null;
      return (lat: lat, lng: lng);
    } catch (_) {
      return null;
    }
  }
}

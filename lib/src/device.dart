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

import 'package:flutter/services.dart';

/// Native Android helpers via platform channel (no extra packages):
/// device IANA time zone and one-time location for prayer times.
/// Location is read once when the user taps "Allow location" and stored
/// only on the phone — no tracking, nothing is sent anywhere.
class DeviceService {
  static const _channel = MethodChannel('hilalwake/device');
  static const _compassChannel = EventChannel('hilalwake/compass');

  /// Open the Android share sheet with plain [text] (used for the
  /// backup export: the user can send it to WhatsApp/Drive/notes).
  /// Returns false when the share sheet could not be opened, so the
  /// UI can fall back to copy-to-clipboard.
  Future<bool> shareText(String text, {String? subject}) async {
    try {
      return await _channel.invokeMethod<bool>('shareText', {
            'text': text,
            'subject': subject,
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// Save [text] into a real file the user picks (Android file
  /// picker). Returns 'saved', 'cancelled' or 'error'.
  Future<String> saveBackupFile(String text, String fileName) async {
    try {
      return await _channel.invokeMethod<String>('saveBackupFile', {
            'text': text,
            'fileName': fileName,
          }) ??
          'error';
    } catch (_) {
      return 'error';
    }
  }

  /// Let the user pick a backup file and read its text. Status is
  /// 'ok' (text present), 'cancelled' or 'error' (unreadable / too
  /// large) — the UI validates the text itself before importing.
  Future<({String status, String? text})> openBackupFile() async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'openBackupFile',
      );
      if (result == null) return (status: 'error', text: null);
      return (
        status: result['status'] as String? ?? 'error',
        text: result['text'] as String?,
      );
    } catch (_) {
      return (status: 'error', text: null);
    }
  }

  /// True when Android battery optimization is off for this app
  /// (azan alarms are safe from the battery saver), false when it is
  /// on, null when the state could not be read.
  Future<bool?> isIgnoringBatteryOptimizations() async {
    try {
      return await _channel.invokeMethod<bool>(
        'isIgnoringBatteryOptimizations',
      );
    } catch (_) {
      return null;
    }
  }

  /// Open the phone's battery-optimization settings so the user can
  /// set HilalWake to unrestricted. False when no settings page
  /// could be opened.
  Future<bool> openBatterySettings() async {
    try {
      return await _channel.invokeMethod<bool>('openBatterySettings') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Open the phone's exact-alarm permission page for HilalWake
  /// (Android 12+ "Alarms & reminders"), falling back to the app's
  /// system settings page. Native fallback for when the
  /// notifications plugin cannot open that page. False when no
  /// settings page could be opened at all.
  Future<bool> openExactAlarmSettings() async {
    try {
      return await _channel.invokeMethod<bool>('openExactAlarmSettings') ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// Compass heading in degrees (0 = north, clockwise), from the
  /// phone's rotation-vector / accelerometer+magnetometer sensors,
  /// with the sensor accuracy (Android SensorManager status:
  /// 0 unreliable, 1 low, 2 medium, 3 high) for calibration hints.
  /// Emits null when the phone has no compass sensor; errors are
  /// swallowed into a null so the Qibla page can show its static
  /// degree + arrow fallback instead of crashing.
  Stream<({double heading, int accuracy})?> compassHeadingStream() {
    return _compassChannel
        .receiveBroadcastStream()
        .map((event) {
          if (event is Map) {
            final heading = (event['heading'] as num?)?.toDouble();
            if (heading == null) return null;
            return (
              heading: heading,
              accuracy: (event['accuracy'] as num?)?.toInt() ?? 3,
            );
          }
          return null;
        })
        .handleError((Object _) => null);
  }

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

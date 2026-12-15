import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'prayer_logic.dart';
import 'store.dart';

/// Azan alarms as local notifications with the recorded azan sound.
///
/// Sound: "Beautiful adhan" by Adam-synagda, CC0 1.0 public domain
/// (Wikimedia Commons), bundled at res/raw/azan.ogg (2 min 34 s).
/// Android plays the notification sound; how much of the full recording
/// is heard depends on the phone (some phones cut notification sounds
/// short). The full azan can always be heard/stopped in Settings via
/// "Listen to azan". Fajr uses the same recording (no license-safe
/// Fajr-specific recording with "as-salatu khayrun minan nawm" was
/// available).
class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  // New channel id (v2): notification channel sound is immutable once a
  // channel exists, so the azan sound needs a fresh channel on phones
  // that already have the old default-sound channel.
  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'hilalwake_azan_v2',
      'Azan & Ramadan alarms',
      channelDescription:
          'Prayer azan alarms, Sehri wake-up and Iftar alarms',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('azan'),
      audioAttributesUsage: AudioAttributesUsage.alarm,
      enableVibration: true,
      category: AndroidNotificationCategory.alarm,
    ),
  );

  Future<void> init() async {
    if (_ready) return;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(
      settings: const InitializationSettings(android: android),
    );
    _ready = true;
  }

  Future<bool> requestPermissions() async {
    await init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final granted = await android?.requestNotificationsPermission() ?? false;
    // NOTE: do not request exact-alarm permission here. That opens a
    // system settings page and blocks onboarding. Scheduling falls back
    // to inexact alarms when exact is not granted; Settings offers an
    // explicit "Alarm permission" option (requestExactAlarmPermission).
    return granted;
  }

  Future<bool> canExact() async {
    await init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    try {
      return await android?.canScheduleExactNotifications() ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Settings-only: opens the system exact-alarm permission page so azan
  /// alarms ring exactly on time. Never called during onboarding.
  Future<void> requestExactAlarmPermission() async {
    await init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    try {
      await android?.requestExactAlarmsPermission();
    } catch (_) {}
  }

  /// Schedule the next 7 days: azan alarm for every prayer the user has
  /// switched on (master + per-prayer), plus in Ramadan the Sehri
  /// wake-up alarm (user-chosen minutes before Sehri ends, if enabled)
  /// and the Iftar azan at Maghrib (follows the Maghrib toggle).
  Future<void> scheduleAll(AppStore store) async {
    await init();
    await _plugin.cancelAll();
    if (!store.notifications) return;
    final exact = await canExact();
    final mode = exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    final city = store.city;
    final location = tz.getLocation(city.timeZone);
    final urdu = store.language == 'ur';

    var id = 2000;
    final now = DateTime.now().toUtc();
    for (var day = 0; day < 7; day++) {
      final instant = now.add(Duration(days: day));
      final dayPrayers = prayersFor(city, instant, store.method, store.madhab);
      final localDay = tz.TZDateTime.from(instant, location);
      final ramadan = isRamadanDay(
        store.ramadanMode,
        localDay.year,
        localDay.month,
        localDay.day,
      );

      Future<void> schedule(
        tz.TZDateTime at,
        String title,
        String body,
      ) async {
        if (!at.isAfter(now)) return;
        await _plugin.zonedSchedule(
          id: id++,
          title: title,
          body: body,
          scheduledDate: at,
          notificationDetails: _details,
          androidScheduleMode: mode,
        );
      }

      for (final entry in dayPrayers.times.entries) {
        if (!shouldScheduleAzan(
          masterEnabled: store.azanEnabled,
          disabledPrayers: store.azanOffPrayers,
          prayer: entry.key,
        )) {
          continue;
        }
        final isMaghrib = entry.key == 'Maghrib';
        final isFajr = entry.key == 'Fajr';
        final title = ramadan && isMaghrib
            ? (urdu ? 'Iftar ka waqt — Azan' : 'Iftar time — Azan')
            : ramadan && isFajr
            ? (urdu ? 'Sehri khatam / Fajr Azan' : 'Sehri ends / Fajr Azan')
            : (urdu ? '${entry.key} Azan ka waqt' : '${entry.key} Azan time');
        await schedule(
          entry.value,
          title,
          '${entry.key} — ${city.label}',
        );
      }

      if (ramadan && store.azanEnabled && store.sehriWakeEnabled) {
        // Wake-up alarm before Sehri ends (user-chosen offset).
        final minutes = store.sehriWakeMinutes;
        await schedule(
          dayPrayers.sehriWakeAlarmAt(minutes),
          urdu ? 'Sehri ke liye uth jayein' : 'Wake up for Sehri',
          urdu
              ? 'Sehri khatam honay mein $minutes minute reh gaye hain.'
              : 'Sehri ends in $minutes minutes.',
        );
      }
    }
  }
}

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'prayer_logic.dart';
import 'store.dart';

/// Azan reminders as local notifications.
///
/// Limitation (honest): there is no bundled recorded Azan audio file yet
/// (a license-safe recording still needs to be added), so alarms use the
/// phone's default notification sound with high importance + vibration.
class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'hilalwake_azan',
      'Azan & Ramadan alarms',
      channelDescription:
          'Prayer azan reminders, Sehri wake-up and Iftar alarms',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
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
    // system settings page and blocks onboarding. Scheduling already
    // falls back to inexact alarms when exact is not granted
    // (see scheduleAll / _canExact).
    return granted;
  }

  Future<bool> _canExact() async {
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

  /// Schedule the next 7 days: every prayer azan reminder, plus in Ramadan
  /// a wake-up alarm 1 hour before Sehri ends and an Iftar azan alarm at
  /// Maghrib.
  Future<void> scheduleAll(AppStore store) async {
    await init();
    await _plugin.cancelAll();
    if (!store.notifications) return;
    final exact = await _canExact();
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
        if (entry.key == 'Sunrise') continue;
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

      if (ramadan) {
        // Wake-up alarm one hour before Sehri ends.
        await schedule(
          dayPrayers.sehriWakeAlarm,
          urdu ? 'Sehri ke liye uth jayein' : 'Wake up for Sehri',
          urdu
              ? 'Sehri khatam honay mein 1 ghanta reh gaya hai.'
              : 'Sehri ends in 1 hour.',
        );
      }
    }
  }
}

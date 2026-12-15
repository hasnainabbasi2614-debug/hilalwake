import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'nafl_logic.dart';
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
      channelDescription: 'Prayer azan alarms, Sehri wake-up and Iftar alarms',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('azan'),
      audioAttributesUsage: AudioAttributesUsage.alarm,
      enableVibration: true,
      category: AndroidNotificationCategory.alarm,
    ),
  );

  /// Gentle reminder channel (default sound) for night-before nafl
  /// reminders — the full azan is only for prayer/Sehri/Iftar alarms.
  static const _reminderDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'hilalwake_reminders_v1',
      'Reminders',
      channelDescription: 'Nafl fast and worship reminders',
      importance: Importance.high,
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

    // Collect everything first, then schedule in parallel: awaiting ~50
    // platform calls one by one made app start/settings changes slow.
    final jobs = <Future<void>>[];
    var id = 2000;
    final now = DateTime.now().toUtc();
    void schedule(
      tz.TZDateTime at,
      String title,
      String body, {
      bool reminder = false,
    }) {
      if (!at.isAfter(now)) return;
      jobs.add(
        _plugin.zonedSchedule(
          id: id++,
          title: title,
          body: body,
          scheduledDate: at,
          notificationDetails: reminder ? _reminderDetails : _details,
          androidScheduleMode: mode,
        ),
      );
    }

    for (var day = 0; day < 7; day++) {
      final instant = now.add(Duration(days: day));
      final dayPrayers = prayersFor(city, instant, store.method, store.madhab);
      final localDay = tz.TZDateTime.from(instant, location);
      final hijri = hijriFromGregorian(
        localDay.year,
        localDay.month,
        localDay.day,
      );
      final ramadan = isRamadanDay(
        store.ramadanMode,
        localDay.year,
        localDay.month,
        localDay.day,
      );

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
        // Ramadan Iftar azan has its own switch in the Ramadan tab.
        if (ramadan && isMaghrib && !store.iftarAzanEnabled) continue;
        final title = ramadan && isMaghrib
            ? (urdu ? 'Iftar ka waqt — Azan' : 'Iftar time — Azan')
            : ramadan && isFajr
            ? (urdu ? 'Sehri khatam / Fajr Azan' : 'Sehri ends / Fajr Azan')
            : (urdu ? '${entry.key} Azan ka waqt' : '${entry.key} Azan time');
        schedule(entry.value, title, '${entry.key} — ${city.label}');
      }

      if (ramadan && store.sehriWakeEnabled) {
        // Wake-up alarm before Sehri ends (user-chosen offset). It is
        // independent of the master azan switch: it must ring in Ramadan.
        final minutes = clampSehriWakeMinutes(store.sehriWakeMinutes);
        schedule(
          dayPrayers.sehriWakeAlarmAt(minutes),
          urdu ? 'Sehri ke liye uth jayein' : 'Wake up for Sehri',
          urdu
              ? 'Sehri khatam honay mein $minutes minute reh gaye hain.'
              : 'Sehri ends in $minutes minutes.',
        );
      }

      if (ramadan && store.taraweehEnabled) {
        schedule(
          dayPrayers.times['Isha']!.add(
            Duration(minutes: store.taraweehDelayMinutes),
          ),
          urdu ? 'Taraweeh ka waqt' : 'Taraweeh time',
          urdu
              ? 'Isha ke ${store.taraweehDelayMinutes} minute baad Taraweeh.'
              : 'Taraweeh ${store.taraweehDelayMinutes} minutes after Isha.',
        );
      }

      // Nafli roze reminders (PREMIUM): night-before reminder at
      // Maghrib and a Sehri alarm on the fast day, only for the fast
      // types the user switched on. Prohibited days (Eid/Tashreeq)
      // and Ramadan days never produce nafl types, so no reminder
      // can land on them.
      final naflTypes = naflTypesOn(
        DateTime(localDay.year, localDay.month, localDay.day),
        dawudAnchor: store.dawudAnchor,
      );
      if (shouldScheduleNaflReminder(
        premiumUnlocked: store.premiumUnlocked,
        enabledTypeIds: store.naflReminderTypes,
        dayTypes: naflTypes,
      )) {
        if (store.naflSehriAlarm) {
          final minutes = clampSehriWakeMinutes(store.sehriWakeMinutes);
          schedule(
            dayPrayers.sehriWakeAlarmAt(minutes),
            urdu ? 'Nafli rozay ki Sehri' : 'Sehri for nafl fast',
            urdu
                ? 'Aaj nafli roza hai. Sehri khatam honay mein '
                      '$minutes minute reh gaye hain.'
                : 'Today is a nafl fast. Sehri ends in $minutes minutes.',
          );
        }
        if (store.naflNightBeforeReminder && day > 0) {
          final previous = prayersFor(
            city,
            instant.subtract(const Duration(days: 1)),
            store.method,
            store.madhab,
          );
          schedule(
            previous.maghrib,
            urdu ? 'Kal nafli roza hai' : 'Nafl fast tomorrow',
            urdu
                ? 'Kal nafli roza hai — Sehri ki tayyari kar lein.'
                : 'Tomorrow is a nafl fast — prepare for Sehri.',
            reminder: true,
          );
        }
      }

      if (store.laylatulQadrReminder && isLaylatulQadrEve(hijri)) {
        schedule(
          dayPrayers.maghrib,
          urdu ? 'Laylatul Qadr ki raat shuru' : 'Laylatul Qadr night begins',
          urdu
              ? 'Aaj ${hijri.day + 1}vi raat hai — ibadat mein guzarein.'
              : 'Tonight is the ${hijri.day + 1}th night — spend it in worship.',
        );
      }
    }
    await Future.wait(jobs);
  }
}

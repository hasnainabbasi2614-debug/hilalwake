import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'device.dart';
import 'ibadat_logic.dart';
import 'nafl_logic.dart';
import 'prayer_logic.dart';
import 'store.dart';

/// How many days ahead azan/Sehri/Iftar/nafl alarms are scheduled.
///
/// 30 days means alarms keep ringing for a month even if the app is
/// never opened (the plugin's boot receiver restores them after a
/// reboot). Worst case per day is 10 alarms (5 azan + Sehri wake-up +
/// Taraweeh + nafl Sehri + nafl night-before + Laylatul Qadr), so a
/// full horizon is ~301 notifications including the refresh reminder —
/// under Android's per-app scheduled-alarm ceiling and under
/// [alarmMaxScheduledNotifications]. No background-work package is
/// used (none was available offline); instead a gentle "open the app"
/// reminder is scheduled 5 days before the horizon runs out, and
/// opening/tapping/resuming the app re-schedules a fresh horizon.
const alarmScheduleHorizonDays = 30;

/// Day offset of the refresh reminder (5 days before alarms run out).
/// Every app open cancels and re-schedules everything, so this only
/// ever fires if the app has not been opened for ~25 days.
const alarmRefreshReminderDayOffset = alarmScheduleHorizonDays - 5;

/// Hard cap on scheduled notifications; nearest alarms win if hit.
const alarmMaxScheduledNotifications = 480;

/// Notification ids are deterministic: base + dayOffset * 16 + slot,
/// so re-scheduling can never create duplicates with drifting ids.
const alarmNotificationIdBase = 2000;
const alarmSlotsPerDay = 16;

/// One alarm kind within a day; [slotIndex] is its id slot (0-15).
enum AlarmSlot {
  fajr(0),
  dhuhr(1),
  asr(2),
  maghrib(3),
  isha(4),
  sehriWake(5),
  taraweeh(6),
  naflSehri(7),
  naflNightBefore(8),
  laylatulQadr(9),
  ibadatWakeRepeat1(10),
  quranRevision(11),
  qazaReminder(12),
  ibadatWakeRepeat2(13),
  ibadatWakeRepeat3(14),
  refreshReminder(15);

  const AlarmSlot(this.slotIndex);
  final int slotIndex;
}

int alarmNotificationId(int dayOffset, AlarmSlot slot) =>
    alarmNotificationIdBase + dayOffset * alarmSlotsPerDay + slot.slotIndex;

AlarmSlot? alarmSlotForPrayer(String prayer) => switch (prayer) {
  'Fajr' => AlarmSlot.fajr,
  'Dhuhr' => AlarmSlot.dhuhr,
  'Asr' => AlarmSlot.asr,
  'Maghrib' => AlarmSlot.maghrib,
  'Isha' => AlarmSlot.isha,
  _ => null,
};

/// Worst-case number of notifications for a horizon (10/day + reminder).
int estimateMaxAlarmNotifications([
  int horizonDays = alarmScheduleHorizonDays,
]) => horizonDays * 15 + 1;

/// Instant until which alarms are covered when scheduled at [nowUtc].
DateTime alarmHorizonEnd(
  DateTime nowUtc, {
  int horizonDays = alarmScheduleHorizonDays,
}) => nowUtc.add(Duration(days: horizonDays));

/// Should alarms be re-scheduled now? True when nothing is scheduled
/// or the horizon ends within [minAhead] (default a week), so a resume
/// or notification tap tops the horizon back up to a full month.
bool alarmScheduleNeedsRefresh({
  required int scheduledUntilMillis,
  required DateTime now,
  Duration minAhead = const Duration(days: 7),
}) {
  if (scheduledUntilMillis <= 0) return true;
  final until = DateTime.fromMillisecondsSinceEpoch(
    scheduledUntilMillis,
    isUtc: true,
  );
  return until.difference(now.toUtc()) < minAhead;
}

/// Permission state the UI needs for an exact-alarm banner: azan alarms
/// ring late (inexact) when [exactAlarmsAllowed] is false.
class AlarmPermissionStatus {
  const AlarmPermissionStatus({
    required this.notificationsEnabled,
    required this.exactAlarmsAllowed,
  });
  final bool notificationsEnabled;
  final bool exactAlarmsAllowed;

  /// Show the "allow exact alarms" banner: notifications are on but
  /// exact timing is not granted, so azan may ring a few minutes late.
  bool get needsExactAlarmBanner => notificationsEnabled && !exactAlarmsAllowed;
}

/// How long the exact-alarm banner stays hidden after the user
/// closes it, before it gently returns (only if the permission is
/// still missing — granting it hides the banner for good).
const exactAlarmBannerDismissCooldown = Duration(days: 7);

/// Should the Home exact-alarm banner be visible right now?
/// [dismissedAtMillis] is when the user last closed it (0 = never).
bool shouldShowExactAlarmBanner({
  required AlarmPermissionStatus status,
  required int dismissedAtMillis,
  required DateTime now,
}) {
  if (!status.needsExactAlarmBanner) return false;
  if (dismissedAtMillis <= 0) return true;
  final dismissedAt = DateTime.fromMillisecondsSinceEpoch(dismissedAtMillis);
  return now.difference(dismissedAt) >= exactAlarmBannerDismissCooldown;
}

/// What happened when the user tapped "Alarm permission" — the UI
/// shows a clear message for every outcome, so the button never
/// looks dead (pehle ijazat mili hui honay par Android koi page
/// nahi kholta tha aur tap par kuch hota hi nahi lagta tha).
enum ExactAlarmRequestOutcome {
  /// Permission was already granted; no settings page opens.
  alreadyGranted,

  /// Settings page opened and the user granted the permission.
  granted,

  /// Settings page opened but permission is still not granted.
  notGranted,

  /// Settings page opened via the native fallback; the result is
  /// only known when the user returns to the app (resume check).
  openedSettings,

  /// No settings page could be opened on this phone at all.
  failed,
}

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
  final _device = DeviceService();
  bool _ready = false;

  /// Called when the user taps any HilalWake notification (app already
  /// running or brought to front). The app wires this to an alarm
  /// refresh so tapping an azan also tops up the 30-day horizon.
  void Function()? onNotificationTap;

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
      onDidReceiveNotificationResponse: (_) => onNotificationTap?.call(),
    );
    _ready = true;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<bool> requestPermissions() async {
    await init();
    final granted = await _android?.requestNotificationsPermission() ?? false;
    // NOTE: do not request exact-alarm permission here. That opens a
    // system settings page and blocks onboarding. Scheduling falls back
    // to inexact alarms when exact is not granted; Settings offers an
    // explicit "Alarm permission" option (requestExactAlarmPermission).
    return granted;
  }

  /// Can azan alarms ring at the exact prayer minute? False means
  /// Android will deliver them inexactly (possibly minutes late) and
  /// the UI should show an exact-alarm banner. Never throws.
  Future<bool> hasExactAlarmPermission() async {
    await init();
    try {
      return await _android?.canScheduleExactNotifications() ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Backwards-compatible alias for [hasExactAlarmPermission].
  Future<bool> canExact() => hasExactAlarmPermission();

  /// Full permission state for the UI banner. Never throws.
  Future<AlarmPermissionStatus> alarmPermissionStatus() async {
    await init();
    var notificationsEnabled = false;
    try {
      notificationsEnabled = await _android?.areNotificationsEnabled() ?? false;
    } catch (_) {}
    return AlarmPermissionStatus(
      notificationsEnabled: notificationsEnabled,
      exactAlarmsAllowed: await hasExactAlarmPermission(),
    );
  }

  /// Settings/Home-banner only: opens the system exact-alarm
  /// permission page so azan alarms ring exactly on time. Never
  /// called during onboarding.
  ///
  /// Returns what actually happened so the UI can always answer
  /// the tap: permission pehle se mili ho to Android koi page
  /// nahi kholta ([ExactAlarmRequestOutcome.alreadyGranted] —
  /// pehle yehi chup chaap wapas aa jata tha aur button mara hua
  /// lagta tha); plugin ka intent kuch phones par fail ho jaye to
  /// native Android intent fallback chalta hai; woh bhi na khule
  /// to [ExactAlarmRequestOutcome.failed], kabhi khamoshi nahi.
  Future<ExactAlarmRequestOutcome> requestExactAlarmPermission() async {
    await init();
    if (await hasExactAlarmPermission()) {
      return ExactAlarmRequestOutcome.alreadyGranted;
    }
    try {
      // Plugin ka future tab complete hota hai jab user setting
      // page se wapas aata hai, is liye natija yahin pakka hai.
      final granted = await _android?.requestExactAlarmsPermission();
      if (granted == null) {
        // Plugin ne koi jawab nahi diya: native fallback par jao.
        throw StateError('exact alarm plugin returned null');
      }
      if (granted || await hasExactAlarmPermission()) {
        return ExactAlarmRequestOutcome.granted;
      }
      return ExactAlarmRequestOutcome.notGranted;
    } catch (_) {
      // Plugin intent fail (kuch phones / pehle se request chal
      // rahi hai): native fallback se wahi page kholo. Ye foran
      // wapas aata hai, ijazat ka natija resume par maloom hoga.
      final opened = await _device.openExactAlarmSettings();
      return opened
          ? ExactAlarmRequestOutcome.openedSettings
          : ExactAlarmRequestOutcome.failed;
    }
  }

  /// Schedule the next [alarmScheduleHorizonDays] days: azan alarm for
  /// every prayer the user has switched on (master + per-prayer), plus
  /// in Ramadan the Sehri wake-up alarm (user-chosen minutes before
  /// Sehri ends, if enabled) and the Iftar azan at Maghrib (follows
  /// the Maghrib toggle), Taraweeh/Laylatul Qadr and premium nafl
  /// reminders. Per-prayer minute adjustments and the Hijri
  /// moon-sighting correction are applied throughout.
  ///
  /// Returns how many notifications were scheduled. Also records the
  /// horizon in the store ([AppStore.alarmScheduledUntilMillis]) so
  /// resume/tap refresh checks can use [alarmScheduleNeedsRefresh].
  /// Settings fingerprint for [scheduleAll]: everything that changes
  /// which alarms exist or when they ring, plus the local date (so
  /// the 30-day horizon rolls forward once a day, not every open).
  String alarmScheduleFingerprint(AppStore store, bool exact) {
    final city = store.city;
    final local = tz.TZDateTime.now(tz.getLocation(city.timeZone));
    return [
      '${local.year}-${local.month}-${local.day}',
      city.id, city.timeZone, city.latitude, city.longitude,
      store.method, store.madhab, store.language, store.ramadanMode,
      store.hijriAdjustmentDays, store.notifications, store.azanEnabled,
      (store.azanOffPrayers.toList()..sort()).join(','),
      store.prayerAdjustments.toString(),
      store.sehriWakeEnabled, store.sehriWakeMinutes,
      store.iftarAzanEnabled, store.taraweehEnabled,
      store.taraweehDelayMinutes, store.laylatulQadrReminder,
      store.premiumUnlocked,
      (store.naflReminderTypes.toList()..sort()).join(','),
      store.ibadatWakeEnabled, store.ibadatWakeRepeatMinutes,
      store.ibadatAwakeDateKey, store.qazaReminder,
      store.qazaNamazTotal > 0 || store.qazaRozay > 0,
      store.quranRevisionReminder, exact,
    ].join('|');
  }

  Future<int> scheduleAll(AppStore store) async {
    await init();
    final now = DateTime.now().toUtc();
    final exactEarly = await hasExactAlarmPermission();
    final fingerprint = alarmScheduleFingerprint(store, exactEarly);
    // Kuch badla nahi aur horizon abhi door hai: ~450 alarm dobara
    // schedule karna hi app khulte hi susti ki bari wajah tha.
    // Reboot ke baad plugin ka boot receiver alarm wapas laga deta
    // hai, is liye ye skip mehfooz hai.
    if (store.notifications &&
        fingerprint == store.alarmScheduleKey &&
        store.alarmScheduledUntilMillis >
            now.millisecondsSinceEpoch +
                const Duration(days: 20).inMilliseconds) {
      return 0;
    }
    await _plugin.cancelAll();
    if (!store.notifications) {
      store.lastAlarmScheduledAtMillis = now.millisecondsSinceEpoch;
      store.alarmScheduledUntilMillis = 0;
      store.alarmScheduleKey = fingerprint;
      await store.save();
      return 0;
    }
    final exact = await hasExactAlarmPermission();
    final mode = exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    final city = store.city;
    final location = tz.getLocation(city.timeZone);
    final urdu = store.language == 'ur';

    // Collect job thunks first, then run them in batches: ~300 platform
    // calls at once (or one-by-one) would stall app start/settings.
    final jobs = <Future<void> Function()>[];
    void schedule(
      int dayOffset,
      AlarmSlot slot,
      tz.TZDateTime at,
      String title,
      String body, {
      bool reminder = false,
    }) {
      if (!at.isAfter(now)) return;
      if (jobs.length >= alarmMaxScheduledNotifications) return;
      final id = alarmNotificationId(dayOffset, slot);
      jobs.add(
        () => _plugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: at,
          notificationDetails: reminder ? _reminderDetails : _details,
          androidScheduleMode: mode,
        ),
      );
    }

    for (var day = 0; day < alarmScheduleHorizonDays; day++) {
      final instant = now.add(Duration(days: day));
      final dayPrayers = store.prayersForInstant(instant);
      final localDay = tz.TZDateTime.from(instant, location);
      final hijri = store.hijriDateFor(
        localDay.year,
        localDay.month,
        localDay.day,
      );
      final ramadan = store.isRamadanOn(
        localDay.year,
        localDay.month,
        localDay.day,
      );

      for (final entry in dayPrayers.times.entries) {
        final slot = alarmSlotForPrayer(entry.key);
        if (slot == null) continue;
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
        schedule(day, slot, entry.value, title, '${entry.key} — ${city.label}');
      }

      if (ramadan && store.sehriWakeEnabled) {
        // Wake-up alarm before Sehri ends (user-chosen offset). It is
        // independent of the master azan switch: it must ring in Ramadan.
        final minutes = clampSehriWakeMinutes(store.sehriWakeMinutes);
        schedule(
          day,
          AlarmSlot.sehriWake,
          dayPrayers.sehriWakeAlarmAt(minutes),
          urdu ? 'Sehri ke liye uth jayein' : 'Wake up for Sehri',
          urdu
              ? 'Sehri khatam honay mein $minutes minute reh gaye hain.'
              : 'Sehri ends in $minutes minutes.',
        );
      }

      if (ramadan && store.taraweehEnabled) {
        schedule(
          day,
          AlarmSlot.taraweeh,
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
        hijriAdjustmentDays: store.hijriAdjustmentDays,
      );
      if (shouldScheduleNaflReminder(
        premiumUnlocked: store.premiumUnlocked,
        enabledTypeIds: store.naflReminderTypes,
        dayTypes: naflTypes,
      )) {
        if (store.naflSehriAlarm) {
          final minutes = clampSehriWakeMinutes(store.sehriWakeMinutes);
          schedule(
            day,
            AlarmSlot.naflSehri,
            dayPrayers.sehriWakeAlarmAt(minutes),
            urdu ? 'Nafli rozay ki Sehri' : 'Sehri for nafl fast',
            urdu
                ? 'Aaj nafli roza hai. Sehri khatam honay mein '
                      '$minutes minute reh gaye hain.'
                : 'Today is a nafl fast. Sehri ends in $minutes minutes.',
          );
        }
        if (store.naflNightBeforeReminder && day > 0) {
          final previous = store.prayersForInstant(
            instant.subtract(const Duration(days: 1)),
          );
          schedule(
            day,
            AlarmSlot.naflNightBefore,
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
          day,
          AlarmSlot.laylatulQadr,
          dayPrayers.maghrib,
          urdu ? 'Laylatul Qadr ki raat shuru' : 'Laylatul Qadr night begins',
          urdu
              ? 'Aaj ${hijri.day + 1}vi raat hai — ibadat mein guzarein.'
              : 'Tonight is the ${hijri.day + 1}th night — spend it in worship.',
        );
      }

      // Ibadat Coach (PREMIUM): Fajr/Sehri "Main uth gaya" repeat
      // alarm — zyada se zyada 3 martaba. User app mein "Main uth
      // gaya" dabaye to us din ke baqi repeat reschedule par band
      // ho jate hain (ibadatAwakeDateKey). App na khule to 3
      // martaba ke baad khud band — tang nahi karta.
      if (store.premiumUnlocked && store.ibadatWakeEnabled) {
        final awakeKey = ibadatDateKey(
          DateTime(localDay.year, localDay.month, localDay.day),
        );
        if (store.ibadatAwakeDateKey != awakeKey) {
          final base = ramadan && store.sehriWakeEnabled
              ? dayPrayers.sehriWakeAlarmAt(
                  clampSehriWakeMinutes(store.sehriWakeMinutes),
                )
              : dayPrayers.fajr;
          final repeatSlots = [
            AlarmSlot.ibadatWakeRepeat1,
            AlarmSlot.ibadatWakeRepeat2,
            AlarmSlot.ibadatWakeRepeat3,
          ];
          for (var i = 0; i < repeatSlots.length; i++) {
            schedule(
              day,
              repeatSlots[i],
              base.add(
                Duration(minutes: store.ibadatWakeRepeatMinutes * (i + 1)),
              ),
              urdu ? 'Main uth gaya?' : 'Are you awake?',
              urdu
                  ? 'Uth gaye hain to HilalWake khol kar "Main uth gaya" '
                        'dabayein, baqi alarm band ho jayenge.'
                  : 'Open HilalWake and tap "I am awake" to stop the '
                        'remaining reminders.',
            );
          }
        }
      }

      // Ibadat Coach (PREMIUM): rozana qaza yaad-dehani Isha ke
      // baad, sirf jab kuch qaza baqi ho.
      if (store.premiumUnlocked &&
          store.qazaReminder &&
          (store.qazaNamazTotal > 0 || store.qazaRozay > 0)) {
        schedule(
          day,
          AlarmSlot.qazaReminder,
          dayPrayers.times['Isha']!.add(const Duration(minutes: 30)),
          urdu ? 'Qaza ki yaad-dehani' : 'Qaza reminder',
          urdu
              ? 'Aaj ki qaza namaz parh li? Ibadat Coach mein ginti '
                    'kam kar dein.'
              : 'Did you pray today\'s qaza? Update your count in '
                    'Ibadat Coach.',
          reminder: true,
        );
      }

      // Ibadat Coach (PREMIUM): Quran dohrane ki rozana yaad-dehani
      // Maghrib ke baad.
      if (store.premiumUnlocked && store.quranRevisionReminder) {
        schedule(
          day,
          AlarmSlot.quranRevision,
          dayPrayers.maghrib.add(const Duration(minutes: 45)),
          urdu ? 'Quran dohrane ka waqt' : 'Time to revise Quran',
          urdu
              ? 'Jo parha tha, usay dohra lein — Khatm planner aap ke '
                    'sath hai.'
              : 'Revise what you read — your Khatm planner is with you.',
          reminder: true,
        );
      }

      // Refresh reminder: only fires if the app stays unopened until
      // 5 days before the horizon ends; opening the app re-schedules
      // everything and pushes this another month out.
      if (day == alarmRefreshReminderDayOffset &&
          (store.azanEnabled || store.sehriWakeEnabled)) {
        schedule(
          day,
          AlarmSlot.refreshReminder,
          tz.TZDateTime(
            location,
            localDay.year,
            localDay.month,
            localDay.day,
            10,
          ),
          urdu ? 'Azan alarms taza karein' : 'Keep azan alarms updated',
          urdu
              ? 'HilalWake kholein taake aglay mahinay ke azan alarms '
                    'lag jayein.'
              : 'Open HilalWake so next month\'s azan alarms are set.',
          reminder: true,
        );
      }
    }

    const batchSize = 40;
    for (var i = 0; i < jobs.length; i += batchSize) {
      final end = i + batchSize > jobs.length ? jobs.length : i + batchSize;
      await Future.wait([for (var j = i; j < end; j++) jobs[j]()]);
      // Har batch ke baad UI ko saans: scheduling background mein
      // chalti rahe, screen jam na ho.
      await Future<void>.delayed(const Duration(milliseconds: 16));
    }

    store.lastAlarmScheduledAtMillis = now.millisecondsSinceEpoch;
    store.alarmScheduledUntilMillis = alarmHorizonEnd(now)
        .millisecondsSinceEpoch;
    store.alarmScheduleKey = fingerprint;
    await store.save();
    return jobs.length;
  }
}

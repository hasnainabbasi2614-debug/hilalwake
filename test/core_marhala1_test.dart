import 'dart:convert';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:hilalwake/src/backup.dart';
import 'package:hilalwake/src/cities.dart';
import 'package:hilalwake/src/hadith_data.dart';
import 'package:hilalwake/src/nafl_logic.dart';
import 'package:hilalwake/src/notifications.dart';
import 'package:hilalwake/src/prayer_logic.dart';
import 'package:hilalwake/src/quran_data.dart';
import 'package:hilalwake/src/store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;

Future<AppStore> freshStore([Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final store = AppStore();
  await store.load();
  return store;
}

void main() {
  setUpAll(() => tzdata.initializeTimeZones());

  group('per-prayer minute adjustments', () {
    final karachi = cityById('karachi');
    final instant = DateTime.utc(2026, 12, 15);

    test('Fajr +5 and Maghrib -3 shift Sehri end and Iftar too', () {
      final base = prayersFor(karachi, instant, 'karachi', 'hanafi');
      final adjusted = prayersFor(
        karachi,
        instant,
        'karachi',
        'hanafi',
        adjustments: const {'Fajr': 5, 'Maghrib': -3, 'Sunrise': 2},
      );
      expect(adjusted.fajr.difference(base.fajr), const Duration(minutes: 5));
      expect(adjusted.sehriEnd, adjusted.fajr);
      expect(
        adjusted.maghrib.difference(base.maghrib),
        const Duration(minutes: -3),
      );
      expect(adjusted.iftar, adjusted.maghrib);
      expect(
        adjusted.times['Sunrise']!.difference(base.times['Sunrise']!),
        const Duration(minutes: 2),
      );
      // Untouched prayers do not move.
      expect(adjusted.times['Dhuhr'], base.times['Dhuhr']);
      expect(adjusted.times['Isha'], base.times['Isha']);
    });

    test('adjustments clamp to ±30 and unknown keys are dropped', () {
      expect(clampPrayerAdjustmentMinutes(999), 30);
      expect(clampPrayerAdjustmentMinutes(-999), -30);
      expect(normalizePrayerAdjustments({'Fajr': 45, 'Nope': 5, 'Asr': 0}), {
        'Fajr': 30,
      });
      final base = prayersFor(karachi, instant, 'karachi', 'hanafi');
      final adjusted = prayersFor(
        karachi,
        instant,
        'karachi',
        'hanafi',
        adjustments: const {'Isha': 500},
      );
      expect(
        adjusted.times['Isha']!.difference(base.times['Isha']!),
        const Duration(minutes: 30),
      );
    });

    test('store persists adjustments and applies them everywhere', () async {
      final store = await freshStore();
      store.setPrayerAdjustment('Fajr', 4);
      store.setPrayerAdjustment('Maghrib', -2);
      store.setPrayerAdjustment('Bogus', 10);
      expect(store.prayerAdjustmentFor('Fajr'), 4);
      expect(store.prayerAdjustments.containsKey('Bogus'), isFalse);
      await store.save();

      final reloaded = AppStore();
      await reloaded.load();
      expect(reloaded.prayerAdjustments, {'Fajr': 4, 'Maghrib': -2});
      final plain = prayersFor(
        reloaded.city,
        instant,
        reloaded.method,
        reloaded.madhab,
      );
      final viaStore = reloaded.prayersForInstant(instant);
      expect(viaStore.fajr.difference(plain.fajr), const Duration(minutes: 4));
      expect(
        viaStore.iftar.difference(plain.iftar),
        const Duration(minutes: -2),
      );
      // Clearing with 0 removes the entry.
      reloaded.setPrayerAdjustment('Fajr', 0);
      expect(reloaded.prayerAdjustmentFor('Fajr'), 0);
      expect(reloaded.prayerAdjustments.containsKey('Fajr'), isFalse);
    });
  });

  group('Hijri date adjustment', () {
    test('+1/-1 move the Hijri date by exactly one day, clamped to ±2', () {
      final base = hijriFromGregorian(2026, 12, 15);
      expect(
        hijriFromGregorian(2026, 12, 15, adjustmentDays: 1),
        hijriFromGregorian(2026, 12, 16),
      );
      expect(
        hijriFromGregorian(2026, 12, 15, adjustmentDays: -1),
        hijriFromGregorian(2026, 12, 14),
      );
      expect(
        hijriFromGregorian(2026, 12, 15, adjustmentDays: 99),
        hijriFromGregorian(2026, 12, 17),
      );
      expect(
        hijriFromGregorian(2026, 12, 15, adjustmentDays: -99),
        hijriFromGregorian(2026, 12, 13),
      );
      expect(base, hijriFromGregorian(2026, 12, 15, adjustmentDays: 0));
      expect(clampHijriAdjustmentDays(5), 2);
      expect(clampHijriAdjustmentDays(-5), -2);
    });

    test('Ramadan start follows the adjustment in auto mode', () {
      // Find tabular 1 Ramadan 1448 by scanning Feb 2027.
      var firstRamadan = DateTime.utc(2027, 2, 1);
      while (!hijriFromGregorian(
        firstRamadan.year,
        firstRamadan.month,
        firstRamadan.day,
      ).isRamadan) {
        firstRamadan = firstRamadan.add(const Duration(days: 1));
      }
      final dayBefore = firstRamadan.subtract(const Duration(days: 1));
      expect(
        isRamadanDay('auto', dayBefore.year, dayBefore.month, dayBefore.day),
        isFalse,
      );
      // Local sighting a day early: Ramadan starts on dayBefore.
      expect(
        isRamadanDay(
          'auto',
          dayBefore.year,
          dayBefore.month,
          dayBefore.day,
          hijriAdjustmentDays: 1,
        ),
        isTrue,
      );
      // Local sighting a day late: tabular 1 Ramadan is not yet Ramadan.
      expect(
        isRamadanDay(
          'auto',
          firstRamadan.year,
          firstRamadan.month,
          firstRamadan.day,
          hijriAdjustmentDays: -1,
        ),
        isFalse,
      );
      // Manual override still wins over the adjustment.
      expect(
        isRamadanDay(
          'on',
          dayBefore.year,
          dayBefore.month,
          dayBefore.day,
          hijriAdjustmentDays: -2,
        ),
        isTrue,
      );
    });

    test('nafl days follow the adjustment (Ayyam-e-Beed)', () {
      // Find a date that is tabular 12th of a non-Ramadan month.
      var date = DateTime(2027, 1, 1);
      while (true) {
        final h = hijriFromGregorian(date.year, date.month, date.day);
        if (h.day == 12 && h.month != 9) break;
        date = date.add(const Duration(days: 1));
      }
      expect(naflTypesOn(date), isNot(contains(NaflType.ayyamBeed)));
      expect(
        naflTypesOn(date, hijriAdjustmentDays: 1),
        contains(NaflType.ayyamBeed),
      );
    });

    test('store persists the adjustment, clamped', () async {
      final store = await freshStore();
      store.hijriAdjustmentDays = 7;
      expect(store.hijriAdjustmentDays, 2);
      store.hijriAdjustmentDays = -1;
      await store.save();
      final reloaded = AppStore();
      await reloaded.load();
      expect(reloaded.hijriAdjustmentDays, -1);
      expect(
        reloaded.hijriDateFor(2026, 12, 15),
        hijriFromGregorian(2026, 12, 14),
      );
    });
  });

  group('alarm horizon', () {
    test('30-day horizon fits the notification cap', () {
      expect(alarmScheduleHorizonDays, 30);
      expect(
        estimateMaxAlarmNotifications(),
        lessThanOrEqualTo(alarmMaxScheduledNotifications),
      );
      expect(alarmRefreshReminderDayOffset, alarmScheduleHorizonDays - 5);
    });

    test('notification ids are deterministic and unique', () {
      final ids = <int>{
        for (var day = 0; day < alarmScheduleHorizonDays; day++)
          for (final slot in AlarmSlot.values) alarmNotificationId(day, slot),
      };
      expect(ids.length, alarmScheduleHorizonDays * AlarmSlot.values.length);
      expect(
        alarmNotificationId(3, AlarmSlot.fajr),
        alarmNotificationId(3, AlarmSlot.fajr),
      );
      expect(alarmSlotForPrayer('Maghrib'), AlarmSlot.maghrib);
      expect(alarmSlotForPrayer('Sunrise'), isNull);
    });

    test('refresh is needed when the horizon runs low', () {
      final now = DateTime.utc(2027, 1, 1, 12);
      expect(
        alarmScheduleNeedsRefresh(scheduledUntilMillis: 0, now: now),
        isTrue,
      );
      final fresh = alarmHorizonEnd(now).millisecondsSinceEpoch;
      expect(
        alarmScheduleNeedsRefresh(scheduledUntilMillis: fresh, now: now),
        isFalse,
      );
      final low = now.add(const Duration(days: 3)).millisecondsSinceEpoch;
      expect(
        alarmScheduleNeedsRefresh(scheduledUntilMillis: low, now: now),
        isTrue,
      );
    });

    test('exact-alarm banner shows only when notifications on, exact off', () {
      expect(
        const AlarmPermissionStatus(
          notificationsEnabled: true,
          exactAlarmsAllowed: false,
        ).needsExactAlarmBanner,
        isTrue,
      );
      expect(
        const AlarmPermissionStatus(
          notificationsEnabled: true,
          exactAlarmsAllowed: true,
        ).needsExactAlarmBanner,
        isFalse,
      );
      expect(
        const AlarmPermissionStatus(
          notificationsEnabled: false,
          exactAlarmsAllowed: false,
        ).needsExactAlarmBanner,
        isFalse,
      );
    });
  });

  group('premium test unlock is debug-only', () {
    test('getter is gated on kDebugMode', () async {
      final store = await freshStore();
      expect(store.showPremiumTestUnlock, kDebugMode);
      expect(store.premiumUnlocked, isFalse);
      store.premiumTestUnlock = true;
      // In this (debug) test run the unlock works; in a release build
      // kDebugMode is false, so this same flag can never unlock.
      expect(store.premiumUnlocked, kDebugMode);
    });
  });

  group('backup export/import', () {
    Future<AppStore> populatedStore() async {
      final store = await freshStore();
      store.cityId = 'london';
      store.method = 'muslim_world_league';
      store.madhab = 'shafi';
      store.language = 'ur';
      store.hijriAdjustmentDays = 1;
      store.setPrayerAdjustment('Fajr', 3);
      store.setPrayerAdjustment('Isha', -5);
      store.sehriWakeMinutes = 45;
      store.azanOffPrayers = {'Dhuhr'};
      store.bookmarks = const [
        Bookmark(surah: 2, ayah: 255, page: 42, createdAt: 123),
        Bookmark(surah: 36, ayah: 1, page: 440, createdAt: 456),
      ];
      store.rozaDays = {'1448-1', '1448-2', '1448-3'};
      store.naflDays = {'2027-01-04', '2027-01-07'};
      store.naflReminderTypes = {'monThu'};
      store.dawudAnchorKey = '2027-01-02';
      store.lastReadPage = 100;
      store.hasLastRead = true;
      // Must never be exported:
      store.premiumTestUnlock = true;
      store.gpsLat = 24.86;
      store.gpsLng = 67.0;
      store.gpsTimeZone = 'Asia/Karachi';
      await store.save();
      return store;
    }

    test('roundtrip restores settings, bookmarks and trackers', () async {
      final source = await populatedStore();
      final text = exportBackupJson(
        source,
        exportedAt: DateTime.utc(2027, 1, 1),
      );
      expect(text.contains('premiumTestUnlock'), isFalse);
      expect(text.contains('gpsLat'), isFalse);
      expect(text.contains('24.86'), isFalse);

      final summary = inspectBackupJson(text);
      expect(summary.version, backupFormatVersion);
      expect(summary.bookmarkCount, 2);
      expect(summary.rozaDayCount, 3);
      expect(summary.naflDayCount, 2);
      expect(summary.hasSettings, isTrue);
      expect(summary.exportedAt, DateTime.utc(2027, 1, 1));

      final target = await freshStore();
      final result = await importBackupJson(target, text);
      expect(result.bookmarksImported, 2);
      expect(result.rozaDaysImported, 3);
      expect(result.naflDaysImported, 2);
      expect(result.settingsApplied, isTrue);
      expect(result.skippedEntries, 0);

      expect(target.cityId, 'london');
      expect(target.method, 'muslim_world_league');
      expect(target.madhab, 'shafi');
      expect(target.language, 'ur');
      expect(target.hijriAdjustmentDays, 1);
      expect(target.prayerAdjustments, {'Fajr': 3, 'Isha': -5});
      expect(target.sehriWakeMinutes, 45);
      expect(target.azanOffPrayers, {'Dhuhr'});
      expect(target.bookmarks.map((b) => b.key), ['2:255', '36:1']);
      expect(target.rozaDays, {'1448-1', '1448-2', '1448-3'});
      expect(target.naflDays, {'2027-01-04', '2027-01-07'});
      expect(target.naflReminderTypes, {'monThu'});
      expect(target.dawudAnchorKey, '2027-01-02');
      expect(target.lastReadPage, 100);
      // Import can never unlock premium or restore GPS coordinates.
      expect(target.premiumTestUnlock, isFalse);
      expect(target.gpsLat, isNull);

      // And it persisted.
      final reloaded = AppStore();
      await reloaded.load();
      expect(reloaded.cityId, 'london');
      expect(reloaded.rozaDays.length, 3);
      expect(reloaded.hijriAdjustmentDays, 1);
    });

    test('merge unions collections instead of replacing', () async {
      final source = await populatedStore();
      final text = exportBackupJson(source);
      final target = await freshStore();
      target.bookmarks = const [
        Bookmark(surah: 1, ayah: 1, page: 1, createdAt: 1),
        Bookmark(surah: 2, ayah: 255, page: 42, createdAt: 999),
      ];
      target.rozaDays = {'1447-5'};
      target.naflDays = {'2026-12-31'};
      await importBackupJson(target, text, merge: true);
      expect(target.bookmarks.map((b) => b.key), ['1:1', '2:255', '36:1']);
      // Existing bookmark wins on duplicate.
      expect(
        target.bookmarks.firstWhere((b) => b.key == '2:255').createdAt,
        999,
      );
      expect(target.rozaDays, {'1447-5', '1448-1', '1448-2', '1448-3'});
      expect(target.naflDays.length, 3);
    });

    test('invalid backups throw with stable codes, changing nothing', () async {
      final target = await freshStore();
      target.cityId = 'karachi';
      await expectLater(
        importBackupJson(target, 'not json at all'),
        throwsA(
          isA<BackupFormatException>().having((e) => e.code, 'code', 'notJson'),
        ),
      );
      await expectLater(
        importBackupJson(target, '[1,2,3]'),
        throwsA(
          isA<BackupFormatException>().having(
            (e) => e.code,
            'code',
            'notObject',
          ),
        ),
      );
      await expectLater(
        importBackupJson(target, '{"app":"other","version":1}'),
        throwsA(
          isA<BackupFormatException>().having(
            (e) => e.code,
            'code',
            'wrongApp',
          ),
        ),
      );
      await expectLater(
        importBackupJson(
          target,
          '{"app":"hilalwake","version":${backupFormatVersion + 1}}',
        ),
        throwsA(
          isA<BackupFormatException>().having(
            (e) => e.code,
            'code',
            'unsupportedVersion',
          ),
        ),
      );
      expect(target.cityId, 'karachi');
    });

    test('bad entries are skipped, good ones import, values clamp', () async {
      final target = await freshStore();
      final text = jsonEncode({
        'app': 'hilalwake',
        'version': 1,
        'settings': {
          'cityId': 'no-such-city',
          'method': 'bogus',
          'hijriAdjustmentDays': 9,
          'prayerAdjustments': {'Fajr': 90, 'Bogus': 3},
          'sehriWakeMinutes': 9999,
        },
        'bookmarks': [
          {'surah': 2, 'ayah': 255, 'page': 42, 'createdAt': 1},
          {'surah': 999, 'ayah': 1, 'page': 1},
          'junk',
        ],
        'rozaDays': ['1448-1', '1448-99', 'junk'],
        'naflDays': ['2027-01-04', '2027-02-31'],
      });
      final result = await importBackupJson(target, text);
      expect(result.bookmarksImported, 1);
      expect(result.rozaDaysImported, 1);
      expect(result.naflDaysImported, 1);
      expect(result.skippedEntries, 5);
      expect(target.cityId, isNot('no-such-city'));
      expect(target.method, isNot('bogus'));
      expect(target.hijriAdjustmentDays, 2);
      expect(target.prayerAdjustments, {'Fajr': 30});
      expect(target.sehriWakeMinutes, sehriWakeMaxMinutes);
    });
  });

  group('hadith data and rotation', () {
    test('at least 40 year-round + Ramadan pool, all sourced', () {
      expect(yearRoundHadith.length, greaterThanOrEqualTo(40));
      expect(ramadanHadith.length, greaterThanOrEqualTo(30));
      expect(ramadanHadith.every((h) => h.isRamadan), isTrue);
      expect(yearRoundHadith.every((h) => !h.isRamadan), isTrue);
      final ids = allHadith.map((h) => h.id).toSet();
      expect(ids.length, allHadith.length, reason: 'ids must be unique');
      for (final h in allHadith) {
        expect(h.arabic, isNotEmpty, reason: h.id);
        expect(h.en, isNotEmpty, reason: h.id);
        expect(h.ur, isNotEmpty, reason: h.id);
        expect(h.narratorEn, isNotEmpty, reason: h.id);
        expect(
          h.reference.contains('Sahih al-Bukhari') ||
              h.reference.contains('Sahih Muslim'),
          isTrue,
          reason: '${h.id}: ${h.reference}',
        );
        expect(h.isQuranVerse, isFalse, reason: h.id);
      }
      // The ayat is flagged and is in neither pool.
      expect(ramadanAyat.isQuranVerse, isTrue);
      expect(allHadith.contains(ramadanAyat), isFalse);
    });

    test('daily hadith is deterministic and does not repeat early', () {
      final start = DateTime(2027, 3, 1);
      expect(hadithOfTheDay(start), same(hadithOfTheDay(start)));
      final seen = <String>{
        for (var i = 0; i < yearRoundHadith.length; i++)
          hadithOfTheDay(start.add(Duration(days: i))).id,
      };
      expect(seen.length, yearRoundHadith.length);
      // After the whole pool, the cycle repeats.
      expect(
        hadithOfTheDay(start.add(Duration(days: yearRoundHadith.length))).id,
        hadithOfTheDay(start).id,
      );
      // Consecutive days always differ.
      for (var i = 0; i < 60; i++) {
        expect(
          hadithOfTheDay(start.add(Duration(days: i))).id,
          isNot(hadithOfTheDay(start.add(Duration(days: i + 1))).id),
        );
      }
    });

    test('Ramadan pool comes first during Ramadan', () {
      final start = DateTime(2027, 2, 10);
      final seen = <String>{
        for (var i = 0; i < ramadanHadith.length; i++)
          hadithOfTheDay(start.add(Duration(days: i)), isRamadan: true).id,
      };
      expect(seen.length, ramadanHadith.length);
      expect(hadithOfTheDay(start, isRamadan: true).isRamadan, isTrue);
      expect(hadithOfTheDay(start).isRamadan, isFalse);
    });
  });
}

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hilalwake/src/app.dart';
import 'package:hilalwake/src/backup.dart';
import 'package:hilalwake/src/design.dart';
import 'package:hilalwake/src/ibadat_logic.dart';
import 'package:hilalwake/src/notifications.dart';
import 'package:hilalwake/src/store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;

Future<AppStore> freshStore([Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final store = AppStore();
  await store.load();
  return store;
}

class _FakeNotifications extends NotificationService {
  @override
  Future<AlarmPermissionStatus> alarmPermissionStatus() async =>
      const AlarmPermissionStatus(
        notificationsEnabled: true,
        exactAlarmsAllowed: true,
      );
  @override
  Future<bool> hasExactAlarmPermission() async => true;
  @override
  Future<int> scheduleAll(AppStore store) async => 0;
}

Map<String, String> fullDay([String mark = namazMarkParhi]) => {
  for (final p in ibadatPrayers) p: mark,
};

void main() {
  setUpAll(() => tzdata.initializeTimeZones());
  tearDown(() => HW.dark = false);

  group('ibadat logic', () {
    final today = DateTime(2026, 12, 23);

    test('streak: aaj adhoora ho to kal se ginti, miss par toot-ti hai', () {
      final rec = <String, Map<String, String>>{
        ibadatDateKey(today): {'Fajr': namazMarkParhi},
        ibadatDateKey(today.subtract(const Duration(days: 1))): fullDay(),
        ibadatDateKey(today.subtract(const Duration(days: 2))): fullDay(
          namazMarkQaza,
        ),
        ibadatDateKey(today.subtract(const Duration(days: 3))): {
          ...fullDay(),
          'Isha': namazMarkMiss,
        },
        ibadatDateKey(today.subtract(const Duration(days: 4))): fullDay(),
      };
      expect(namazStreak(rec, today), 2);
      // Fajr streak: aaj Fajr parhi, kal parhi, parso qaza thi.
      expect(namazStreak(rec, today, fajrOnly: true), 2);
      rec[ibadatDateKey(today)] = fullDay();
      expect(namazStreak(rec, today), 3);
    });

    test('report haftay/mahine ki ginti aur feesad', () {
      final rec = <String, Map<String, String>>{
        ibadatDateKey(today): {
          'Fajr': namazMarkParhi,
          'Dhuhr': namazMarkQaza,
          'Asr': namazMarkMiss,
        },
        ibadatDateKey(today.subtract(const Duration(days: 10))): fullDay(),
      };
      final week = namazReport(rec, today, 7);
      expect((week.parhi, week.qaza, week.miss, week.percent), (1, 1, 1, 67));
      final month = namazReport(rec, today, 30);
      expect(month.parhi, 6);
      expect(namazDoneToday(rec, today), 2);
    });

    test('future ki namaz tick nahi hoti, aaj ki aane wali bhi nahi', () {
      final now = DateTime(2026, 12, 23, 15);
      expect(
        canMarkNamaz(
          date: today.add(const Duration(days: 1)),
          today: today,
          prayerAt: DateTime(2026, 12, 24, 5),
          now: now,
        ),
        isFalse,
      );
      expect(
        canMarkNamaz(
          date: today,
          today: today,
          prayerAt: DateTime(2026, 12, 23, 19),
          now: now,
        ),
        isFalse,
      );
      expect(
        canMarkNamaz(
          date: today,
          today: today,
          prayerAt: DateTime(2026, 12, 23, 5),
          now: now,
        ),
        isTrue,
      );
      expect(
        canMarkNamaz(
          date: today.subtract(const Duration(days: 1)),
          today: today,
          prayerAt: DateTime(2026, 12, 22, 19),
          now: now,
        ),
        isTrue,
      );
    });

    test('miss tick se qaza barhti hai, hatane se kam', () async {
      final store = await freshStore();
      final key = ibadatDateKey(today);
      store.markNamaz(key, 'Fajr', namazMarkMiss);
      expect(store.qazaNamaz['Fajr'], 1);
      store.markNamaz(key, 'Fajr', namazMarkQaza);
      expect(store.qazaNamaz['Fajr'], 0);
      store.markNamaz(key, 'Fajr', namazMarkMiss);
      store.markNamaz(key, 'Fajr', null);
      expect(store.qazaNamaz['Fajr'], 0);
      expect(store.namazRecord.containsKey(key), isFalse);
    });

    test('qaza hisaab aur mukammal tareekh', () {
      final plan = qazaNamazPlan(
        totalRemaining: 100,
        dailyTarget: 5,
        today: today,
      );
      expect(plan.daysNeeded, 20);
      expect(plan.finishDate, today.add(const Duration(days: 20)));
      expect(
        qazaNamazPlan(
          totalRemaining: 0,
          dailyTarget: 5,
          today: today,
        ).finishDate,
        isNull,
      );
      final roza = qazaRozaPlan(remaining: 10, weeklyTarget: 2, today: today);
      expect(roza.daysNeeded, 35);
    });

    test('Quran Khatm planner hisaab', () {
      final plan = quranKhatmPlan(
        currentPage: 104,
        hasStarted: true,
        dailyPages: 10,
        today: today,
        targetDate: today.add(const Duration(days: 50)),
      );
      expect(plan.remainingPages, 500);
      expect(plan.daysNeeded, 50);
      expect(plan.pagesPerDayForTarget, 10);
      final fresh = quranKhatmPlan(
        currentPage: 1,
        hasStarted: false,
        dailyPages: 5,
        today: today,
      );
      expect(fresh.remainingPages, 604);
    });
  });

  group('backup ibadat + theme', () {
    test('round-trip: record, qaza aur theme wapas aate hain', () async {
      final store = await freshStore({'language': 'ur', 'onboarded': true});
      store.namazRecord = {
        '2026-12-22': fullDay(),
        '2026-12-23': {'Fajr': namazMarkParhi},
      };
      store.qazaNamaz = {'Fajr': 12, 'Witr': 3};
      store.qazaRozay = 7;
      store.themeModePref = 'dark';
      store.ibadatWakeEnabled = true;
      final text = exportBackupJson(store);
      expect(inspectBackupJson(text).namazDayCount, 2);

      final restored = await freshStore();
      final result = await importBackupJson(restored, text);
      expect(result.namazDaysImported, 2);
      expect(restored.namazRecord['2026-12-22']?['Isha'], namazMarkParhi);
      expect(restored.qazaNamaz['Fajr'], 12);
      expect(restored.qazaRozay, 7);
      expect(restored.themeModePref, 'dark');
      expect(restored.ibadatWakeEnabled, isTrue);
    });

    test(
      'purana backup (ibadat keys nahi) maujooda record nahi urata',
      () async {
        final store = await freshStore();
        store.namazRecord = {
          '2026-12-23': {'Fajr': namazMarkParhi},
        };
        store.qazaNamaz = {'Fajr': 5};
        final oldBackup = jsonEncode({
          'app': 'hilalwake',
          'version': 1,
          'settings': {'language': 'ur'},
          'bookmarks': [],
          'rozaDays': [],
          'naflDays': [],
        });
        await importBackupJson(store, oldBackup); // replace mode
        expect(store.namazRecord.length, 1);
        expect(store.qazaNamaz['Fajr'], 5);
      },
    );
  });

  group('ibadat + theme UI (320dp, 1.3 font)', () {
    Future<void> pumpApp(WidgetTester tester, AppStore store) async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('hilalwake/device'), (
            call,
          ) async {
            return switch (call.method) {
              'isIgnoringBatteryOptimizations' ||
              'openBatterySettings' ||
              'openExactAlarmSettings' ||
              'playAzan' ||
              'isAzanPlaying' ||
              'requestPinWidget' ||
              'shareText' => true,
              'saveBackupFile' => 'saved',
              'timeZoneId' => 'Asia/Karachi',
              _ => null,
            };
          });
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
            child: HilalWakeApp(
              store: store,
              notifications: _FakeNotifications(),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('locked: Home card se Ibadat Coach, faide aur premium button', (
      tester,
    ) async {
      final store = await freshStore({'language': 'ur', 'onboarded': true});
      await pumpApp(tester, store);
      await tester.scrollUntilVisible(
        find.text('Ibadat Coach'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await Scrollable.ensureVisible(
        tester.element(find.text('Ibadat Coach')),
        alignment: 0.35,
      );
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Premium'), findsOneWidget);
      await tester.tap(find.text('Ibadat Coach'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(find.textContaining('namaz tracker, streak'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Premium dekhne ke liye tap karein'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Premium dekhne ke liye tap karein'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('unlocked: tracker, qaza, Quran plan, wake alarm dikhte hain', (
      tester,
    ) async {
      final store = await freshStore({
        'language': 'ur',
        'onboarded': true,
        'premiumTestUnlock': true,
      });
      await pumpApp(tester, store);
      await tester.scrollUntilVisible(
        find.text('Ibadat Coach'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await Scrollable.ensureVisible(
        tester.element(find.text('Ibadat Coach')),
        alignment: 0.35,
      );
      await tester.pump(const Duration(seconds: 2));
      await tester.tap(find.text('Ibadat Coach'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(find.text('Namaz tracker'), findsOneWidget);
      expect(find.text('Fajr streak'), findsOneWidget);
      // Fajr tick karo (waqt guzar chuka ho ya na ho, chip maujood hai).
      expect(find.text('Parhi'), findsWidgets);
      for (final label in [
        'Qaza plan',
        'Quran Khatm planner',
        '"Main uth gaya" repeat alarm',
      ]) {
        var tries = 0;
        while (find.text(label).evaluate().isEmpty && tries < 12) {
          await tester.drag(find.byType(ListView).last, const Offset(0, -350));
          await tester.pump(const Duration(milliseconds: 250));
          tries++;
        }
        expect(find.text(label), findsWidgets, reason: label);
        if (label == 'Qaza plan') {
          var t2 = 0;
          while (find.textContaining('fatwa nahi').evaluate().isEmpty &&
              t2 < 6) {
            await tester.drag(
              find.byType(ListView).last,
              const Offset(0, -300),
            );
            await tester.pump(const Duration(milliseconds: 250));
            t2++;
          }
          expect(find.textContaining('fatwa nahi'), findsOneWidget);
        }
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('dark theme: har tab aur Settings theme option', (
      tester,
    ) async {
      final store = await freshStore({
        'language': 'ur',
        'onboarded': true,
        'themeModePref': 'dark',
        'premiumTestUnlock': true,
      });
      await pumpApp(tester, store);
      expect(HW.dark, isTrue);
      expect(HW.background, const Color(0xFF0E1512));
      // Har tab kholo, overflow na ho.
      for (final tab in ['Quran Pak', 'Ramadan', 'Settings', 'Home']) {
        await tester.tap(find.text(tab).last);
        await tester.pump(const Duration(milliseconds: 600));
        expect(tester.takeException(), isNull, reason: tab);
      }
      await tester.tap(find.text('Settings').last);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.scrollUntilVisible(
        find.text('App ka theme'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('App ka theme'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.textContaining('Dark (andhera)'), findsOneWidget);
      // Light par wapas: interface foran badal jaye aur save ho.
      await tester.tap(find.text('App ka theme'));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(find.text('Light (roshan)'));
      await tester.pump(const Duration(seconds: 1));
      expect(store.themeModePref, 'light');
      expect(HW.dark, isFalse);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  });
}

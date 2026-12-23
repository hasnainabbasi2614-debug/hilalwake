import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hilalwake/src/app.dart';
import 'package:hilalwake/src/backup.dart';
import 'package:hilalwake/src/backup_ui.dart';
import 'package:hilalwake/src/device.dart';
import 'package:hilalwake/src/notifications.dart';
import 'package:hilalwake/src/prayer_logic.dart';
import 'package:hilalwake/src/qibla_tasbih.dart';
import 'package:hilalwake/src/quran_data.dart';
import 'package:hilalwake/src/quran_pages.dart';
import 'package:hilalwake/src/ramadan_page.dart';
import 'package:hilalwake/src/store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;

/// Marhala 1 UI + Marhala 2 tartib + Marhala 3 nayi cheezein.
Future<AppStore> freshStore([Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final store = AppStore();
  await store.load();
  return store;
}

void main() {
  setUpAll(() => tzdata.initializeTimeZones());

  group('qibla logic', () {
    test('Karachi se Qibla maghrib ki taraf hai', () {
      final bearing = qiblaBearingDegrees(24.8608, 67.0011);
      expect(bearing, inInclusiveRange(260, 275));
      expect(compassDirectionName(bearing, urdu: false), 'West');
      expect(compassDirectionName(bearing, urdu: true), contains('Maghrib'));
    });

    test('London aur New York ke mashhoor bearing', () {
      expect(qiblaBearingDegrees(51.5074, -0.1278), inInclusiveRange(115, 123));
      expect(qiblaBearingDegrees(40.7128, -74.0060), inInclusiveRange(54, 62));
    });

    test('relative angle aur facing', () {
      expect(relativeQiblaAngle(270, 260), 10);
      expect(relativeQiblaAngle(270, 280), -10);
      expect(relativeQiblaAngle(10, 350), 20);
      expect(isFacingQibla(270, 266), isTrue);
      expect(isFacingQibla(270, 250), isFalse);
      expect(kaabaDistanceKm(24.8608, 67.0011), inInclusiveRange(2700, 2900));
    });
  });

  group('tasbih store', () {
    test('33 ka round mukammal, phir nayi ginti, kul jama rehta hai', () async {
      final store = await freshStore();
      store.ensureTasbihDay('2026-12-21');
      for (var i = 0; i < 32; i++) {
        expect(store.incrementTasbih(), isFalse);
      }
      expect(store.incrementTasbih(), isTrue);
      expect(store.tasbihCount, 0);
      expect(store.tasbihTodayTotal, 33);
    });

    test('naya din purani ginti saaf kar deta hai', () async {
      final store = await freshStore();
      store.ensureTasbihDay('2026-12-21');
      store.incrementTasbih();
      store.ensureTasbihDay('2026-12-22');
      expect(store.tasbihCount, 0);
      expect(store.tasbihTodayTotal, 0);
    });

    test(
      'har zikr ki ginti alag save hoti hai, reset sirf chuna zikr',
      () async {
        final store = await freshStore();
        store.ensureTasbihDay('2026-12-22');
        store.incrementTasbih();
        store.incrementTasbih();
        store.tasbihDhikr = 'alhamdulillah';
        store.incrementTasbih();
        expect(store.tasbihCount, 1);
        expect(store.tasbihTotalFor('subhanallah'), 2);
        expect(store.tasbihTodayGrandTotal, 3);
        store.resetTasbih();
        expect(store.tasbihTodayTotal, 0);
        expect(store.tasbihTotalFor('subhanallah'), 2);
        await store.save();
        final reloaded = AppStore();
        await reloaded.load();
        expect(reloaded.tasbihDhikr, 'alhamdulillah');
        expect(reloaded.tasbihTotalFor('subhanallah'), 2);
      },
    );

    test('tasbih/widget/banner flags save-load hote hain', () async {
      final store = await freshStore();
      store
        ..widgetInviteDismissed = true
        ..exactAlarmBannerDismissedAtMillis = 123456
        ..tasbihTarget = 99
        ..tasbihCount = 41
        ..tasbihTodayTotal = 140
        ..tasbihDateKey = '2026-12-21';
      await store.save();
      final reloaded = AppStore();
      await reloaded.load();
      expect(reloaded.widgetInviteDismissed, isTrue);
      expect(reloaded.exactAlarmBannerDismissedAtMillis, 123456);
      expect(reloaded.tasbihTarget, 99);
      expect(reloaded.tasbihCount, 41);
      expect(reloaded.tasbihTodayTotal, 140);
    });
  });

  group('exact alarm banner logic', () {
    const missing = AlarmPermissionStatus(
      notificationsEnabled: true,
      exactAlarmsAllowed: false,
    );
    const granted = AlarmPermissionStatus(
      notificationsEnabled: true,
      exactAlarmsAllowed: true,
    );
    final now = DateTime(2026, 12, 21);

    test('ijazat milte hi banner gayab', () {
      expect(
        shouldShowExactAlarmBanner(
          status: granted,
          dismissedAtMillis: 0,
          now: now,
        ),
        isFalse,
      );
      expect(missing.needsExactAlarmBanner, isTrue);
    });

    test('band karne par ek hafta chhupa, phir wapas', () {
      final dismissed = now
          .subtract(const Duration(days: 2))
          .millisecondsSinceEpoch;
      expect(
        shouldShowExactAlarmBanner(
          status: missing,
          dismissedAtMillis: dismissed,
          now: now,
        ),
        isFalse,
      );
      final old = now.subtract(const Duration(days: 8)).millisecondsSinceEpoch;
      expect(
        shouldShowExactAlarmBanner(
          status: missing,
          dismissedAtMillis: old,
          now: now,
        ),
        isTrue,
      );
    });
  });

  group('surah search Urdu/Arabic', () {
    test('114 Urdu naam maujood hain', () {
      expect(surahUrduNames.length, 114);
      expect(surahInfo(18).urduName, 'الکہف');
      expect(surahInfo(36).urduName, 'یس');
    });

    test('Urdu, Arabic keyboard aur Roman Urdu se milta hai', () {
      expect(surahMatchesSearch(surahInfo(18), 'الکہف'), isTrue);
      // Arabic keyboard wali shakl (ك + ه) bhi chalegi.
      expect(surahMatchesSearch(surahInfo(18), 'الكهف'), isTrue);
      expect(surahMatchesSearch(surahInfo(36), 'yaseen'), isTrue);
      expect(surahMatchesSearch(surahInfo(36), '36'), isTrue);
      expect(surahMatchesSearch(surahInfo(55), 'رحمن'), isTrue);
      expect(surahMatchesSearch(surahInfo(55), 'rehman'), isTrue);
      expect(surahMatchesSearch(surahInfo(2), 'baqarah'), isTrue);
      expect(surahMatchesSearch(surahInfo(2), 'kahf'), isFalse);
    });
  });

  test('method naam asaan, GPS label mein technical time zone nahi', () async {
    expect(methodLabels['karachi'], contains('Pakistan'));
    final store = await freshStore();
    store
      ..useGps = true
      ..gpsLat = 24.86
      ..gpsLng = 67.0
      ..gpsTimeZone = 'Asia/Karachi';
    expect(store.city.label, 'My Location');
    expect(store.city.label, isNot(contains('Asia')));
  });

  // ---------------------------------------------------------- widgets
  Future<void> pump320(WidgetTester tester, Widget child) async {
    // Device channel ka jawab test mein foran mile, warna
    // widget/battery wale future latke rehte hain.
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
          child: child,
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('welcome: pehle khoobiyan, phir sheher/ijazat (320dp)', (
    tester,
  ) async {
    final store = await freshStore({'language': 'ur'});
    await pump320(
      tester,
      HilalWakeApp(store: store, notifications: NotificationService()),
    );
    expect(find.text('Mukammal Quran Pak'), findsOneWidget);
    expect(find.text('Har namaz par asal azan'), findsOneWidget);
    expect(find.text('Location ki ijazat dein'), findsNothing);
    await tester.scrollUntilVisible(find.text('Shuru karein'), 200);
    await tester.tap(find.text('Shuru karein'));
    await tester.pump();
    expect(find.text('Location ki ijazat dein'), findsOneWidget);
    expect(find.text('Apna sheher khud chunein'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('maujooda user ko welcome dobara nahi; Home par Asia/Karachi '
      'nahi, Qibla/Tasbih entry hai (320dp)', (tester) async {
    final store = await freshStore({'language': 'ur', 'onboarded': true});
    await pump320(
      tester,
      HilalWakeApp(store: store, notifications: NotificationService()),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Mukammal Quran Pak'), findsNothing);
    expect(find.textContaining('Asia/Karachi'), findsNothing);
    expect(find.text('Karachi, Pakistan'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Qibla ki simt'), 200);
    expect(find.text('Tasbih counter'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Ramadan page: chips, hadith card, tracker, nafl/30-din '
      'buttons (320dp)', (tester) async {
    final store = await freshStore({'language': 'ur', 'onboarded': true});
    String t(String key) => key;
    await pump320(
      tester,
      Scaffold(
        body: RamadanPage(store: store, t: t, onChanged: () async {}),
      ),
    );
    // Shortcut chips oopar.
    expect(find.widgetWithText(InkWell, 'Alarm'), findsOneWidget);
    expect(find.widgetWithText(InkWell, 'Tracker'), findsOneWidget);
    // Tracker chip scroll kar ke tracker par le jata hai.
    await tester.tap(find.widgetWithText(InkWell, 'Tracker'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('rozaTracker'), findsWidgets);
    // Aanay walay din band hain (Ramadan ke aakhri din ke ilawa).
    final chips = tester
        .widgetList<FilterChip>(find.byType(FilterChip))
        .toList();
    expect(chips.length, greaterThanOrEqualTo(30));
    final hijri = store.hijriDateFor(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );
    if (!(hijri.month == 9 && hijri.day >= 30)) {
      expect(chips.any((c) => c.onSelected == null), isTrue);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('hadith: ek card + Aur ahadith list page, ayat alag label', (
    tester,
  ) async {
    final store = await freshStore({'language': 'ur', 'onboarded': true});
    String t(String key) => key;
    await pump320(
      tester,
      Scaffold(
        body: RamadanPage(store: store, t: t, onChanged: () async {}),
      ),
    );
    await tester.tap(find.widgetWithText(InkWell, 'Hadith'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('Aaj ki hadith'), findsWidgets);
    await tester.scrollUntilVisible(find.text('Aur ahadith'), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Aur ahadith'));
    await tester.pumpAndSettle();
    expect(find.text('Mustanad ahadith'), findsOneWidget);
    expect(find.text('Ramadan aur roze ki ahadith'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('ye hadith nahi hai'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('ye hadith nahi hai'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('iftar dua: hawale Tafseel dabane par khulte hain', (
    tester,
  ) async {
    final store = await freshStore({'language': 'ur', 'onboarded': true});
    // Asal strings app.dart mein hain; yahan pehchan ke liye key hi
    // text banegi, is liye hawala key se check hoga.
    String t(String key) => key;
    await pump320(
      tester,
      Scaffold(
        body: RamadanPage(store: store, t: t, onChanged: () async {}),
      ),
    );
    await tester.tap(find.widgetWithText(InkWell, 'Duayein'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.scrollUntilVisible(find.textContaining('Tafseel'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('duaHanafiSource'), findsNothing);
    await tester.tap(find.textContaining('Tafseel'));
    await tester.pumpAndSettle();
    expect(find.text('duaHanafiSource'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Qibla page: sensor ke sath facing, baghair sensor static', (
    tester,
  ) async {
    final store = await freshStore({'language': 'ur', 'onboarded': true});
    final bearing = qiblaBearingDegrees(
      store.city.latitude,
      store.city.longitude,
    );
    await pump320(
      tester,
      QiblaPage(
        store: store,
        headingStream: Stream.value((heading: bearing, accuracy: 3)),
      ),
    );
    await tester.pump();
    expect(find.textContaining('Qibla ki taraf rukh'), findsOneWidget);
    expect(find.textContaining('${bearing.round()}°'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    await pump320(
      tester,
      QiblaPage(store: store, headingStream: Stream.value(null)),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    await tester.scrollUntilVisible(
      find.textContaining('compass sensor nahi hai'),
      200,
    );
    expect(find.textContaining('compass sensor nahi hai'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tasbih page: tap se ginti, 99 target (320dp)', (tester) async {
    final store = await freshStore({'language': 'ur', 'onboarded': true});
    var saves = 0;
    await pump320(
      tester,
      TasbihPage(store: store, onSave: () async => saves++),
    );
    expect(find.text('SubhanAllah'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('0'), 200);
    await tester.ensureVisible(find.text('0'));
    await tester.pump();
    await tester.tap(find.text('0'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(store.tasbihCount, 1);
    expect(find.text('1'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('99'), 200);
    await tester.tap(find.text('99'));
    await tester.pump();
    expect(store.tasbihTarget, 99);
    expect(saves, greaterThan(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('backup UI: export dialog aur import merge (320dp)', (
    tester,
  ) async {
    final store = await freshStore({'language': 'ur', 'onboarded': true});
    var changed = 0;
    await pump320(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: BackupSection(store: store, onChanged: () async => changed++),
        ),
      ),
    );
    await tester.scrollUntilVisible(
      find.text('Backup text mein export karein'),
      200,
    );
    await tester.tap(find.text('Backup text mein export karein'));
    await tester.pumpAndSettle();
    expect(find.text('Backup tayyar hai'), findsOneWidget);
    expect(find.text('Copy karein'), findsOneWidget);
    expect(find.text('Share karein'), findsOneWidget);
    await tester.tap(find.text('Band karein'));
    await tester.pumpAndSettle();

    // Import: doosray store ka backup merge.
    final other = await freshStore({'language': 'en'});
    other.bookmarks = [
      const Bookmark(surah: 36, ayah: 1, page: 440, createdAt: 1),
    ];
    final backupText = exportBackupJson(other);
    await tester.scrollUntilVisible(
      find.text('Backup text import karein'),
      200,
    );
    await tester.tap(find.text('Backup text import karein'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), backupText);
    await tester.tap(find.text('Backup check karein'));
    await tester.pumpAndSettle();
    expect(find.text('Backup mil gaya'), findsOneWidget);
    expect(find.textContaining('Bookmarks: 1'), findsOneWidget);
    await tester.tap(find.text('Merge karein'));
    await tester.pumpAndSettle();
    expect(store.bookmarks.length, 1);
    expect(changed, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('widget card X se band hota hai', (tester) async {
    var dismissed = false;
    String t(String key) => key;
    await pump320(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: WidgetInviteCard(
            t: t,
            onChanged: () async {},
            onDismiss: () async => dismissed = true,
          ),
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    expect(dismissed, isTrue);
    expect(tester.takeException(), isNull);
  });
  _extraTests();
}

class _FakeNotifications extends NotificationService {
  _FakeNotifications(this.status, {this.outcome});
  AlarmPermissionStatus status;

  /// Tap par kya natija mile; null = haalat ke hisaab se.
  final ExactAlarmRequestOutcome? outcome;
  bool requested = false;
  int scheduleCount = 0;
  @override
  Future<AlarmPermissionStatus> alarmPermissionStatus() async => status;
  @override
  Future<bool> hasExactAlarmPermission() async => status.exactAlarmsAllowed;
  @override
  Future<ExactAlarmRequestOutcome> requestExactAlarmPermission() async {
    requested = true;
    final result =
        outcome ??
        (status.exactAlarmsAllowed
            ? ExactAlarmRequestOutcome.alreadyGranted
            : ExactAlarmRequestOutcome.notGranted);
    if (result == ExactAlarmRequestOutcome.granted ||
        result == ExactAlarmRequestOutcome.alreadyGranted) {
      status = AlarmPermissionStatus(
        notificationsEnabled: status.notificationsEnabled,
        exactAlarmsAllowed: true,
      );
    }
    return result;
  }

  @override
  Future<int> scheduleAll(AppStore store) async {
    scheduleCount++;
    return 0;
  }
}

void _extraTests() {
  Future<void> pump320(WidgetTester tester, Widget child) async {
    // Device channel ka jawab test mein foran mile, warna
    // widget/battery wale future latke rehte hain.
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
          child: child,
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('exact alarm banner: dikhta hai, X se band, ijazat par gayab', (
    tester,
  ) async {
    final store = await freshStore({'language': 'ur', 'onboarded': true});
    final fake = _FakeNotifications(
      const AlarmPermissionStatus(
        notificationsEnabled: true,
        exactAlarmsAllowed: false,
      ),
    );
    await pump320(tester, HilalWakeApp(store: store, notifications: fake));
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      find.text('Azan waqt par bajane ke liye ye ijazat dein'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Band karein'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(store.exactAlarmBannerDismissedAtMillis, greaterThan(0));
    expect(
      find.text('Azan waqt par bajane ke liye ye ijazat dein'),
      findsNothing,
    );
    await tester.pumpWidget(const SizedBox());

    final store2 = await freshStore({'language': 'ur', 'onboarded': true});
    await pump320(
      tester,
      HilalWakeApp(
        store: store2,
        notifications: _FakeNotifications(
          const AlarmPermissionStatus(
            notificationsEnabled: true,
            exactAlarmsAllowed: true,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.text('Azan waqt par bajane ke liye ye ijazat dein'),
      findsNothing,
    );
    await tester.pumpWidget(const SizedBox());
  });

  test('alarm permission: har natijay ka paighaam hai, khamoshi nahi', () {
    expect(
      exactAlarmOutcomeMessageKey(ExactAlarmRequestOutcome.alreadyGranted),
      'alarmPermissionGranted',
    );
    expect(
      exactAlarmOutcomeMessageKey(ExactAlarmRequestOutcome.granted),
      'alarmPermissionGranted',
    );
    expect(
      exactAlarmOutcomeMessageKey(ExactAlarmRequestOutcome.notGranted),
      'alarmPermissionNotGranted',
    );
    expect(
      exactAlarmOutcomeMessageKey(ExactAlarmRequestOutcome.failed),
      'alarmPermissionFailed',
    );
    // Native fallback se page khula: paighaam resume par aata hai.
    expect(
      exactAlarmOutcomeMessageKey(ExactAlarmRequestOutcome.openedSettings),
      isNull,
    );
  });

  test('native exact-alarm fallback channel ka jawab wapas aata hai', () async {
    const channel = MethodChannel('hilalwake/device');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'openExactAlarmSettings');
      return true;
    });
    expect(await DeviceService().openExactAlarmSettings(), isTrue);

    messenger.setMockMethodCallHandler(channel, (call) async => false);
    expect(await DeviceService().openExactAlarmSettings(), isFalse);

    messenger.setMockMethodCallHandler(channel, (call) async {
      throw PlatformException(code: 'no-settings');
    });
    expect(await DeviceService().openExactAlarmSettings(), isFalse);
  });

  testWidgets('Settings alarm tile: ijazat mili ho to haalat likhi hai, '
      'tap par paighaam aata hai (button mara hua nahi)', (tester) async {
    final store = await freshStore({'language': 'ur', 'onboarded': true});
    final fake = _FakeNotifications(
      const AlarmPermissionStatus(
        notificationsEnabled: true,
        exactAlarmsAllowed: true,
      ),
    );
    await pump320(tester, HilalWakeApp(store: store, notifications: fake));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Settings'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.scrollUntilVisible(
      find.text('Alarm ki ijazat'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Alarm ki ijazat'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.text('Ijazat mil gayi hai — azan bilkul waqt par bajegi'),
      findsOneWidget,
    );
    await tester.tap(find.text('Alarm ki ijazat'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(fake.requested, isTrue);
    // Subtitle + SnackBar: wahi paighaam do jagah.
    expect(
      find.text('Ijazat mil gayi hai — azan bilkul waqt par bajegi'),
      findsNWidgets(2),
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Settings alarm tile: ijazat na mili ho to hidayat, '
      'milne par haalat badal jati hai aur alarm dobara schedule', (
    tester,
  ) async {
    final store = await freshStore({'language': 'ur', 'onboarded': true});
    final fake = _FakeNotifications(
      const AlarmPermissionStatus(
        notificationsEnabled: true,
        exactAlarmsAllowed: false,
      ),
      outcome: ExactAlarmRequestOutcome.granted,
    );
    await pump320(tester, HilalWakeApp(store: store, notifications: fake));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Settings'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.scrollUntilVisible(
      find.text('Alarm ki ijazat'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Alarm ki ijazat'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.textContaining('Ijazat nahi mili — tap karke setting kholein'),
      findsOneWidget,
    );
    final scheduledBefore = fake.scheduleCount;
    await tester.tap(find.text('Alarm ki ijazat'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.text('Ijazat mil gayi hai — azan bilkul waqt par bajegi'),
      findsNWidgets(2),
    );
    expect(fake.scheduleCount, greaterThan(scheduledBefore));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('exact alarm banner: ijazat na mile to saaf paighaam, '
      'banner baqi rehta hai', (tester) async {
    final store = await freshStore({'language': 'ur', 'onboarded': true});
    final fake = _FakeNotifications(
      const AlarmPermissionStatus(
        notificationsEnabled: true,
        exactAlarmsAllowed: false,
      ),
      outcome: ExactAlarmRequestOutcome.notGranted,
    );
    await pump320(tester, HilalWakeApp(store: store, notifications: fake));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.ensureVisible(find.text('Ijazat dein'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Ijazat dein'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(fake.requested, isTrue);
    expect(find.textContaining('Ijazat abhi bhi nahi mili'), findsOneWidget);
    expect(
      find.text('Azan waqt par bajane ke liye ye ijazat dein'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Settings: Hijri adjustment, namaz stepper, backup, '
      'notifications farq (320dp)', (tester) async {
    final store = await freshStore({'language': 'ur', 'onboarded': true});
    await pump320(
      tester,
      HilalWakeApp(
        store: store,
        notifications: _FakeNotifications(
          const AlarmPermissionStatus(
            notificationsEnabled: true,
            exactAlarmsAllowed: true,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Settings'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.scrollUntilVisible(
      find.text('Islamic tareekh theek karein (chaand ke hisaab se)'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('+1 din'));
    await tester.pump();
    await tester.tap(find.text('+1 din'));
    await tester.pump();
    expect(store.hijriAdjustmentDays, 1);
    await tester.scrollUntilVisible(
      find.text('Namaz ke waqt masjid se milayein'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byTooltip('Fajr +1 min'));
    await tester.pump();
    await tester.tap(find.byTooltip('Fajr +1 min'));
    await tester.pump();
    expect(store.prayerAdjustmentFor('Fajr'), 1);
    await tester.scrollUntilVisible(
      find.text('Tamam notifications (master switch)'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('master switch hai'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Backup file save karein'), 300);
    expect(find.text('Backup file se import karein'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Ramadan se Nafli aur 30-din alag pages khulte hain', (
    tester,
  ) async {
    final store = await freshStore({'language': 'ur', 'onboarded': true});
    String t(String key) => key;
    await pump320(
      tester,
      Scaffold(
        body: RamadanPage(store: store, t: t, onChanged: () async {}),
      ),
    );
    await tester.scrollUntilVisible(
      find.widgetWithText(ListTile, 'thirtyDays'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(ListTile, 'thirtyDays'));
    await tester.pumpAndSettle();
    expect(find.byType(ThirtyDaysPage), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.widgetWithText(ListTile, 'naflTitle'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(ListTile, 'naflTitle'));
    await tester.pumpAndSettle();
    expect(find.byType(NaflPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Quran: bookmark hidayat aur Urdu naam se surah search', (
    tester,
  ) async {
    final store = await freshStore({'language': 'ur', 'onboarded': true});
    String t(String key) => key;
    await pump320(
      tester,
      Scaffold(
        body: QuranHomePage(store: store, t: t, onChanged: () async {}),
      ),
    );
    expect(find.text('bookmarkHint'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await pump320(
      tester,
      SurahIndexPage(store: store, t: t, onChanged: () async {}),
    );
    await tester.enterText(find.byType(TextField), 'الکہف');
    await tester.pump();
    expect(find.text('Al-Kahf'), findsOneWidget);
    expect(find.text('Al-Baqarah'), findsNothing);
    await tester.enterText(find.byType(TextField), 'yaseen');
    await tester.pump();
    expect(find.text('Ya-Sin'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

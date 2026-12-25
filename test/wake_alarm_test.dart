import 'package:flutter_test/flutter_test.dart';
import 'package:hilalwake/src/design.dart';
import 'package:hilalwake/src/notifications.dart';
import 'package:hilalwake/src/ramadan_page.dart';
import 'package:hilalwake/src/store.dart';
import 'package:hilalwake/src/wake_alarm_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;

/// "Main uth gaya" repeat alarm — bilkul free, koi lock nahi
/// (Ali ka faisla 2026-12-25: premium poora khatam, app simple).
Future<AppStore> freshStore([Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final store = AppStore();
  await store.load();
  return store;
}

void main() {
  setUpAll(() => tzdata.initializeTimeZones());
  tearDown(() => HW.dark = false);

  group('wake alarm store', () {
    test('purani keys se migration, hataya data ignore, crash nahi',
        () async {
      final store = await freshStore({
        'ibadatWakeEnabled': true,
        'ibadatWakeRepeatMinutes': 15,
        'ibadatAwakeDateKey': '2026-12-25',
        'premiumTestUnlock': true,
        'naflDays': ['2026-12-24'],
        'namazRecord': '{"2026-12-24":{"Fajr":"parhi"}}',
        'taraweehEnabled': true,
        'quranDailyGoalPages': 10,
      });
      expect(store.wakeAlarmEnabled, isTrue);
      expect(store.wakeRepeatMinutes, 15);
      expect(store.awakeDateKey, '2026-12-25');
    });

    test('wake settings save/reload', () async {
      final store = await freshStore();
      store.wakeAlarmEnabled = true;
      store.wakeRepeatMinutes = 5;
      store.awakeDateKey = '2026-12-26';
      await store.save();
      final reloaded = AppStore();
      await reloaded.load();
      expect(reloaded.wakeAlarmEnabled, isTrue);
      expect(reloaded.wakeRepeatMinutes, 5);
      expect(reloaded.awakeDateKey, '2026-12-26');
    });

    test('alarm slots: sirf 3 wake repeats, hataye slots gayab', () {
      expect(AlarmSlot.wakeRepeat1.slotIndex, 10);
      expect(AlarmSlot.wakeRepeat2.slotIndex, 13);
      expect(AlarmSlot.wakeRepeat3.slotIndex, 14);
      expect(estimateMaxAlarmNotifications(), 30 * 9 + 1);
    });
  });

  Future<void> pump320(WidgetTester tester, Widget child) async {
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

  testWidgets('wake page free: controls foran, koi lock nahi (320dp)',
      (tester) async {
    final store = await freshStore({'language': 'ur', 'onboarded': true});
    String t(String key) => key;
    await pump320(
      tester,
      WakeAlarmPage(store: store, t: t, onChanged: () async {}),
    );
    expect(find.text('wakeAlarm'), findsWidgets);
    expect(find.byType(SwitchListTile), findsOneWidget);
    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();
    expect(store.wakeAlarmEnabled, isTrue);
    await tester.scrollUntilVisible(find.text('awakeButton'), 200);
    await tester.tap(find.text('awakeButton'));
    await tester.pump();
    expect(store.awakeDateKey, isNotEmpty);
    await tester.scrollUntilVisible(find.text('awakeDone'), 200);
    expect(find.text('awakeDone'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wake control Ramadan tab mein, dark 320dp', (tester) async {
    HW.dark = true;
    final store = await freshStore({'language': 'ur', 'onboarded': true});
    String t(String key) => key;
    await pump320(
      tester,
      Scaffold(
        body: RamadanPage(store: store, t: t, onChanged: () async {}),
      ),
    );
    await tester.scrollUntilVisible(find.text('wakeAlarm'), 300,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('wakeAlarm'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}

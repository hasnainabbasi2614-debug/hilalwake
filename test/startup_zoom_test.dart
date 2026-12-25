import 'package:flutter_test/flutter_test.dart';
import 'package:hilalwake/src/notifications.dart';
import 'package:hilalwake/src/quran_pages.dart';
import 'package:hilalwake/src/store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;

/// Startup susti fix + Mushaf zoom + surah font size.
void main() {
  setUpAll(() => tzdata.initializeTimeZones());

  Future<AppStore> loadedStore([Map<String, Object> values = const {}]) async {
    SharedPreferences.setMockInitialValues(values);
    final store = AppStore();
    await store.load();
    return store;
  }

  test('alarm fingerprint mein tareekh nahi — roz reschedule nahi', () async {
    final store = await loadedStore();
    final service = NotificationService();
    final fp = service.alarmScheduleFingerprint(store, true);
    final now = DateTime.now();
    expect(fp.contains('${now.year}-${now.month}-${now.day}'), isFalse);
    // Wahi settings = wahi fingerprint (skip hoga, alarm dobara nahi).
    expect(service.alarmScheduleFingerprint(store, true), fp);
    // Setting badle to fingerprint badle (reschedule lazmi hai).
    store.sehriWakeMinutes = 45;
    expect(service.alarmScheduleFingerprint(store, true), isNot(fp));
  });

  test('quran font scale save/load aur clamp', () async {
    final store = await loadedStore({'quranFontScale': 3.0});
    expect(store.quranFontScale, 1.5);
    store.quranFontScale = 1.3;
    await store.save();
    final again = AppStore();
    await again.load();
    expect(again.quranFontScale, 1.3);
  });

  testWidgets('mushaf page double-tap zoom + reset, 320dp dark', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = await loadedStore();
    store.quranDarkMode = true;
    await tester.pumpWidget(
      MaterialApp(
        home: MushafReaderPage(
          store: store,
          t: (key) => key,
          onChanged: () async {},
          initialPage: 5,
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsWidgets);
    // Double-tap: zoom in, reset button aa jaye.
    final center = tester.getCenter(find.byType(InteractiveViewer).first);
    await tester.tapAt(center);
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tapAt(center);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.zoom_out_map), findsOneWidget);
    // Reset: button gayab, layout theek.
    await tester.tap(find.byIcon(Icons.zoom_out_map));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.zoom_out_map), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

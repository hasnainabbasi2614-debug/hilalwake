import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hilalwake/src/bundled_quran.dart';
import 'package:hilalwake/src/quran_api.dart';
import 'package:hilalwake/src/quran_data.dart';
import 'package:hilalwake/src/quran_marks.dart';
import 'package:hilalwake/src/quran_pages.dart';
import 'package:hilalwake/src/store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tilawat nishanaat: ruku (556), hizb quarters (240), sajdah (15),
/// manzil (7) — bundled offline in assets/quran/marks.json.gz and
/// shown on the mushaf page and in the surah reader.
QuranMarks loadMarks() {
  final file = File('assets/quran/marks.json.gz');
  if (!file.existsSync()) throw StateError('missing marks bundle');
  return QuranMarks.parseJson(
    BundledQuran.decodeGzipBytes(file.readAsBytesSync()),
  );
}

void main() {
  group('marks data', () {
    final marks = loadMarks();

    test('counts match the well-known numbers', () {
      expect(marks.rukuEnds.length, 556);
      expect(marks.hizbQuarterStarts.length, 240);
      // Source includes the second sajdah of Al-Hajj (22:77);
      // the Hanafi count of 14 excludes it.
      expect(marks.sajdahs.length, 15);
      expect(marks.manzilStarts.length, 7);
    });

    test('numbers run 1..N in order with no gaps', () {
      expect(marks.rukuEnds.values.toList(), [
        for (var i = 1; i <= 556; i++) i,
      ]);
      expect(marks.hizbQuarterStarts.values.toList(), [
        for (var i = 1; i <= 240; i++) i,
      ]);
      expect(marks.manzilStarts.values.toList(), [1, 2, 3, 4, 5, 6, 7]);
    });

    test('well-known places', () {
      // Pehla sajdah: Surah Al-A'raf ki aakhri ayah.
      expect(marks.sajdahAt(7, 206), 1);
      expect(marks.sajdahAt(96, 19), 15);
      expect(marks.sajdahAt(22, 77), 7);
      // Al-Fatihah poori aik ruku hai; Al-Baqarah ke 40 ruku hain
      // (kul number 2..41), aakhri ruku 114:6 par khatam hota hai.
      expect(marks.rukuEndingAt(1, 7), 1);
      expect(marks.rukuEndingAt(2, 7), 2);
      expect(marks.rukuEndingAt(2, 286), 41);
      expect(marks.rukuEndingAt(114, 6), 556);
      // Pehla rub' 2:26 se, pehla nisf 2:44 se, juz 2 ka aaghaz 2:142.
      expect(marks.hizbQuarterStartingAt(2, 26), 2);
      expect(marks.hizbQuarterStartingAt(2, 44), 3);
      expect(marks.hizbQuarterStartingAt(2, 142), 9);
      // Manzil ke aaghaz: 1, 5, 10, 17, 26, 37, 50 surah se.
      expect(marks.manzilStartingAt(5, 1), 2);
      expect(marks.manzilStartingAt(50, 1), 7);
    });

    test('every mark points at a real ayah', () {
      for (final map in [
        marks.rukuEnds,
        marks.hizbQuarterStarts,
        marks.sajdahs,
        marks.manzilStarts,
      ]) {
        for (final key in map.keys) {
          final parts = key.split(':').map(int.parse).toList();
          expect(parts[0], inInclusiveRange(1, 114), reason: key);
          expect(
            parts[1],
            inInclusiveRange(1, surahInfo(parts[0]).ayahCount),
            reason: key,
          );
        }
      }
    });

    test('hizb-quarter labels cycle ruba/nisf/thalatha/hizb', () {
      expect(hizbQuarterArabicLabel(1), 'جزء'); // juz 1 start
      expect(hizbQuarterArabicLabel(2), 'ربع');
      expect(hizbQuarterArabicLabel(3), 'نصف');
      expect(hizbQuarterArabicLabel(4), 'ثلاثة أرباع');
      expect(hizbQuarterArabicLabel(5), 'حزب');
      expect(hizbQuarterArabicLabel(9), 'جزء'); // juz 2 start
      expect(hizbQuarterRomanLabel(2), contains("Rub'a"));
      expect(hizbQuarterRomanLabel(3), contains('Nisf'));
    });
  });

  group('marks display at 320dp', () {
    Future<AppStore> loadedStore() async {
      SharedPreferences.setMockInitialValues({});
      final store = AppStore();
      await store.load();
      return store;
    }

    void narrow(WidgetTester tester) {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    testWidgets('surah reader shows ruku chip, no overflow', (tester) async {
      narrow(tester);
      await tester.pumpWidget(
        MaterialApp(
          home: SurahReaderPage(
            store: await loadedStore(),
            t: (key) => key,
            meta: SurahMeta.fromInfo(surahInfo(1)),
            onChanged: () async {},
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 500)),
      );
      await tester.pumpAndSettle();
      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable).last,
      );
      scrollable.position.jumpTo(scrollable.position.maxScrollExtent - 250);
      await tester.pumpAndSettle();
      expect(find.textContaining('rukuMark 1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
    testWidgets('mushaf page 5 shows ruku and ruba marks, no overflow', (
      tester,
    ) async {
      narrow(tester);
      await tester.pumpWidget(
        MaterialApp(
          home: MushafReaderPage(
            store: await loadedStore(),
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
      // 2:25 ke baad rub' ka ۞ ربع, 2:29 par ruku 4 khatam (ع 4).
      expect(find.text('ع 4'), findsOneWidget);
      expect(find.text('۞ ربع'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

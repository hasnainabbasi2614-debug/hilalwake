import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hilalwake/src/bundled_quran.dart';
import 'package:hilalwake/src/quran_api.dart';
import 'package:hilalwake/src/quran_data.dart';

/// Verifies the shipped offline Quran bundle (assets/quran/*.json.gz,
/// built by tool/build_quran_bundle.py) is complete: the whole Quran —
/// Arabic, Urdu, English and all 604 mushaf pages — must work with no
/// internet from the very first open. Bundle files are read straight
/// from disk here; in the app they load via rootBundle (BundledQuran).
String readBundle(String name) {
  final file = File('assets/quran/$name');
  expect(file.existsSync(), isTrue, reason: 'missing bundle file $name');
  return BundledQuran.decodeGzipBytes(file.readAsBytesSync());
}

void main() {
  group('offline bundle completeness', () {
    test('Arabic: 114 surahs, 6236 non-empty ayahs with page + juz', () {
      final arabic = BundledQuran.parseArabicJson(readBundle('arabic.json.gz'));
      expect(arabic.length, 114);
      var total = 0;
      for (var s = 0; s < 114; s++) {
        expect(
          arabic[s].length,
          surahs[s].ayahCount,
          reason: 'surah ${s + 1} ayah count',
        );
        for (final ayah in arabic[s]) {
          expect(ayah.text.trim(), isNotEmpty);
          expect(ayah.page, inInclusiveRange(1, 604));
          expect(ayah.juzz, inInclusiveRange(1, 30));
          total++;
        }
      }
      expect(total, 6236);
      // Spot checks: first and last ayah, and a long surah boundary.
      expect(arabic[0].length, 7);
      expect(arabic[1].length, 286);
      expect(arabic[113].length, 6);
      expect(arabic[0].first.page, 1);
      expect(arabic[113].last.page, 604);
    });

    for (final (file, name) in [
      ('urdu.json.gz', 'Urdu (ur.jalandhry)'),
      ('english.json.gz', 'English (en.sahih)'),
    ]) {
      test('$name: 114 surahs, 6236 non-empty ayahs', () {
        final translation = BundledQuran.parseTranslationJson(readBundle(file));
        expect(translation.length, 114);
        var total = 0;
        for (var s = 0; s < 114; s++) {
          expect(
            translation[s].length,
            surahs[s].ayahCount,
            reason: 'surah ${s + 1} ayah count',
          );
          for (final ayah in translation[s]) {
            expect(ayah.trim(), isNotEmpty);
            total++;
          }
        }
        expect(total, 6236);
      });
    }

    test('mushaf: 604 pages, every page has lines + verses', () {
      final pages = BundledQuran.parseMushafPagesJson(
        readBundle('mushaf_pages.json.gz'),
      );
      expect(pages.length, 604);
      var totalVerses = 0;
      for (var i = 0; i < 604; i++) {
        final page = decodeMushafPageMap(pages[i]);
        expect(page.page, i + 1);
        expect(page.juzz, inInclusiveRange(1, 30));
        expect(page.verses, isNotEmpty, reason: 'page ${i + 1} verses');
        expect(page.lines, isNotEmpty, reason: 'page ${i + 1} lines');
        for (final line in page.lines) {
          expect(line.words, isNotEmpty, reason: 'page ${i + 1} line words');
          for (final word in line.words) {
            expect(word.text.trim(), isNotEmpty);
            expect(word.surah, inInclusiveRange(1, 114));
            expect(word.ayah, greaterThanOrEqualTo(1));
          }
        }
        totalVerses += page.verses.length;
      }
      // Every ayah of the Quran appears on exactly one mushaf page.
      expect(totalVerses, 6236);
    });

    test('page 1 holds 1:1..1:7 and page 604 holds surahs 112-114', () {
      final pages = BundledQuran.parseMushafPagesJson(
        readBundle('mushaf_pages.json.gz'),
      );
      final first = decodeMushafPageMap(pages.first);
      expect(first.verses.map((v) => v.key).toList(), [
        '1:1',
        '1:2',
        '1:3',
        '1:4',
        '1:5',
        '1:6',
        '1:7',
      ]);
      expect(first.juzz, 1);
      final last = decodeMushafPageMap(pages.last);
      expect(last.page, 604);
      expect(last.juzz, 30);
      expect(last.verses.map((v) => v.surah).toSet(), {112, 113, 114});
      expect(last.verses.last.key, '114:6');
      expect(last.surahsStarting, [112, 113, 114]);
    });

    // Regression guard for the 2026-12-25 full-text audit (bundle
    // compared ayah-by-ayah with AlQuran Cloud, Tanzil Uthmani and
    // Quran.com): known upstream typos must stay corrected in the
    // shipped bundle. See CORRECTIONS in tool/build_quran_bundle.py.
    test('known source typos stay corrected, no BOM anywhere', () {
      final arabic = BundledQuran.parseArabicJson(readBundle('arabic.json.gz'));
      for (final surah in arabic) {
        for (final ayah in surah) {
          expect(ayah.text.contains('\uFEFF'), isFalse);
        }
      }
      expect(arabic[0][0].text.startsWith('بِسْمِ'), isTrue); // 1:1
      expect(arabic[94][0].text.startsWith('بِسْمِ'), isTrue); // 95:1
      expect(arabic[96][0].text.startsWith('بِسْمِ'), isTrue); // 97:1
      expect(arabic[11][38].text.contains('يَٰصَٰحِبَىِ'), isTrue); // 12:39
      expect(arabic[11][38].text.contains('يَٰصَىٰحِبَىِ'), isFalse);
      expect(arabic[11][40].text.contains('يَٰصَٰحِبَىِ'), isTrue); // 12:41
      expect(arabic[11][40].text.contains('يَٰصَىٰحِبَىِ'), isFalse);
      final urdu = BundledQuran.parseTranslationJson(
        readBundle('urdu.json.gz'),
      );
      expect(urdu[5][43].contains('جو ان کو کی گئی تھی'), isTrue); // 6:44
    });

    test('bundled editions are exactly Urdu + English', () {
      expect(BundledQuran.isBundledTranslation('ur.jalandhry'), isTrue);
      expect(BundledQuran.isBundledTranslation('en.sahih'), isTrue);
      expect(BundledQuran.isBundledTranslation('bn.bengali'), isFalse);
      expect(BundledQuran.isBundledTranslation(null), isFalse);
      expect(BundledQuran.translation('bn.bengali'), isNull);
    });
  });
}

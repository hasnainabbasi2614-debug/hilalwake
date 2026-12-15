import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hilalwake/src/quran_api.dart';
import 'package:hilalwake/src/quran_data.dart';
import 'package:hilalwake/src/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('mushaf page helpers', () {
    test('page numbers clamp into 1-604', () {
      expect(clampMushafPage(0), 1);
      expect(clampMushafPage(-50), 1);
      expect(clampMushafPage(1), 1);
      expect(clampMushafPage(300), 300);
      expect(clampMushafPage(604), 604);
      expect(clampMushafPage(605), 604);
      expect(isValidMushafPage(604), isTrue);
      expect(isValidMushafPage(605), isFalse);
      expect(isValidMushafPage(0), isFalse);
    });

    test('juzz mapping follows Madani mushaf start pages', () {
      expect(juzzForPage(1), 1);
      expect(juzzForPage(21), 1);
      expect(juzzForPage(22), 2);
      expect(juzzForPage(41), 2);
      expect(juzzForPage(42), 3);
      expect(juzzForPage(582), 30);
      expect(juzzForPage(604), 30);
    });

    test('surah metadata is complete and ordered', () {
      expect(surahs.length, 114);
      expect(surahs.first.englishName, 'Al-Fatihah');
      expect(surahs.first.startPage, 1);
      expect(surahs[1].englishName, 'Al-Baqarah');
      expect(surahs[1].ayahCount, 286);
      expect(surahs[1].revelation, 'Madani');
      expect(surahs.last.englishName, 'An-Nas');
      expect(surahs.last.startPage, 604);
      var previous = 0;
      for (final s in surahs) {
        expect(s.startPage, greaterThanOrEqualTo(previous));
        expect(s.startPage, inInclusiveRange(1, 604));
        previous = s.startPage;
      }
      expect(ajza.length, 30);
      expect(ajza.first.startPage, 1);
      expect(ajza.last.number, 30);
      expect(ajza.last.startSurah, 78);
    });

    test('surahs starting on a page and bismillah rule', () {
      expect(surahsStartingOnPage(1).map((s) => s.number), [1]);
      expect(surahsStartingOnPage(604).map((s) => s.number), [112, 113, 114]);
      expect(surahForPage(49).number, 2);
      expect(surahForPage(50).number, 3);
      expect(surahHasBismillahHeader(1), isFalse);
      expect(surahHasBismillahHeader(9), isFalse);
      expect(surahHasBismillahHeader(2), isTrue);
      expect(surahHasBismillahHeader(36), isTrue);
    });
  });

  group('mushaf page parsing', () {
    final sample = jsonEncode({
      'verses': [
        {
          'verse_key': '2:1',
          'juz_number': 1,
          'words': [
            {
              'text_uthmani': 'الٓمٓ',
              'line_number': 3,
              'char_type_name': 'word',
            },
            {'text_uthmani': '١', 'line_number': 3, 'char_type_name': 'end'},
          ],
        },
        {
          'verse_key': '2:2',
          'juz_number': 1,
          'words': [
            {
              'text_uthmani': 'ذَٰلِكَ',
              'line_number': 3,
              'char_type_name': 'word',
            },
            {
              'text_uthmani': 'ٱلْكِتَـٰبُ',
              'line_number': 4,
              'char_type_name': 'word',
            },
            {'text_uthmani': '٢', 'line_number': 4, 'char_type_name': 'end'},
          ],
        },
      ],
    });

    test('words group into printed lines with end markers', () {
      final page = parseMushafPage(sample, 2);
      expect(page.page, 2);
      expect(page.juzz, 1);
      expect(page.verses.map((v) => v.key), ['2:1', '2:2']);
      expect(page.lines.length, 2);
      expect(page.lines.first.lineNumber, 3);
      expect(page.lines.first.words.length, 3);
      expect(page.lines.first.words[1].isEndMarker, isTrue);
      expect(page.surahsStarting, [2]);
      expect(page.lineWhereSurahStarts(2), 3);
    });

    test('compact cache encode/decode round-trips', () {
      final page = parseMushafPage(sample, 2);
      final restored = decodeMushafPage(encodeMushafPage(page));
      expect(restored.page, page.page);
      expect(restored.verses.length, page.verses.length);
      expect(restored.lines.length, page.lines.length);
      expect(restored.lines.last.words.last.text, '٢');
      expect(restored.lines.last.words.last.isEndMarker, isTrue);
    });
  });

  group('translation editions', () {
    test('parsing keeps text translations, sorted by language', () {
      final body = jsonEncode({
        'data': [
          {
            'identifier': 'ur.jalandhry',
            'language': 'ur',
            'name': 'Jalandhry',
            'englishName': 'Fateh Muhammad Jalandhry',
            'format': 'text',
            'type': 'translation',
            'direction': 'rtl',
          },
          {
            'identifier': 'en.sahih',
            'language': 'en',
            'name': 'Saheeh',
            'englishName': 'Saheeh International',
            'format': 'text',
            'type': 'translation',
            'direction': 'ltr',
          },
          {
            'identifier': 'ar.alafasy',
            'language': 'ar',
            'name': 'Alafasy',
            'englishName': 'Mishary Alafasy',
            'format': 'audio',
            'type': 'versebyverse',
            'direction': 'rtl',
          },
        ],
      });
      final editions = parseTranslationEditions(body);
      expect(editions.length, 2);
      expect(editions.first.languageName, 'English');
      expect(editions.last.languageName, 'Urdu');
      expect(editions.last.displayName, contains('Jalandhry'));
    });

    test('fallback list covers major Muslim-world languages', () {
      final languages = fallbackTranslationEditions
          .map((e) => e.language)
          .toSet();
      for (final code in [
        'ur',
        'en',
        'bn',
        'tr',
        'id',
        'ms',
        'fa',
        'ps',
        'sd',
        'ha',
        'sw',
        'fr',
        'es',
        'de',
        'ru',
        'hi',
        'ta',
        'ml',
        'ku',
        'az',
        'uz',
        'sq',
        'bs',
        'zh',
      ]) {
        expect(languages, contains(code), reason: 'missing $code');
      }
      expect(translationLanguageName('ur'), 'Urdu');
      expect(translationLanguageName('bn'), 'Bengali');
      expect(isRtlTranslationLanguage('ur'), isTrue);
      expect(isRtlTranslationLanguage('en'), isFalse);
    });
  });

  group('bookmarks and last-read store', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('toggle bookmark adds, persists and removes', () async {
      final store = AppStore();
      await store.load();
      expect(store.isBookmarked(2, 255), isFalse);
      final added = await store.toggleBookmark(2, 255, 42);
      expect(added, isTrue);
      expect(store.isBookmarked(2, 255), isTrue);
      expect(store.bookmarks.single.page, 42);

      // Survives a reload from preferences.
      final reloaded = AppStore();
      await reloaded.load();
      expect(reloaded.isBookmarked(2, 255), isTrue);

      final removed = await reloaded.toggleBookmark(2, 255, 42);
      expect(removed, isFalse);
      expect(reloaded.bookmarks, isEmpty);
    });

    test('last read page is remembered and clamped', () async {
      final store = AppStore();
      await store.load();
      expect(store.hasLastRead, isFalse);
      await store.rememberLastRead(39, 2);
      expect(store.lastReadPage, 39);
      expect(store.hasLastRead, isTrue);
      final reloaded = AppStore();
      await reloaded.load();
      expect(reloaded.lastReadPage, 39);
      expect(reloaded.lastReadSurah, 2);
    });

    test('old translation setting migrates to edition choice', () async {
      SharedPreferences.setMockInitialValues({'translation': 'english'});
      final store = AppStore();
      await store.load();
      expect(store.translationOn, isTrue);
      expect(store.translationEdition, 'en.sahih');

      SharedPreferences.setMockInitialValues({'translation': 'none'});
      final store2 = AppStore();
      await store2.load();
      expect(store2.translationOn, isFalse);
      expect(store2.translationEdition, 'ur.jalandhry');
    });
  });
}

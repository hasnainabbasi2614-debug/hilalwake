import 'package:flutter_test/flutter_test.dart';
import 'package:hilalwake/src/languages.dart';
import 'package:hilalwake/src/prayer_logic.dart';
import 'package:hilalwake/src/quran_api.dart';
import 'package:hilalwake/src/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Sehri lead time', () {
    test('custom minutes clamp to 5-180', () {
      expect(clampSehriWakeMinutes(1), 5);
      expect(clampSehriWakeMinutes(75), 75);
      expect(clampSehriWakeMinutes(500), 180);
    });
  });

  group('Ramadan countdown/day', () {
    test('in Ramadan day number and zero days left', () {
      const h = HijriDate(1447, 9, 3);
      expect(ramadanDayNumber(h), 3);
      expect(daysUntilRamadan(h), 0);
      expect(trackedRamadanYear(h), 1447);
    });

    test('before Ramadan counts tabular days', () {
      // 25 Jumada al-Thani: month 6 has 29 days -> 4 days left in month,
      // Rajab 30 + Sha'ban 29, then 1 Ramadan.
      const h = HijriDate(1447, 6, 25);
      expect(daysUntilRamadan(h), 4 + 30 + 29 + 1);
      expect(ramadanDayNumber(h), isNull);
    });

    test('after Ramadan tracks next year', () {
      const h = HijriDate(1447, 10, 2);
      expect(trackedRamadanYear(h), 1448);
      expect(daysUntilRamadan(h), greaterThan(300));
    });

    test('Laylatul Qadr eve is Maghrib before odd nights', () {
      expect(isLaylatulQadrEve(const HijriDate(1447, 9, 20)), isTrue);
      expect(isLaylatulQadrEve(const HijriDate(1447, 9, 21)), isFalse);
      expect(isLaylatulQadrEve(const HijriDate(1447, 8, 20)), isFalse);
    });
  });

  group('Hijri date format with year', () {
    test('English and Urdu labels include Islamic year', () {
      final h = hijriFromGregorian(2026, 12, 15);
      expect(h.label, contains('${h.year} AH'));
      expect(h.labelUrdu, contains('${h.year}'));
      expect(h.labelUrdu, contains('ہجری'));
    });
  });

  group('Roza tracker + Quran goal store', () {
    test('toggle, count and goal progress persist in store', () async {
      SharedPreferences.setMockInitialValues({});
      final store = AppStore();
      await store.load();
      await store.toggleRoza(1447, 1);
      await store.toggleRoza(1447, 2);
      await store.toggleRoza(1448, 1);
      expect(store.rozaMarked(1447, 1), isTrue);
      expect(store.rozaCount(1447), 2);
      await store.toggleRoza(1447, 1);
      expect(store.rozaMarked(1447, 1), isFalse);
      expect(store.rozaCount(1447), 1);

      store.lastReadPage = 10;
      store.ensureQuranGoalDay('2027-2-10');
      expect(store.quranPagesReadToday, 0);
      store.lastReadPage = 14;
      expect(store.quranPagesReadToday, 4);
      store.ensureQuranGoalDay('2027-2-11');
      expect(store.quranPagesReadToday, 0);
    });
  });

  group('Language picker list', () {
    test('one choice per language, sorted, core UI flags', () {
      final choices = languageChoicesFromEditions(fallbackTranslationEditions);
      final codes = choices.map((c) => c.code).toList();
      expect(codes.toSet().length, codes.length);
      expect(codes, containsAll(['ur', 'en', 'bn', 'tr', 'id', 'ms']));
      final names = choices.map((c) => c.name).toList();
      expect(names, [...names]..sort());
      expect(choices.firstWhere((c) => c.code == 'bn').hasCoreUi, isTrue);
      expect(choices.firstWhere((c) => c.code == 'ta').hasCoreUi, isFalse);
      expect(choices.firstWhere((c) => c.code == 'ps').isRtl, isTrue);
    });

    test('duplicate editions collapse to first per language', () {
      const editions = [
        TranslationEdition(
          identifier: 'ur.a',
          language: 'ur',
          name: 'A',
          englishName: 'A',
          direction: 'rtl',
        ),
        TranslationEdition(
          identifier: 'ur.b',
          language: 'ur',
          name: 'B',
          englishName: 'B',
          direction: 'rtl',
        ),
      ];
      final choices = languageChoicesFromEditions(editions);
      expect(choices.length, 1);
      expect(choices.single.edition.identifier, 'ur.a');
    });
  });
}

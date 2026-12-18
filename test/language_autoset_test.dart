import 'package:flutter_test/flutter_test.dart';
import 'package:hilalwake/src/cities.dart';
import 'package:hilalwake/src/languages.dart';
import 'package:hilalwake/src/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Country -> language mapping', () {
    test('Pakistan -> Roman Urdu UI + Urdu translation', () {
      final c = autoLanguageForCountry('Pakistan');
      expect(c.languageCode, 'ur');
      expect(c.languageName, 'Roman Urdu');
      expect(c.translationEdition, 'ur.jalandhry');
      expect(c.translationMatchesUi, isTrue);
    });

    test('Saudi Arabia -> Arabic UI, English translation (no Arabic '
        'translation edition exists)', () {
      final c = autoLanguageForCountry('Saudi Arabia');
      expect(c.languageCode, 'ar');
      expect(c.translationLanguageCode, 'en');
      expect(c.translationEdition, 'en.sahih');
      expect(c.translationMatchesUi, isFalse);
    });

    test('other Arabic-speaking countries -> Arabic UI', () {
      for (final country in [
        'UAE',
        'Egypt',
        'Qatar',
        'Kuwait',
        'Oman',
        'Jordan',
        'Iraq',
        'Syria',
        'Yemen',
        'Libya',
        'Algeria',
        'Morocco',
        'Tunisia',
        'Sudan',
        'Palestine',
      ]) {
        expect(
          autoLanguageForCountry(country).languageCode,
          'ar',
          reason: country,
        );
      }
    });

    test('Turkey / Türkiye -> Turkish', () {
      expect(autoLanguageForCountry('Turkey').languageCode, 'tr');
      final c = autoLanguageForCountry('Türkiye');
      expect(c.languageCode, 'tr');
      expect(c.translationEdition, 'tr.diyanet');
    });

    test('Indonesia -> Indonesian, Malaysia/Brunei -> Malay', () {
      expect(autoLanguageForCountry('Indonesia').languageCode, 'id');
      expect(autoLanguageForCountry('Malaysia').languageCode, 'ms');
      expect(autoLanguageForCountry('Brunei').languageCode, 'ms');
    });

    test('Bangladesh -> Bengali', () {
      final c = autoLanguageForCountry('Bangladesh');
      expect(c.languageCode, 'bn');
      expect(c.translationEdition, 'bn.bengali');
    });

    test('UK / US / Canada / Australia -> English', () {
      for (final country in [
        'United Kingdom',
        'United States',
        'Canada',
        'Australia',
      ]) {
        final c = autoLanguageForCountry(country);
        expect(c.languageCode, 'en', reason: country);
        expect(c.translationEdition, 'en.sahih', reason: country);
      }
    });

    test('remaining mapped countries', () {
      final expected = {
        'France': 'fr',
        'Spain': 'es',
        'Germany': 'de',
        'India': 'hi',
        'Iran': 'fa',
        'Afghanistan': 'ps',
        'Nigeria': 'ha',
        'Tanzania': 'sw',
        'Kenya': 'sw',
        'Russia': 'ru',
        'China': 'zh',
        'Uzbekistan': 'uz',
        'Azerbaijan': 'az',
        'Albania': 'sq',
        'Bosnia': 'bs',
        'Sri Lanka': 'ta',
      };
      expected.forEach((country, code) {
        final c = autoLanguageForCountry(country);
        expect(c.languageCode, code, reason: country);
        // Every mapped language except Arabic has a same-language
        // translation edition set with it.
        expect(c.translationMatchesUi, isTrue, reason: country);
      });
    });

    test('unknown country falls back to English', () {
      final c = autoLanguageForCountry('Atlantis');
      expect(c.languageCode, 'en');
      expect(c.translationEdition, 'en.sahih');
    });

    test('country name matching ignores case and spaces', () {
      expect(autoLanguageForCountry('  pakistan ').languageCode, 'ur');
    });
  });

  group('GPS coordinates -> country via nearest built-in city', () {
    test('Karachi area -> Pakistan -> Roman Urdu', () {
      expect(countryForCoordinates(24.9, 67.05), 'Pakistan');
      expect(autoLanguageForCoordinates(24.9, 67.05).languageCode, 'ur');
    });

    test('Lahore area -> Pakistan', () {
      expect(nearestCity(31.55, 74.34).country, 'Pakistan');
    });

    test('Riyadh area -> Saudi Arabia -> Arabic UI', () {
      expect(countryForCoordinates(24.7, 46.7), 'Saudi Arabia');
      expect(autoLanguageForCoordinates(24.7, 46.7).languageCode, 'ar');
    });

    test('Istanbul area -> Türkiye -> Turkish', () {
      expect(countryForCoordinates(41.0, 28.98), 'Türkiye');
      expect(autoLanguageForCoordinates(41.0, 28.98).languageCode, 'tr');
    });

    test('London area -> United Kingdom -> English', () {
      expect(countryForCoordinates(51.51, -0.13), 'United Kingdom');
      expect(autoLanguageForCoordinates(51.51, -0.13).languageCode, 'en');
    });

    test('Dhaka area -> Bangladesh, Jakarta area -> Indonesia', () {
      expect(autoLanguageForCoordinates(23.81, 90.41).languageCode, 'bn');
      expect(autoLanguageForCoordinates(-6.21, 106.85).languageCode, 'id');
    });
  });

  group('Auto-set flag logic (manual override respected)', () {
    bool apply(AppStore store, String country) {
      final c = autoLanguageForCountry(country);
      return store.applyAutoLanguage(
        code: c.languageCode,
        edition: c.translationEdition,
        editionName: c.translationEditionName,
      );
    }

    test('first auto-set applies language + translation together', () {
      final store = AppStore();
      expect(store.canAutoSetLanguage, isTrue);
      expect(apply(store, 'Pakistan'), isTrue);
      expect(store.language, 'ur');
      expect(store.translationEdition, 'ur.jalandhry');
      expect(store.languageAutoSetDone, isTrue);
      expect(store.languageManuallySet, isFalse);
    });

    test('auto-set runs only once', () {
      final store = AppStore();
      expect(apply(store, 'Pakistan'), isTrue);
      expect(apply(store, 'Turkey'), isFalse);
      expect(store.language, 'ur');
      expect(store.translationEdition, 'ur.jalandhry');
    });

    test('manual language pick blocks auto-set', () {
      final store = AppStore();
      store.language = 'fr'; // Settings picker / onboarding switch
      expect(store.languageManuallySet, isTrue);
      expect(apply(store, 'Pakistan'), isFalse);
      expect(store.language, 'fr');
    });

    test('manual translation edition pick blocks auto-set', () {
      final store = AppStore();
      store.translationEdition = 'en.sahih';
      expect(store.languageManuallySet, isTrue);
      expect(apply(store, 'Pakistan'), isFalse);
      expect(store.translationEdition, 'en.sahih');
    });

    test('changing language after auto-set is never overwritten', () {
      final store = AppStore();
      expect(apply(store, 'Pakistan'), isTrue);
      store.language = 'en'; // user changes it in Settings
      expect(apply(store, 'Turkey'), isFalse);
      expect(store.language, 'en');
    });
  });

  group('Migration for installs from before this feature', () {
    test('fresh install can auto-set', () async {
      SharedPreferences.setMockInitialValues({});
      final store = AppStore();
      await store.load();
      expect(store.canAutoSetLanguage, isTrue);
    });

    test('already-onboarded user is not switched retroactively', () async {
      SharedPreferences.setMockInitialValues({'onboarded': true});
      final store = AppStore();
      await store.load();
      expect(store.languageAutoSetDone, isTrue);
      expect(store.canAutoSetLanguage, isFalse);
    });

    test('pre-existing non-default language counts as manual', () async {
      SharedPreferences.setMockInitialValues({'language': 'ur'});
      final store = AppStore();
      await store.load();
      expect(store.language, 'ur');
      expect(store.languageManuallySet, isTrue);
      expect(store.canAutoSetLanguage, isFalse);
    });

    test('flags persist through save/load', () async {
      SharedPreferences.setMockInitialValues({});
      final store = AppStore();
      await store.load();
      final c = autoLanguageForCountry('Turkey');
      store.applyAutoLanguage(
        code: c.languageCode,
        edition: c.translationEdition,
        editionName: c.translationEditionName,
      );
      await store.save();

      final reloaded = AppStore();
      await reloaded.load();
      expect(reloaded.language, 'tr');
      expect(reloaded.translationEdition, 'tr.diyanet');
      expect(reloaded.languageAutoSetDone, isTrue);
      expect(reloaded.languageManuallySet, isFalse);
      expect(reloaded.canAutoSetLanguage, isFalse);
    });
  });
}

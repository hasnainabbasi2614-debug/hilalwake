import 'package:flutter_test/flutter_test.dart';
import 'package:hilalwake/src/design.dart';
import 'package:hilalwake/src/languages.dart';
import 'package:hilalwake/src/notifications.dart';
import 'package:hilalwake/src/premium_wake.dart';
import 'package:hilalwake/src/store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;

/// Premium — sirf naam le kar jagane wala alarm (Ali 2026-12-25).
/// Har mulk ki zuban mein jumla + button, free cheezain free.
Future<AppStore> freshStore([Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final store = AppStore();
  await store.load();
  return store;
}

String fakeT(String key) => key;

/// Nakli awaz: asal TTS plugin test mein nahi chal sakta.
class FakeWakeVoice extends WakeVoice {
  int loops = 0;
  int stops = 0;
  String? lastPhrase;

  @override
  Future<void> speakLoop(
    String phrase,
    String lang, {
    int maxRepeats = 12,
  }) async {
    loops++;
    lastPhrase = phrase;
  }

  @override
  Future<bool> speakOnce(String phrase, String lang) async {
    lastPhrase = phrase;
    return true;
  }

  @override
  Future<void> stop() async => stops++;
}

void main() {
  setUpAll(() => tzdata.initializeTimeZones());
  tearDown(() => HW.dark = false);

  group('jumla banana', () {
    test('English: Wake up Ali, Fajr aur Sehri', () {
      expect(
        wakeVoicePhrase(name: 'Ali', lang: 'en'),
        'Wake up Ali, wake up Ali. It is time for Fajr, please wake up.',
      );
      expect(
        wakeVoicePhrase(name: 'Ali', lang: 'en', sehri: true),
        contains('Sehri'),
      );
    });

    test('Urdu: Utho Ali', () {
      expect(
        wakeVoicePhrase(name: 'Ali', lang: 'ur'),
        'Utho Ali, utho Ali. Fajr ka time ho gaya hai, uth jao.',
      );
    });

    test('Turkish user ko Turkish jumla aur button', () {
      expect(
        wakeVoicePhrase(name: 'Ali', lang: 'tr'),
        'Uyan Ali, uyan Ali. Sabah namazı vakti geldi, uyan.',
      );
      expect(wakePhrasesFor('tr').awakeButton, 'Uyandım');
      expect(awakeCheckPhrase(name: 'Ali', lang: 'tr'), 'Ali, uyandın mı?');
    });

    test('har core language ka jumla, button aur TTS locale hai', () {
      for (final code in coreUiLanguages) {
        final p = wakePhrasesByLang[code];
        expect(p, isNotNull, reason: '$code ka jumla ghayab hai');
        expect(p!.fajr, contains('{name}'), reason: code);
        expect(p.sehri, contains('{name}'), reason: code);
        expect(p.check, contains('{name}'), reason: code);
        expect(p.awakeButton, isNotEmpty, reason: code);
        expect(p.ttsLocale, contains('-'), reason: code);
        final phrase = wakeVoicePhrase(name: 'Ali', lang: code);
        expect(phrase, contains('Ali'), reason: code);
        expect(phrase, isNot(contains('{name}')), reason: code);
      }
    });

    test('naam khaali ho to baghair naam ke jumla, har zuban mein', () {
      for (final code in coreUiLanguages) {
        final phrase = wakeVoicePhrase(name: '  ', lang: code);
        expect(phrase, isNot(contains('{name}')), reason: code);
        expect(phrase.trim(), isNotEmpty, reason: code);
        expect(
          awakeCheckPhrase(name: '', lang: code),
          isNot(contains('{name}')),
          reason: code,
        );
      }
      expect(
        wakeVoicePhrase(name: '', lang: 'en'),
        'Wake up, wake up. It is time for Fajr, please wake up.',
      );
    });

    test('naam lamba ho to had mein, spaces saaf', () {
      expect(cleanPremiumName('  Ali   Hasnain  '), 'Ali Hasnain');
      expect(cleanPremiumName('A' * 50).length, lessThanOrEqualTo(30));
      expect(
        wakeVoicePhrase(name: 'A' * 50, lang: 'en'),
        isNot(contains('A' * 31)),
      );
    });

    test('unknown language par English fallback, crash nahi', () {
      expect(
        wakeVoicePhrase(name: 'Ali', lang: 'xx'),
        contains('Wake up Ali'),
      );
      expect(wakePhrasesFor('xx').ttsLocale, 'en-US');
    });
  });

  group('5-minute check logic', () {
    test('pehla 5 minute, doosra 10 minute baad, phir ruk jata hai', () {
      final awakeAt = DateTime(2026, 12, 26, 5, 0);
      final times = awakeCheckTimes(awakeAt);
      expect(times.length, 2);
      expect(times[0], DateTime(2026, 12, 26, 5, 5));
      expect(times[1], DateTime(2026, 12, 26, 5, 10));
    });

    test('check ids rozana slots se alag hain', () {
      expect(awakeCheck1NotificationId, 9001);
      expect(awakeCheck2NotificationId, 9002);
      expect(payloadWakeVoice, isNot(payloadAwakeCheck));
    });
  });

  group('store: premium settings', () {
    test('default: locked, awaz app ki zuban, naam khaali', () async {
      final store = await freshStore({'language': 'tr', 'onboarded': true});
      expect(store.premiumUnlocked, isFalse);
      expect(store.premiumNameAlarmActive, isFalse);
      expect(store.premiumVoiceLang, 'app');
      // Turkey walay ki app Turkish hai to awaz bhi Turkish.
      expect(store.effectivePremiumVoiceLang, 'tr');
      expect(store.premiumName, '');
    });

    test('naam, zuban, unlock save/reload; purana data crash nahi', () async {
      final store = await freshStore({
        'language': 'ur',
        'onboarded': true,
        'premiumTestUnlock': true,
        'premiumName': 'Ali',
        'premiumVoiceLang': 'tr',
        'naflDays': ['2026-12-24'],
      });
      expect(store.premiumUnlocked, isTrue);
      expect(store.premiumNameAlarmActive, isTrue);
      // Khud chuni hui zuban app ki zuban par jeet ti hai.
      expect(store.effectivePremiumVoiceLang, 'tr');
      store.premiumName = 'Hasnain';
      await store.save();
      final reloaded = AppStore();
      await reloaded.load();
      expect(reloaded.premiumName, 'Hasnain');
      expect(reloaded.premiumVoiceLang, 'tr');
      expect(reloaded.premiumUnlocked, isTrue);
    });

    test('ghalat saved zuban app par wapas, crash nahi', () async {
      final store = await freshStore({'premiumVoiceLang': 'zz'});
      expect(store.premiumVoiceLang, 'app');
    });

    test('unlock ho lekin switch off ho to alarm active nahi', () async {
      final store = await freshStore({
        'premiumTestUnlock': true,
        'premiumNameAlarmEnabled': false,
      });
      expect(store.premiumUnlocked, isTrue);
      expect(store.premiumNameAlarmActive, isFalse);
    });
  });

  Future<void> pump320(
    WidgetTester tester,
    Widget child, {
    bool dark = false,
  }) async {
    HW.dark = dark;
    tester.view.physicalSize = const Size(320, 900);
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

  testWidgets('premium locked: qeemat aur test-unlock (320dp, dark)', (
    tester,
  ) async {
    final store = await freshStore({'language': 'ur', 'onboarded': true});
    await pump320(
      tester,
      PremiumWakePage(store: store, t: fakeT, onChanged: () async {}),
      dark: true,
    );
    expect(find.text('premiumPrice'), findsOneWidget);
    expect(find.text('premiumTestUnlock'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('premium unlocked: naam field, zuban choice, test button', (
    tester,
  ) async {
    final store = await freshStore({
      'language': 'ur',
      'onboarded': true,
      'premiumTestUnlock': true,
      'premiumName': 'Ali',
    });
    await pump320(
      tester,
      PremiumWakePage(store: store, t: fakeT, onChanged: () async {}),
    );
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('premiumVoiceLangApp'), findsOneWidget);
    expect(find.text('Türkçe'), findsOneWidget);
    expect(find.text('premiumTestVoice'), findsOneWidget);
    // Jumla preview naam ke sath (app zuban ur).
    expect(find.textContaining('Utho Ali'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('awaz screen Turkish: jumla aur Uyandım button (320dp)', (
    tester,
  ) async {
    final store = await freshStore({
      'language': 'tr',
      'onboarded': true,
      'premiumTestUnlock': true,
      'premiumName': 'Ali',
    });
    var awakeCalled = false;
    final voice = FakeWakeVoice();
    await pump320(
      tester,
      WakeVoiceScreen(
        store: store,
        t: fakeT,
        voice: voice,
        onAwake: () async => awakeCalled = true,
      ),
    );
    expect(voice.loops, 1);
    expect(voice.lastPhrase, contains('Uyan Ali'));
    expect(find.textContaining('Uyan Ali'), findsOneWidget);
    expect(find.text('Uyandım'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Uyandım'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(awakeCalled, isTrue);
  });

  testWidgets('check screen: uth gaye ho ya nahi, confirm (320dp, dark)', (
    tester,
  ) async {
    final store = await freshStore({
      'language': 'ur',
      'onboarded': true,
      'premiumTestUnlock': true,
      'premiumName': 'Ali',
    });
    var confirmed = false;
    await pump320(
      tester,
      AwakeCheckScreen(
        store: store,
        t: fakeT,
        onConfirm: () async => confirmed = true,
      ),
      dark: true,
    );
    expect(find.text('Ali, uth gaye ho ya nahi?'), findsOneWidget);
    expect(find.text('Han, uth gaya hun'), findsOneWidget);
    expect(find.text('Abhi nahi'), findsOneWidget);
    await tester.tap(find.text('Han, uth gaya hun'));
    await tester.pump();
    expect(confirmed, isTrue);
    expect(tester.takeException(), isNull);
  });
}

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'cities.dart';
import 'prayer_logic.dart';
import 'nafl_logic.dart';
import 'quran_data.dart';

/// App settings + Quran cache, stored locally on the phone only.
class AppStore {
  late SharedPreferences _prefs;

  bool onboarded = false;
  String cityId = 'karachi';
  // GPS location (when user allows location permission)
  double? gpsLat;
  double? gpsLng;
  String? gpsTimeZone;
  bool useGps = false;

  String method = 'karachi';
  String madhab = 'hanafi'; // hanafi | shafi

  // --- Language: manual choice vs. location auto-set ---
  // Assigning [language] (onboarding English/Roman Urdu switch, or the
  // Settings language picker) counts as the user choosing for
  // themselves and sets [languageManuallySet], so the location-based
  // auto-set can never overwrite it. The auto-set itself goes through
  // [applyAutoLanguage], which bypasses the setter.
  String _language = 'en'; // en | ur (Roman Urdu) | ar | tr | …
  String get language => _language;
  set language(String code) {
    _language = code;
    languageManuallySet = true;
  }

  /// User picked a language (or translation edition) themselves.
  bool languageManuallySet = false;

  /// Location-based auto-set already ran once (at onboarding).
  bool languageAutoSetDone = false;

  bool get canAutoSetLanguage => !languageManuallySet && !languageAutoSetDone;

  /// One-time location-based auto-set of UI language + Quran
  /// translation edition. Returns false (changing nothing) when the
  /// user already chose a language themselves or the auto-set already
  /// ran — a manual Settings choice is never overwritten.
  /// [translationOn] is left as-is: a user who switched translation
  /// off keeps it off, only the edition changes.
  bool applyAutoLanguage({
    required String code,
    required String edition,
    required String editionName,
  }) {
    if (!canAutoSetLanguage) return false;
    _language = code;
    _translationEdition = edition;
    translationEditionName = editionName;
    languageAutoSetDone = true;
    return true;
  }

  bool notifications = true;
  String ramadanMode = 'auto'; // auto | on | off

  // --- Azan alarms (user's choice: master + per-prayer on/off) ---
  /// Master azan switch. Migrates from the old `notifications` setting.
  bool azanEnabled = true;

  /// Prayers whose azan the user has switched off (Fajr..Isha).
  Set<String> azanOffPrayers = {};

  /// Ramadan Sehri wake-up alarm on/off + how many minutes before Sehri
  /// ends it rings (user's choice; default 60).
  bool sehriWakeEnabled = true;
  int sehriWakeMinutes = 60;

  // --- Ramadan section ---
  /// Iftar azan alarm in Ramadan (separate from the Maghrib toggle).
  bool iftarAzanEnabled = true;
  bool taraweehEnabled = false;
  int taraweehDelayMinutes = 30; // after Isha
  bool laylatulQadrReminder = false;

  /// Fasts marked in the roza tracker, keys "hijriYear-day" e.g. "1447-3".
  Set<String> rozaDays = {};

  /// Daily Quran reading goal (mushaf pages) + today's progress anchor.
  int quranDailyGoalPages = 5;
  String quranGoalDate = ''; // yyyy-MM-dd (city-local)
  int quranGoalStartPage = 1;

  bool rozaMarked(int hijriYear, int day) =>
      rozaDays.contains('$hijriYear-$day');
  int rozaCount(int hijriYear) =>
      rozaDays.where((k) => k.startsWith('$hijriYear-')).length;

  Future<void> toggleRoza(int hijriYear, int day) async {
    final key = '$hijriYear-$day';
    if (!rozaDays.remove(key)) rozaDays.add(key);
    await _prefs.setStringList('rozaDays', rozaDays.toList());
  }

  /// Reset today's Quran-goal anchor when the date changes.
  void ensureQuranGoalDay(String todayKey) {
    if (quranGoalDate != todayKey) {
      quranGoalDate = todayKey;
      quranGoalStartPage = lastReadPage;
    }
  }

  int get quranPagesReadToday =>
      (lastReadPage - quranGoalStartPage).clamp(0, 604);

  bool azanForPrayer(String prayer) =>
      azanEnabled && !azanOffPrayers.contains(prayer);

  // --- Premium (nafl tracker/achievements/reminders/calendar) ---
  // TODO(before Play Store release): remove the test unlock below and
  // wire premiumUnlocked to real Play Billing. The test unlock exists
  // only so Ali can test premium features in the test build; it must
  // NOT ship to real users.
  bool premiumTestUnlock = false;
  bool get premiumUnlocked => premiumTestUnlock;

  // --- Nafli roze (separate from the Ramadan roza tracker) ---
  /// Marked nafl fasts, Gregorian city-local date keys "yyyy-MM-dd".
  Set<String> naflDays = {};

  /// Nafl fast types the user wants reminders for (NaflType ids).
  Set<String> naflReminderTypes = {};
  bool naflNightBeforeReminder = true;
  bool naflSehriAlarm = true;

  /// Alternate-day (Dawud) fast anchor date key, '' when not followed.
  String dawudAnchorKey = '';

  DateTime? get dawudAnchor =>
      dawudAnchorKey.isEmpty ? null : parseNaflDateKey(dawudAnchorKey);

  bool naflMarked(DateTime date) => naflDays.contains(naflDateKey(date));
  int get naflTotalCount => naflDays.length;

  Set<DateTime> get naflMarkedDates =>
      naflDays.map(parseNaflDateKey).whereType<DateTime>().toSet();

  Future<void> toggleNaflDay(DateTime date) async {
    final key = naflDateKey(date);
    if (!naflDays.remove(key)) naflDays.add(key);
    await _prefs.setStringList('naflDays', naflDays.toList());
  }

  // --- Quran translation (user's choice: on/off + language/edition) ---
  bool translationOn = true;

  // Assigning an edition (Settings translation/language pickers) is a
  // manual choice, so it also blocks the location auto-set from later
  // overwriting the translation. [applyAutoLanguage] bypasses this.
  String _translationEdition = 'ur.jalandhry';
  String get translationEdition => _translationEdition;
  set translationEdition(String edition) {
    _translationEdition = edition;
    languageManuallySet = true;
  }

  String translationEditionName = 'Urdu — Fateh Muhammad Jalandhry';

  // --- Continue reading (last mushaf page opened) ---
  int lastReadPage = 1;
  int lastReadSurah = 1;
  bool hasLastRead = false;

  // --- Bookmarks ---
  List<Bookmark> bookmarks = [];

  // --- Quran reading options ---
  bool quranDarkMode = false;
  bool quranBrightnessOn = false;
  double quranBrightness = 0.7; // 0.05 - 1.0 window brightness
  bool quranLockOrientation = false;
  bool quranVibration = false;
  bool quranVerticalScroll = false;
  bool quranAutoScroll = false;
  double quranAutoScrollSpeed = 2; // 1 (slow) - 5 (fast)

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    onboarded = _prefs.getBool('onboarded') ?? false;
    cityId = _prefs.getString('cityId') ?? 'karachi';
    gpsLat = _prefs.getDouble('gpsLat');
    gpsLng = _prefs.getDouble('gpsLng');
    gpsTimeZone = _prefs.getString('gpsTimeZone');
    useGps = _prefs.getBool('useGps') ?? false;
    method = _prefs.getString('method') ?? city.defaultMethod;
    madhab = _prefs.getString('madhab') ?? 'hanafi';
    _language = _prefs.getString('language') ?? 'en';
    notifications = _prefs.getBool('notifications') ?? true;
    ramadanMode = _prefs.getString('ramadanMode') ?? 'auto';
    azanEnabled = _prefs.getBool('azanEnabled') ?? notifications;
    azanOffPrayers = (_prefs.getStringList('azanOffPrayers') ?? const [])
        .toSet();
    sehriWakeEnabled = _prefs.getBool('sehriWakeEnabled') ?? true;
    sehriWakeMinutes = clampSehriWakeMinutes(
      _prefs.getInt('sehriWakeMinutes') ?? 60,
    );
    iftarAzanEnabled = _prefs.getBool('iftarAzanEnabled') ?? true;
    taraweehEnabled = _prefs.getBool('taraweehEnabled') ?? false;
    taraweehDelayMinutes = _prefs.getInt('taraweehDelayMinutes') ?? 30;
    laylatulQadrReminder = _prefs.getBool('laylatulQadrReminder') ?? false;
    rozaDays = (_prefs.getStringList('rozaDays') ?? const []).toSet();
    premiumTestUnlock = _prefs.getBool('premiumTestUnlock') ?? false;
    naflDays = (_prefs.getStringList('naflDays') ?? const []).toSet();
    naflReminderTypes = (_prefs.getStringList('naflReminderTypes') ?? const [])
        .toSet();
    naflNightBeforeReminder = _prefs.getBool('naflNightBeforeReminder') ?? true;
    naflSehriAlarm = _prefs.getBool('naflSehriAlarm') ?? true;
    dawudAnchorKey = _prefs.getString('dawudAnchorKey') ?? '';
    quranDailyGoalPages = _prefs.getInt('quranDailyGoalPages') ?? 5;
    quranGoalDate = _prefs.getString('quranGoalDate') ?? '';
    quranGoalStartPage = _prefs.getInt('quranGoalStartPage') ?? 1;

    // Translation: migrate the old urdu/english/both/none setting.
    final oldTranslation = _prefs.getString('translation');
    translationOn = _prefs.getBool('translationOn') ?? oldTranslation != 'none';
    _translationEdition =
        _prefs.getString('translationEdition') ??
        (oldTranslation == 'english' ? 'en.sahih' : 'ur.jalandhry');
    translationEditionName =
        _prefs.getString('translationEditionName') ??
        (_translationEdition == 'en.sahih'
            ? 'English — Saheeh International'
            : 'Urdu — Fateh Muhammad Jalandhry');

    // Language auto-set flags. Migration for installs from before this
    // feature (flag keys absent): a non-default language/edition could
    // only have been picked manually, and an already-onboarded user
    // must not have their language switched retroactively — both mark
    // the auto-set as not-to-run.
    languageManuallySet = _prefs.getBool('languageManuallySet') ?? false;
    languageAutoSetDone = _prefs.getBool('languageAutoSetDone') ?? false;
    if (!_prefs.containsKey('languageManuallySet') &&
        (_language != 'en' || _translationEdition != 'ur.jalandhry')) {
      languageManuallySet = true;
    }
    if (!_prefs.containsKey('languageAutoSetDone') && onboarded) {
      languageAutoSetDone = true;
    }

    lastReadPage = clampMushafPage(_prefs.getInt('lastReadPage') ?? 1);
    lastReadSurah = _prefs.getInt('lastReadSurah') ?? 1;
    hasLastRead = _prefs.getBool('hasLastRead') ?? false;

    final rawBookmarks = _prefs.getString('bookmarks');
    if (rawBookmarks != null) {
      try {
        final list = jsonDecode(rawBookmarks) as List;
        bookmarks = list
            .map((e) => Bookmark.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        bookmarks = [];
      }
    }

    quranDarkMode = _prefs.getBool('quranDarkMode') ?? false;
    quranBrightnessOn = _prefs.getBool('quranBrightnessOn') ?? false;
    quranBrightness = _prefs.getDouble('quranBrightness') ?? 0.7;
    quranLockOrientation = _prefs.getBool('quranLockOrientation') ?? false;
    quranVibration = _prefs.getBool('quranVibration') ?? false;
    quranVerticalScroll = _prefs.getBool('quranVerticalScroll') ?? false;
    quranAutoScroll = _prefs.getBool('quranAutoScroll') ?? false;
    quranAutoScrollSpeed = _prefs.getDouble('quranAutoScrollSpeed') ?? 2;
  }

  City get city {
    if (useGps && gpsLat != null && gpsLng != null && gpsTimeZone != null) {
      return City(
        id: 'gps',
        name: 'My Location',
        country: gpsTimeZone!,
        latitude: gpsLat!,
        longitude: gpsLng!,
        timeZone: gpsTimeZone!,
        defaultMethod: method,
      );
    }
    return cityById(cityId);
  }

  Future<void> save() async {
    // All writes in parallel: sequential awaits made every settings
    // change (and app start) visibly slow.
    await Future.wait([
      _prefs.setBool('onboarded', onboarded),
      _prefs.setString('cityId', cityId),
      if (gpsLat != null) _prefs.setDouble('gpsLat', gpsLat!),
      if (gpsLng != null) _prefs.setDouble('gpsLng', gpsLng!),
      if (gpsTimeZone != null) _prefs.setString('gpsTimeZone', gpsTimeZone!),
      _prefs.setBool('useGps', useGps),
      _prefs.setString('method', method),
      _prefs.setString('madhab', madhab),
      _prefs.setString('language', language),
      _prefs.setBool('languageManuallySet', languageManuallySet),
      _prefs.setBool('languageAutoSetDone', languageAutoSetDone),
      _prefs.setBool('notifications', notifications),
      _prefs.setString('ramadanMode', ramadanMode),
      _prefs.setBool('azanEnabled', azanEnabled),
      _prefs.setStringList('azanOffPrayers', azanOffPrayers.toList()),
      _prefs.setBool('sehriWakeEnabled', sehriWakeEnabled),
      _prefs.setInt(
        'sehriWakeMinutes',
        clampSehriWakeMinutes(sehriWakeMinutes),
      ),
      _prefs.setBool('iftarAzanEnabled', iftarAzanEnabled),
      _prefs.setBool('taraweehEnabled', taraweehEnabled),
      _prefs.setInt('taraweehDelayMinutes', taraweehDelayMinutes),
      _prefs.setBool('laylatulQadrReminder', laylatulQadrReminder),
      _prefs.setStringList('rozaDays', rozaDays.toList()),
      _prefs.setBool('premiumTestUnlock', premiumTestUnlock),
      _prefs.setStringList('naflDays', naflDays.toList()),
      _prefs.setStringList('naflReminderTypes', naflReminderTypes.toList()),
      _prefs.setBool('naflNightBeforeReminder', naflNightBeforeReminder),
      _prefs.setBool('naflSehriAlarm', naflSehriAlarm),
      _prefs.setString('dawudAnchorKey', dawudAnchorKey),
      _prefs.setInt('quranDailyGoalPages', quranDailyGoalPages),
      _prefs.setString('quranGoalDate', quranGoalDate),
      _prefs.setInt('quranGoalStartPage', quranGoalStartPage),
      _prefs.setBool('translationOn', translationOn),
      _prefs.setString('translationEdition', translationEdition),
      _prefs.setString('translationEditionName', translationEditionName),
      _prefs.setInt('lastReadPage', lastReadPage),
      _prefs.setInt('lastReadSurah', lastReadSurah),
      _prefs.setBool('hasLastRead', hasLastRead),
      _prefs.setString(
        'bookmarks',
        jsonEncode(bookmarks.map((b) => b.toJson()).toList()),
      ),
      _prefs.setBool('quranDarkMode', quranDarkMode),
      _prefs.setBool('quranBrightnessOn', quranBrightnessOn),
      _prefs.setDouble('quranBrightness', quranBrightness),
      _prefs.setBool('quranLockOrientation', quranLockOrientation),
      _prefs.setBool('quranVibration', quranVibration),
      _prefs.setBool('quranVerticalScroll', quranVerticalScroll),
      _prefs.setBool('quranAutoScroll', quranAutoScroll),
      _prefs.setDouble('quranAutoScrollSpeed', quranAutoScrollSpeed),
    ]);
  }

  // --- Bookmarks helpers ---
  bool isBookmarked(int surah, int ayah) =>
      bookmarks.any((b) => b.surah == surah && b.ayah == ayah);

  /// Add the bookmark if absent, remove it if present.
  /// Returns true when the ayah is bookmarked after the toggle.
  Future<bool> toggleBookmark(int surah, int ayah, int page) async {
    if (isBookmarked(surah, ayah)) {
      bookmarks.removeWhere((b) => b.surah == surah && b.ayah == ayah);
      await save();
      return false;
    }
    bookmarks.insert(
      0,
      Bookmark(
        surah: surah,
        ayah: ayah,
        page: clampMushafPage(page),
        createdAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    await save();
    return true;
  }

  Future<void> removeBookmark(Bookmark bookmark) async {
    bookmarks.removeWhere((b) => b.key == bookmark.key);
    await save();
  }

  // --- Continue reading ---
  Future<void> rememberLastRead(int page, int surah) async {
    lastReadPage = clampMushafPage(page);
    lastReadSurah = surah;
    hasLastRead = true;
    await _prefs.setInt('lastReadPage', lastReadPage);
    await _prefs.setInt('lastReadSurah', lastReadSurah);
    await _prefs.setBool('hasLastRead', true);
  }

  // --- Quran cache (anything read once works offline) ---
  String? cachedString(String key) => _prefs.getString(key);
  Future<void> cacheString(String key, String body) =>
      _prefs.setString(key, body);

  String? cachedSurahList() => _prefs.getString('quran_surah_list');
  Future<void> cacheSurahList(String body) =>
      _prefs.setString('quran_surah_list', body);
  String? cachedSurah(int n) => _prefs.getString('quran_surah_$n');
  Future<void> cacheSurah(int n, String body) =>
      _prefs.setString('quran_surah_$n', body);
}

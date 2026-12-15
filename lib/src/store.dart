import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'cities.dart';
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
  String language = 'en'; // en | ur (Roman Urdu)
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

  bool azanForPrayer(String prayer) =>
      azanEnabled && !azanOffPrayers.contains(prayer);

  // --- Quran translation (user's choice: on/off + language/edition) ---
  bool translationOn = true;
  String translationEdition = 'ur.jalandhry';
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
    language = _prefs.getString('language') ?? 'en';
    notifications = _prefs.getBool('notifications') ?? true;
    ramadanMode = _prefs.getString('ramadanMode') ?? 'auto';
    azanEnabled = _prefs.getBool('azanEnabled') ?? notifications;
    azanOffPrayers = (_prefs.getStringList('azanOffPrayers') ?? const [])
        .toSet();
    sehriWakeEnabled = _prefs.getBool('sehriWakeEnabled') ?? true;
    sehriWakeMinutes = _prefs.getInt('sehriWakeMinutes') ?? 60;

    // Translation: migrate the old urdu/english/both/none setting.
    final oldTranslation = _prefs.getString('translation');
    translationOn = _prefs.getBool('translationOn') ?? oldTranslation != 'none';
    translationEdition =
        _prefs.getString('translationEdition') ??
        (oldTranslation == 'english' ? 'en.sahih' : 'ur.jalandhry');
    translationEditionName =
        _prefs.getString('translationEditionName') ??
        (translationEdition == 'en.sahih'
            ? 'English — Saheeh International'
            : 'Urdu — Fateh Muhammad Jalandhry');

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
    await _prefs.setBool('onboarded', onboarded);
    await _prefs.setString('cityId', cityId);
    if (gpsLat != null) await _prefs.setDouble('gpsLat', gpsLat!);
    if (gpsLng != null) await _prefs.setDouble('gpsLng', gpsLng!);
    if (gpsTimeZone != null) {
      await _prefs.setString('gpsTimeZone', gpsTimeZone!);
    }
    await _prefs.setBool('useGps', useGps);
    await _prefs.setString('method', method);
    await _prefs.setString('madhab', madhab);
    await _prefs.setString('language', language);
    await _prefs.setBool('notifications', notifications);
    await _prefs.setString('ramadanMode', ramadanMode);
    await _prefs.setBool('azanEnabled', azanEnabled);
    await _prefs.setStringList('azanOffPrayers', azanOffPrayers.toList());
    await _prefs.setBool('sehriWakeEnabled', sehriWakeEnabled);
    await _prefs.setInt('sehriWakeMinutes', sehriWakeMinutes);
    await _prefs.setBool('translationOn', translationOn);
    await _prefs.setString('translationEdition', translationEdition);
    await _prefs.setString('translationEditionName', translationEditionName);
    await _prefs.setInt('lastReadPage', lastReadPage);
    await _prefs.setInt('lastReadSurah', lastReadSurah);
    await _prefs.setBool('hasLastRead', hasLastRead);
    await _prefs.setString(
      'bookmarks',
      jsonEncode(bookmarks.map((b) => b.toJson()).toList()),
    );
    await _prefs.setBool('quranDarkMode', quranDarkMode);
    await _prefs.setBool('quranBrightnessOn', quranBrightnessOn);
    await _prefs.setDouble('quranBrightness', quranBrightness);
    await _prefs.setBool('quranLockOrientation', quranLockOrientation);
    await _prefs.setBool('quranVibration', quranVibration);
    await _prefs.setBool('quranVerticalScroll', quranVerticalScroll);
    await _prefs.setBool('quranAutoScroll', quranAutoScroll);
    await _prefs.setDouble('quranAutoScrollSpeed', quranAutoScrollSpeed);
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

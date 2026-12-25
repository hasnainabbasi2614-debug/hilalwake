import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'cities.dart';
import 'prayer_logic.dart';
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

  // --- Hijri date correction (local moon sighting) ---
  // -2..+2 days, applied everywhere a Hijri date is shown or used
  // (home, widget, Ramadan, alarms) via [hijriDateFor] and the
  // adjustment parameters of the prayer logic.
  int _hijriAdjustmentDays = 0;
  int get hijriAdjustmentDays => _hijriAdjustmentDays;
  set hijriAdjustmentDays(int days) =>
      _hijriAdjustmentDays = clampHijriAdjustmentDays(days);

  // --- Per-prayer minute adjustments (mosque timetable) ---
  /// Prayer name -> minutes to shift (only non-zero entries stored).
  /// Applied to displayed times, azan alarms, widget and Sehri/Iftar
  /// (Sehri end follows Fajr, Iftar follows Maghrib).
  Map<String, int> prayerAdjustments = {};

  int prayerAdjustmentFor(String prayer) => prayerAdjustments[prayer] ?? 0;

  /// Set (clamped to ±30) or clear (0) one prayer's adjustment.
  void setPrayerAdjustment(String prayer, int minutes) {
    if (!prayerAdjustmentKeys.contains(prayer)) return;
    final clamped = clampPrayerAdjustmentMinutes(minutes);
    if (clamped == 0) {
      prayerAdjustments.remove(prayer);
    } else {
      prayerAdjustments[prayer] = clamped;
    }
  }

  // --- Alarm scheduling bookkeeping (device-local, not backed up) ---
  /// Epoch millis of the last successful alarm (re)schedule, 0 = never.
  int lastAlarmScheduledAtMillis = 0;

  /// Epoch millis until which azan alarms are currently scheduled
  /// (end of the scheduling horizon), 0 = nothing scheduled.
  int alarmScheduledUntilMillis = 0;

  /// Fingerprint of the settings the current alarms were scheduled
  /// with (tareekh shamil nahi). Same fingerprint = alarms already
  /// correct, so opening the app does not re-schedule ~450 alarms
  /// and freeze the first seconds (the "10 second" startup complaint).
  String alarmScheduleKey = '';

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

  /// Fasts marked in the roza tracker, keys "hijriYear-day" e.g. "1447-3".
  Set<String> rozaDays = {};

  bool rozaMarked(int hijriYear, int day) =>
      rozaDays.contains('$hijriYear-$day');
  int rozaCount(int hijriYear) =>
      rozaDays.where((k) => k.startsWith('$hijriYear-')).length;

  Future<void> toggleRoza(int hijriYear, int day) async {
    final key = '$hijriYear-$day';
    if (!rozaDays.remove(key)) rozaDays.add(key);
    await _prefs.setStringList('rozaDays', rozaDays.toList());
  }

  bool azanForPrayer(String prayer) =>
      azanEnabled && !azanOffPrayers.contains(prayer);

  // --- Fajr/Sehri "Main uth gaya" repeat alarm (free) ---
  /// Alarm Fajr (Ramadan mein Sehri) ke baad dobara bajta hai jab
  /// tak user app khol kar "Main uth gaya" na dabaye — zyada se
  /// zyada 3 martaba (Android ki had, guarantee nahi).
  bool wakeAlarmEnabled = false;
  int wakeRepeatMinutes = 10;

  /// Jis din user ne "Main uth gaya" dabaya (dateKey); us din ke
  /// baqi repeat alarm band ho jate hain.
  String awakeDateKey = '';

  // --- Premium: naam ke sath jagane wala alarm (sirf ye aik) ---
  /// Ali ka faisla 2026-12-25: premium mein sirf naam wali awaz +
  /// 5-minute check. Baqi sab (azan, aam repeat alarm, Quran,
  /// duayein, tasbih, Qibla) free hai.
  ///
  /// Payment abhi live nahi: [premiumTestUnlock] sirf test build
  /// mein on ho sakta hai (UI kDebugMode mein chhupa hai release
  /// mein). Play Billing aane par [premiumUnlocked] wahan se aayega.
  bool premiumTestUnlock = false;
  bool get premiumUnlocked => premiumTestUnlock;

  /// Naam jo alarm bole ga, masalan "Ali". Khaali ho to awaz sirf
  /// "Wake up, Fajr ka time ho gaya" bole gi.
  String premiumName = '';

  /// Awaz ki zuban: 'app' (default — app ki language, jo mulk ke
  /// hisaab se auto-set hoti hai) ya koi khaas code ('en', 'ur',
  /// 'tr', 'ar', ...) jo user khud chune.
  String premiumVoiceLang = 'app';

  /// Asal awaz ki zuban: 'app' ho to app ki language.
  String get effectivePremiumVoiceLang =>
      premiumVoiceLang == 'app' ? language : premiumVoiceLang;

  /// Naam wala alarm on/off (premium unlock ke baad user ki marzi).
  bool premiumNameAlarmEnabled = true;

  /// Premium naam alarm asal mein chalega ya nahi.
  bool get premiumNameAlarmActive =>
      premiumUnlocked && premiumNameAlarmEnabled;

  /// "Main uth gaya" ke baad 5-minute check reminders kab ke liye
  /// lage hain (epoch millis, 0 = koi nahi). scheduleAll ka
  /// cancelAll inhein na uraye, is liye yahan yaad rakhe jate hain
  /// aur mustaqbil ke hon to dobara lag jate hain.
  int awakeCheck1AtMillis = 0;
  int awakeCheck2AtMillis = 0;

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

  // --- Home-screen widget invite card ---
  /// User closed the widget invite card on Home with its X button;
  /// once true it never comes back on Home (Settings still has it).
  bool widgetInviteDismissed = false;

  // --- Exact-alarm permission banner (Home) ---
  /// When the user last closed the exact-alarm banner (epoch millis,
  /// 0 = never). The banner stays hidden for a week after closing,
  /// then gently returns if exact alarms are still not allowed; it
  /// disappears for good once the permission is granted.
  int exactAlarmBannerDismissedAtMillis = 0;

  // --- Battery-optimization guidance card (Home) ---
  /// User closed the battery guidance card on Home; Settings keeps
  /// the same guidance so it is never lost.
  bool batteryGuideDismissed = false;

  // --- Tasbih counter (har zikr ki ginti alag) ---
  /// Dhikr choices, in display order. Ids are stored, labels live
  /// in the UI.
  static const tasbihDhikrIds = [
    'subhanallah',
    'alhamdulillah',
    'allahu_akbar',
    'astaghfirullah',
    'la_ilaha_illallah',
    'durood',
  ];

  /// Currently selected dhikr id.
  String tasbihDhikr = 'subhanallah';

  /// Round count per dhikr id (0..[tasbihTarget]).
  Map<String, int> tasbihCountsByDhikr = {};

  /// Total taps today per dhikr id, reset when the date changes.
  Map<String, int> tasbihTotalsByDhikr = {};

  /// Round target: 33 or 99 (shared by every dhikr).
  int tasbihTarget = 33;

  /// City-local date key (yyyy-MM-dd) the saved counts belong to.
  String tasbihDateKey = '';

  /// Count in the current round for the selected dhikr.
  int get tasbihCount => tasbihCountsByDhikr[tasbihDhikr] ?? 0;
  set tasbihCount(int value) => tasbihCountsByDhikr[tasbihDhikr] = value;

  /// Total taps today for the selected dhikr.
  int get tasbihTodayTotal => tasbihTotalsByDhikr[tasbihDhikr] ?? 0;
  set tasbihTodayTotal(int value) => tasbihTotalsByDhikr[tasbihDhikr] = value;

  /// Total taps today across every dhikr.
  int get tasbihTodayGrandTotal =>
      tasbihTotalsByDhikr.values.fold(0, (a, b) => a + b);

  int tasbihTotalFor(String dhikr) => tasbihTotalsByDhikr[dhikr] ?? 0;

  /// Start a fresh tasbih day when [todayKey] differs from the saved
  /// date, so yesterday's counts never leak into today. The selected
  /// dhikr and target stay as the user left them.
  void ensureTasbihDay(String todayKey) {
    if (tasbihDateKey != todayKey) {
      tasbihDateKey = todayKey;
      tasbihCountsByDhikr = {};
      tasbihTotalsByDhikr = {};
    }
  }

  /// One tap on the selected dhikr. Returns true when this tap
  /// completed the round target (the UI vibrates and the count
  /// rolls back to 0 for the next round, keeping the totals going).
  bool incrementTasbih() {
    tasbihTodayTotal = tasbihTodayTotal + 1;
    tasbihCount = tasbihCount + 1;
    if (tasbihCount >= tasbihTarget) {
      tasbihCount = 0;
      return true;
    }
    return false;
  }

  /// Reset only the selected dhikr's counts (the UI asks first).
  void resetTasbih() {
    tasbihCountsByDhikr.remove(tasbihDhikr);
    tasbihTotalsByDhikr.remove(tasbihDhikr);
  }

  // --- Theme (poori app) ---
  /// 'light' (maujooda approved interface, default), 'dark', ya
  /// 'system' (phone ke mutabiq).
  String themeModePref = 'light';

  // --- Quran reading options ---
  bool quranDarkMode = false;
  bool quranBrightnessOn = false;
  double quranBrightness = 0.7; // 0.05 - 1.0 window brightness
  bool quranLockOrientation = false;
  bool quranVibration = false;
  bool quranVerticalScroll = false;
  bool quranAutoScroll = false;
  double quranAutoScrollSpeed = 2; // 1 (slow) - 5 (fast)

  /// Surah view mein harf ka size: 0.85 (chhota) - 1.5 (bara).
  /// Mushaf page par pinch zoom hai, ye surah view ke liye hai.
  double quranFontScale = 1;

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
    hijriAdjustmentDays = _prefs.getInt('hijriAdjustmentDays') ?? 0;
    prayerAdjustments = _decodePrayerAdjustments(
      _prefs.getString('prayerAdjustments'),
    );
    lastAlarmScheduledAtMillis =
        _prefs.getInt('lastAlarmScheduledAtMillis') ?? 0;
    alarmScheduledUntilMillis = _prefs.getInt('alarmScheduledUntilMillis') ?? 0;
    alarmScheduleKey = _prefs.getString('alarmScheduleKey') ?? '';
    azanEnabled = _prefs.getBool('azanEnabled') ?? notifications;
    azanOffPrayers = (_prefs.getStringList('azanOffPrayers') ?? const [])
        .toSet();
    sehriWakeEnabled = _prefs.getBool('sehriWakeEnabled') ?? true;
    sehriWakeMinutes = clampSehriWakeMinutes(
      _prefs.getInt('sehriWakeMinutes') ?? 60,
    );
    iftarAzanEnabled = _prefs.getBool('iftarAzanEnabled') ?? true;
    rozaDays = (_prefs.getStringList('rozaDays') ?? const []).toSet();
    // Wake alarm: purani Ibadat Coach keys se migration, taake
    // purani install ki setting crash/ignore na ho.
    wakeAlarmEnabled = _prefs.getBool('wakeAlarmEnabled') ??
        _prefs.getBool('ibadatWakeEnabled') ??
        false;
    wakeRepeatMinutes = (_prefs.getInt('wakeRepeatMinutes') ??
            _prefs.getInt('ibadatWakeRepeatMinutes') ??
            10)
        .clamp(5, 30);
    awakeDateKey = _prefs.getString('awakeDateKey') ??
        _prefs.getString('ibadatAwakeDateKey') ??
        '';
    premiumTestUnlock = _prefs.getBool('premiumTestUnlock') ?? false;
    premiumName = (_prefs.getString('premiumName') ?? '').trim();
    final savedVoiceLang = _prefs.getString('premiumVoiceLang') ?? 'app';
    premiumVoiceLang =
        const {
          'app', 'en', 'ur', 'ar', 'bn', 'tr', 'id', 'ms', 'fr', 'es',
          'hi', 'fa', 'ps', 'sd', 'ha', 'sw', 'de', 'ru',
        }.contains(savedVoiceLang)
        ? savedVoiceLang
        : 'app';
    premiumNameAlarmEnabled =
        _prefs.getBool('premiumNameAlarmEnabled') ?? true;
    awakeCheck1AtMillis = _prefs.getInt('awakeCheck1AtMillis') ?? 0;
    awakeCheck2AtMillis = _prefs.getInt('awakeCheck2AtMillis') ?? 0;
    themeModePref = _prefs.getString('themeModePref') ?? 'light';
    if (!['light', 'dark', 'system'].contains(themeModePref)) {
      themeModePref = 'light';
    }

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
    quranFontScale = (_prefs.getDouble('quranFontScale') ?? 1).clamp(0.85, 1.5);

    widgetInviteDismissed = _prefs.getBool('widgetInviteDismissed') ?? false;
    exactAlarmBannerDismissedAtMillis =
        _prefs.getInt('exactAlarmBannerDismissedAtMillis') ?? 0;
    batteryGuideDismissed = _prefs.getBool('batteryGuideDismissed') ?? false;
    tasbihTarget = (_prefs.getInt('tasbihTarget') ?? 33) == 99 ? 99 : 33;
    tasbihDateKey = _prefs.getString('tasbihDateKey') ?? '';
    final savedDhikr = _prefs.getString('tasbihDhikr');
    tasbihDhikr = tasbihDhikrIds.contains(savedDhikr)
        ? savedDhikr!
        : 'subhanallah';
    tasbihCountsByDhikr = _decodeCountMap(
      _prefs.getString('tasbihCountsByDhikr'),
    );
    tasbihTotalsByDhikr = _decodeCountMap(
      _prefs.getString('tasbihTotalsByDhikr'),
    );
    if (tasbihCountsByDhikr.isEmpty && tasbihTotalsByDhikr.isEmpty) {
      // Migration: purani ek-ginti wali tasbih SubhanAllah mein rakho.
      final oldCount = _prefs.getInt('tasbihCount') ?? 0;
      final oldTotal = _prefs.getInt('tasbihTodayTotal') ?? 0;
      if (oldCount > 0) tasbihCountsByDhikr['subhanallah'] = oldCount;
      if (oldTotal > 0) tasbihTotalsByDhikr['subhanallah'] = oldTotal;
    }
    tasbihCountsByDhikr.removeWhere(
      (id, count) =>
          !tasbihDhikrIds.contains(id) || count < 0 || count >= tasbihTarget,
    );
    tasbihTotalsByDhikr.removeWhere(
      (id, total) => !tasbihDhikrIds.contains(id) || total < 0,
    );
  }

  City get city {
    if (useGps && gpsLat != null && gpsLng != null && gpsTimeZone != null) {
      return City(
        id: 'gps',
        name: 'My Location',
        // No country name for GPS: the label must never show the
        // technical time-zone id ("Asia/Karachi") to the user.
        country: '',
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
      _prefs.setInt('hijriAdjustmentDays', hijriAdjustmentDays),
      _prefs.setString(
        'prayerAdjustments',
        jsonEncode(normalizePrayerAdjustments(prayerAdjustments)),
      ),
      _prefs.setInt('lastAlarmScheduledAtMillis', lastAlarmScheduledAtMillis),
      _prefs.setInt('alarmScheduledUntilMillis', alarmScheduledUntilMillis),
      _prefs.setString('alarmScheduleKey', alarmScheduleKey),
      _prefs.setBool('azanEnabled', azanEnabled),
      _prefs.setStringList('azanOffPrayers', azanOffPrayers.toList()),
      _prefs.setBool('sehriWakeEnabled', sehriWakeEnabled),
      _prefs.setInt(
        'sehriWakeMinutes',
        clampSehriWakeMinutes(sehriWakeMinutes),
      ),
      _prefs.setBool('iftarAzanEnabled', iftarAzanEnabled),
      _prefs.setStringList('rozaDays', rozaDays.toList()),
      _prefs.setBool('wakeAlarmEnabled', wakeAlarmEnabled),
      _prefs.setInt('wakeRepeatMinutes', wakeRepeatMinutes),
      _prefs.setString('awakeDateKey', awakeDateKey),
      _prefs.setBool('premiumTestUnlock', premiumTestUnlock),
      _prefs.setString('premiumName', premiumName),
      _prefs.setString('premiumVoiceLang', premiumVoiceLang),
      _prefs.setBool('premiumNameAlarmEnabled', premiumNameAlarmEnabled),
      _prefs.setInt('awakeCheck1AtMillis', awakeCheck1AtMillis),
      _prefs.setInt('awakeCheck2AtMillis', awakeCheck2AtMillis),
      _prefs.setString('themeModePref', themeModePref),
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
      _prefs.setDouble('quranFontScale', quranFontScale),
      _prefs.setBool('widgetInviteDismissed', widgetInviteDismissed),
      _prefs.setInt(
        'exactAlarmBannerDismissedAtMillis',
        exactAlarmBannerDismissedAtMillis,
      ),
      _prefs.setBool('batteryGuideDismissed', batteryGuideDismissed),
      _prefs.setInt('tasbihCount', tasbihCountsByDhikr['subhanallah'] ?? 0),
      _prefs.setInt('tasbihTarget', tasbihTarget),
      _prefs.setString('tasbihDateKey', tasbihDateKey),
      _prefs.setInt(
        'tasbihTodayTotal',
        tasbihTotalsByDhikr['subhanallah'] ?? 0,
      ),
      _prefs.setString('tasbihDhikr', tasbihDhikr),
      _prefs.setString('tasbihCountsByDhikr', jsonEncode(tasbihCountsByDhikr)),
      _prefs.setString('tasbihTotalsByDhikr', jsonEncode(tasbihTotalsByDhikr)),
    ]);
  }

  static Map<String, int> _decodeCountMap(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      return {
        for (final entry in decoded.entries)
          if (entry.key is String && entry.value is num)
            entry.key as String: (entry.value as num).round(),
      };
    } catch (_) {
      return {};
    }
  }

  static Map<String, int> _decodePrayerAdjustments(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      return normalizePrayerAdjustments({
        for (final entry in decoded.entries)
          if (entry.key is String && entry.value is num)
            entry.key as String: (entry.value as num).round(),
      });
    } catch (_) {
      return {};
    }
  }

  // --- Adjusted prayer/Hijri helpers (single source of truth) ---
  // UI and notifications should use these instead of calling the raw
  // logic functions, so minute adjustments and the Hijri correction
  // can never be forgotten on one screen.

  /// Prayer times for the city-local day containing [instant], with
  /// the user's per-prayer minute adjustments applied.
  DayPrayers prayersForInstant(DateTime instant) =>
      prayersFor(city, instant, method, madhab, adjustments: prayerAdjustments);

  /// Next prayer after [now], adjustments applied.
  NextPrayer nextPrayerFrom(DateTime now) =>
      nextPrayer(city, now, method, madhab, adjustments: prayerAdjustments);

  /// Hijri date for a Gregorian calendar date, moon-sighting
  /// correction applied.
  HijriDate hijriDateFor(int year, int month, int day) =>
      hijriFromGregorian(year, month, day, adjustmentDays: hijriAdjustmentDays);

  /// Is this Gregorian calendar date a Ramadan day (mode + correction)?
  bool isRamadanOn(int year, int month, int day) => isRamadanDay(
    ramadanMode,
    year,
    month,
    day,
    hijriAdjustmentDays: hijriAdjustmentDays,
  );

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

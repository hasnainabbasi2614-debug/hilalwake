import 'dart:convert';

import 'cities.dart';
import 'ibadat_logic.dart';
import 'nafl_logic.dart';
import 'prayer_logic.dart';
import 'quran_data.dart';
import 'store.dart';

/// Backup export/import core: settings, Quran bookmarks, Ramadan roza
/// tracker and nafl tracker/streak data as one JSON string.
///
/// This file is deliberately string-based only — file picking, sharing
/// and saving are UI concerns handled elsewhere. Typical UI flow:
///   final text = exportBackupJson(store);           // share/save text
///   final summary = inspectBackupJson(text);        // preview + validate
///   final result = await importBackupJson(store, text); // apply + save
///
/// Never exported (privacy/safety): GPS coordinates, the premium test
/// unlock, alarm-scheduling bookkeeping and the downloaded Quran cache.
/// Importing can therefore never unlock premium or move the user's
/// location; the city is restored by id and GPS stays as it was on the
/// target phone (falling back to the restored city if GPS is absent).

const backupAppId = 'hilalwake';
const backupFormatVersion = 1;

/// Suggested file name for the UI layer to offer when saving/sharing.
String backupFileName(DateTime when) =>
    'hilalwake-backup-${naflDateKey(when)}.json';

/// Thrown when a backup string cannot be imported at all. [code] is a
/// stable machine-readable reason for the UI to localize; [message] is
/// a plain-English explanation.
class BackupFormatException implements Exception {
  const BackupFormatException(this.code, this.message);
  final String code; // notJson | notObject | wrongApp | unsupportedVersion
  final String message;
  @override
  String toString() => 'BackupFormatException($code): $message';
}

/// What a backup contains, for a confirmation preview before importing.
class BackupSummary {
  const BackupSummary({
    required this.version,
    required this.exportedAt,
    required this.bookmarkCount,
    required this.rozaDayCount,
    required this.naflDayCount,
    this.namazDayCount = 0,
    required this.hasSettings,
  });
  final int version;
  final DateTime? exportedAt;
  final int bookmarkCount;
  final int rozaDayCount;
  final int naflDayCount;
  final int namazDayCount;
  final bool hasSettings;
}

/// Outcome of a successful import. [skippedEntries] counts individual
/// invalid list entries (bad bookmark/day keys) that were ignored
/// while the rest imported fine.
class BackupImportResult {
  const BackupImportResult({
    required this.bookmarksImported,
    required this.rozaDaysImported,
    required this.naflDaysImported,
    this.namazDaysImported = 0,
    required this.settingsApplied,
    required this.skippedEntries,
  });
  final int bookmarksImported;
  final int rozaDaysImported;
  final int naflDaysImported;
  final int namazDaysImported;
  final bool settingsApplied;
  final int skippedEntries;
}

/// The full backup as a JSON-ready map (see [exportBackupJson]).
Map<String, dynamic> backupToJson(AppStore store, {DateTime? exportedAt}) {
  return {
    'app': backupAppId,
    'version': backupFormatVersion,
    'exportedAt': (exportedAt ?? DateTime.now()).toUtc().toIso8601String(),
    'settings': {
      'cityId': store.cityId,
      'useGps': store.useGps,
      'method': store.method,
      'madhab': store.madhab,
      'language': store.language,
      'languageManuallySet': store.languageManuallySet,
      'languageAutoSetDone': store.languageAutoSetDone,
      'notifications': store.notifications,
      'ramadanMode': store.ramadanMode,
      'hijriAdjustmentDays': store.hijriAdjustmentDays,
      'prayerAdjustments': normalizePrayerAdjustments(store.prayerAdjustments),
      'azanEnabled': store.azanEnabled,
      'azanOffPrayers': store.azanOffPrayers.toList()..sort(),
      'sehriWakeEnabled': store.sehriWakeEnabled,
      'sehriWakeMinutes': clampSehriWakeMinutes(store.sehriWakeMinutes),
      'iftarAzanEnabled': store.iftarAzanEnabled,
      'taraweehEnabled': store.taraweehEnabled,
      'taraweehDelayMinutes': store.taraweehDelayMinutes,
      'laylatulQadrReminder': store.laylatulQadrReminder,
      'quranDailyGoalPages': store.quranDailyGoalPages,
      'quranGoalDate': store.quranGoalDate,
      'quranGoalStartPage': store.quranGoalStartPage,
      'naflReminderTypes': store.naflReminderTypes.toList()..sort(),
      'naflNightBeforeReminder': store.naflNightBeforeReminder,
      'naflSehriAlarm': store.naflSehriAlarm,
      'dawudAnchorKey': store.dawudAnchorKey,
      'translationOn': store.translationOn,
      'translationEdition': store.translationEdition,
      'translationEditionName': store.translationEditionName,
      'lastReadPage': store.lastReadPage,
      'lastReadSurah': store.lastReadSurah,
      'hasLastRead': store.hasLastRead,
      'quranDarkMode': store.quranDarkMode,
      'quranBrightnessOn': store.quranBrightnessOn,
      'quranBrightness': store.quranBrightness,
      'quranLockOrientation': store.quranLockOrientation,
      'quranVibration': store.quranVibration,
      'quranVerticalScroll': store.quranVerticalScroll,
      'quranAutoScroll': store.quranAutoScroll,
      'quranAutoScrollSpeed': store.quranAutoScrollSpeed,
      'themeModePref': store.themeModePref,
      // Ibadat Coach settings (record neeche top-level hai).
      'qazaRozay': store.qazaRozay,
      'qazaDailyTarget': store.qazaDailyTarget,
      'qazaRozaWeeklyTarget': store.qazaRozaWeeklyTarget,
      'qazaReminder': store.qazaReminder,
      'quranPlanTargetDateKey': store.quranPlanTargetDateKey,
      'quranRevisionReminder': store.quranRevisionReminder,
      'ibadatWakeEnabled': store.ibadatWakeEnabled,
      'ibadatWakeRepeatMinutes': store.ibadatWakeRepeatMinutes,
    },
    'bookmarks': [for (final b in store.bookmarks) b.toJson()],
    'rozaDays': store.rozaDays.toList()..sort(),
    'naflDays': store.naflDays.toList()..sort(),
    // Ibadat Coach record. Version 1 hi rakha hai: purani app ye
    // keys ignore kar degi, nayi app purane backup mein in ke na
    // honay par maujooda record nahi uraye gi.
    'namazRecord': store.namazRecord,
    'qazaNamaz': store.qazaNamaz,
  };
}

/// Export the whole backup as a pretty-printed JSON string.
String exportBackupJson(AppStore store, {DateTime? exportedAt}) =>
    const JsonEncoder.withIndent('  ')
        .convert(backupToJson(store, exportedAt: exportedAt));

Map<String, dynamic> _decodeBackup(String source) {
  final Object? decoded;
  try {
    decoded = jsonDecode(source);
  } catch (_) {
    throw const BackupFormatException(
      'notJson',
      'This file is not valid JSON, so it is not a HilalWake backup.',
    );
  }
  if (decoded is! Map<String, dynamic>) {
    throw const BackupFormatException(
      'notObject',
      'This backup file has an unexpected shape.',
    );
  }
  if (decoded['app'] != backupAppId) {
    throw const BackupFormatException(
      'wrongApp',
      'This backup was not made by HilalWake.',
    );
  }
  final version = decoded['version'];
  if (version is! num || version > backupFormatVersion) {
    throw const BackupFormatException(
      'unsupportedVersion',
      'This backup was made by a newer version of HilalWake. '
          'Update the app and try again.',
    );
  }
  return decoded;
}

List<dynamic> _listOrEmpty(Object? value) => value is List ? value : const [];

/// Validate [source] and describe its contents without changing
/// anything. Throws [BackupFormatException] for unusable backups.
BackupSummary inspectBackupJson(String source) {
  final backup = _decodeBackup(source);
  return BackupSummary(
    version: (backup['version'] as num).toInt(),
    exportedAt: DateTime.tryParse('${backup['exportedAt'] ?? ''}'),
    bookmarkCount: _listOrEmpty(backup['bookmarks']).length,
    rozaDayCount: _listOrEmpty(backup['rozaDays']).length,
    naflDayCount: _listOrEmpty(backup['naflDays']).length,
    namazDayCount: sanitizeNamazRecord(backup['namazRecord']).length,
    hasSettings: backup['settings'] is Map,
  );
}

final _rozaKeyPattern = RegExp(r'^(\d{4})-(\d{1,2})$');

bool _isValidRozaKey(String key) {
  final match = _rozaKeyPattern.firstMatch(key);
  if (match == null) return false;
  final day = int.parse(match.group(2)!);
  return day >= 1 && day <= 30;
}

bool _isValidNaflKey(String key) {
  final date = parseNaflDateKey(key);
  // Round-trip rejects overflow dates like 2027-02-31.
  return date != null && naflDateKey(date) == key;
}

Bookmark? _validBookmark(Object? raw) {
  if (raw is! Map) return null;
  final surah = raw['surah'];
  final ayah = raw['ayah'];
  final page = raw['page'];
  final createdAt = raw['createdAt'];
  if (surah is! num || ayah is! num || page is! num) return null;
  final s = surah.toInt();
  final a = ayah.toInt();
  if (s < 1 || s > 114 || a < 1 || a > 286) return null;
  return Bookmark(
    surah: s,
    ayah: a,
    page: clampMushafPage(page.toInt()),
    createdAt: createdAt is num ? createdAt.toInt() : 0,
  );
}

/// Import [source] into [store] and persist it.
///
/// Collections (bookmarks, roza days, nafl days) replace the current
/// ones, or are merged (union; existing bookmark wins on a duplicate)
/// when [merge] is true. Settings are applied either way; unknown or
/// invalid setting values are ignored, keeping the current value.
/// Throws [BackupFormatException] without changing anything when the
/// backup itself is unusable.
///
/// After importing, the UI should refresh alarms and the widget
/// (city/times/adjustments may have changed).
Future<BackupImportResult> importBackupJson(
  AppStore store,
  String source, {
  bool merge = false,
}) async {
  final backup = _decodeBackup(source);
  var skipped = 0;

  // --- Collections (validated before anything is applied) ---
  final bookmarks = <Bookmark>[];
  final seenBookmarkKeys = <String>{};
  for (final raw in _listOrEmpty(backup['bookmarks'])) {
    final bookmark = _validBookmark(raw);
    if (bookmark == null || !seenBookmarkKeys.add(bookmark.key)) {
      skipped++;
      continue;
    }
    bookmarks.add(bookmark);
  }

  Set<String> validKeys(Object? raw, bool Function(String) isValid) {
    final result = <String>{};
    for (final entry in _listOrEmpty(raw)) {
      if (entry is String && isValid(entry)) {
        result.add(entry);
      } else {
        skipped++;
      }
    }
    return result;
  }

  final rozaDays = validKeys(backup['rozaDays'], _isValidRozaKey);
  final naflDays = validKeys(backup['naflDays'], _isValidNaflKey);

  // --- Settings ---
  final rawSettings = backup['settings'];
  final settings = rawSettings is Map ? rawSettings : const {};
  var settingsApplied = false;

  void apply<T>(
    String key,
    bool Function(T value) isValid,
    void Function(T) set,
  ) {
    final value = settings[key];
    if (value is T && isValid(value)) {
      set(value);
      settingsApplied = true;
    }
  }

  bool anyBool(bool _) => true;
  bool nonEmpty(String v) => v.isNotEmpty && v.length <= 100;

  apply<String>(
    'cityId',
    (v) => cities.any((c) => c.id == v),
    (v) => store.cityId = v,
  );
  apply<bool>('useGps', anyBool, (v) => store.useGps = v);
  apply<String>(
    'method',
    (v) => methodLabels.containsKey(v),
    (v) => store.method = v,
  );
  apply<String>(
    'madhab',
    (v) => v == 'hanafi' || v == 'shafi',
    (v) => store.madhab = v,
  );
  // Language/edition setters mark the choice as manual; the stored
  // flags are applied afterwards so they win.
  apply<String>('language', nonEmpty, (v) => store.language = v);
  apply<String>(
    'translationEdition',
    nonEmpty,
    (v) => store.translationEdition = v,
  );
  apply<String>(
    'translationEditionName',
    nonEmpty,
    (v) => store.translationEditionName = v,
  );
  apply<bool>(
    'languageManuallySet',
    anyBool,
    (v) => store.languageManuallySet = v,
  );
  apply<bool>(
    'languageAutoSetDone',
    anyBool,
    (v) => store.languageAutoSetDone = v,
  );
  apply<bool>('notifications', anyBool, (v) => store.notifications = v);
  apply<String>(
    'ramadanMode',
    (v) => v == 'auto' || v == 'on' || v == 'off',
    (v) => store.ramadanMode = v,
  );
  apply<num>(
    'hijriAdjustmentDays',
    (_) => true,
    (v) => store.hijriAdjustmentDays = v.toInt(),
  );
  final rawAdjustments = settings['prayerAdjustments'];
  if (rawAdjustments is Map) {
    store.prayerAdjustments = normalizePrayerAdjustments({
      for (final entry in rawAdjustments.entries)
        if (entry.key is String && entry.value is num)
          entry.key as String: (entry.value as num).round(),
    });
    settingsApplied = true;
  }
  apply<bool>('azanEnabled', anyBool, (v) => store.azanEnabled = v);
  final rawAzanOff = settings['azanOffPrayers'];
  if (rawAzanOff is List) {
    store.azanOffPrayers = {
      for (final p in rawAzanOff)
        if (p is String && azanPrayers.contains(p)) p,
    };
    settingsApplied = true;
  }
  apply<bool>('sehriWakeEnabled', anyBool, (v) => store.sehriWakeEnabled = v);
  apply<num>(
    'sehriWakeMinutes',
    (_) => true,
    (v) => store.sehriWakeMinutes = clampSehriWakeMinutes(v.toInt()),
  );
  apply<bool>('iftarAzanEnabled', anyBool, (v) => store.iftarAzanEnabled = v);
  apply<bool>('taraweehEnabled', anyBool, (v) => store.taraweehEnabled = v);
  apply<num>(
    'taraweehDelayMinutes',
    (v) => v >= 0 && v <= 240,
    (v) => store.taraweehDelayMinutes = v.toInt(),
  );
  apply<bool>(
    'laylatulQadrReminder',
    anyBool,
    (v) => store.laylatulQadrReminder = v,
  );
  apply<num>(
    'quranDailyGoalPages',
    (v) => v >= 1 && v <= 604,
    (v) => store.quranDailyGoalPages = v.toInt(),
  );
  apply<String>('quranGoalDate', (v) => v.length <= 20, (v) {
    store.quranGoalDate = v;
  });
  apply<num>(
    'quranGoalStartPage',
    (_) => true,
    (v) => store.quranGoalStartPage = clampMushafPage(v.toInt()),
  );
  final rawNaflTypes = settings['naflReminderTypes'];
  if (rawNaflTypes is List) {
    store.naflReminderTypes = {
      for (final id in rawNaflTypes)
        if (id is String && NaflType.fromId(id) != null) id,
    };
    settingsApplied = true;
  }
  apply<bool>(
    'naflNightBeforeReminder',
    anyBool,
    (v) => store.naflNightBeforeReminder = v,
  );
  apply<bool>('naflSehriAlarm', anyBool, (v) => store.naflSehriAlarm = v);
  apply<String>(
    'dawudAnchorKey',
    (v) => v.isEmpty || _isValidNaflKey(v),
    (v) => store.dawudAnchorKey = v,
  );
  apply<bool>('translationOn', anyBool, (v) => store.translationOn = v);
  apply<num>(
    'lastReadPage',
    (_) => true,
    (v) => store.lastReadPage = clampMushafPage(v.toInt()),
  );
  apply<num>(
    'lastReadSurah',
    (v) => v >= 1 && v <= 114,
    (v) => store.lastReadSurah = v.toInt(),
  );
  apply<bool>('hasLastRead', anyBool, (v) => store.hasLastRead = v);
  apply<bool>('quranDarkMode', anyBool, (v) => store.quranDarkMode = v);
  apply<bool>('quranBrightnessOn', anyBool, (v) => store.quranBrightnessOn = v);
  apply<num>(
    'quranBrightness',
    (_) => true,
    (v) => store.quranBrightness = v.toDouble().clamp(0.05, 1.0),
  );
  apply<bool>(
    'quranLockOrientation',
    anyBool,
    (v) => store.quranLockOrientation = v,
  );
  apply<bool>('quranVibration', anyBool, (v) => store.quranVibration = v);
  apply<bool>(
    'quranVerticalScroll',
    anyBool,
    (v) => store.quranVerticalScroll = v,
  );
  apply<bool>('quranAutoScroll', anyBool, (v) => store.quranAutoScroll = v);
  apply<num>(
    'quranAutoScrollSpeed',
    (_) => true,
    (v) => store.quranAutoScrollSpeed = v.toDouble().clamp(1, 5),
  );

  apply<String>(
    'themeModePref',
    (v) => v == 'light' || v == 'dark' || v == 'system',
    (v) => store.themeModePref = v,
  );
  apply<num>(
    'qazaRozay',
    (v) => v >= 0 && v <= 100000,
    (v) => store.qazaRozay = v.toInt(),
  );
  apply<num>(
    'qazaDailyTarget',
    (v) => v >= 1 && v <= 50,
    (v) => store.qazaDailyTarget = v.toInt(),
  );
  apply<num>(
    'qazaRozaWeeklyTarget',
    (v) => v >= 1 && v <= 7,
    (v) => store.qazaRozaWeeklyTarget = v.toInt(),
  );
  apply<bool>('qazaReminder', anyBool, (v) => store.qazaReminder = v);
  apply<String>(
    'quranPlanTargetDateKey',
    (v) => v.isEmpty || parseIbadatDateKey(v) != null,
    (v) => store.quranPlanTargetDateKey = v,
  );
  apply<bool>(
    'quranRevisionReminder',
    anyBool,
    (v) => store.quranRevisionReminder = v,
  );
  apply<bool>('ibadatWakeEnabled', anyBool, (v) => store.ibadatWakeEnabled = v);
  apply<num>(
    'ibadatWakeRepeatMinutes',
    (v) => v >= 5 && v <= 30,
    (v) => store.ibadatWakeRepeatMinutes = v.toInt(),
  );

  // --- Ibadat Coach record (purane backup mein key nahi hogi:
  // us surat mein maujooda record waisa hi rahe, replace mein bhi) ---
  final hasNamazRecord = backup.containsKey('namazRecord');
  final importedNamaz = sanitizeNamazRecord(backup['namazRecord']);
  final hasQazaNamaz = backup.containsKey('qazaNamaz');
  final importedQaza = sanitizeQazaNamaz(backup['qazaNamaz']);

  // --- Collections into the store ---
  if (merge) {
    final existingKeys = store.bookmarks.map((b) => b.key).toSet();
    store.bookmarks = [
      ...store.bookmarks,
      ...bookmarks.where((b) => !existingKeys.contains(b.key)),
    ];
    store.rozaDays = {...store.rozaDays, ...rozaDays};
    store.naflDays = {...store.naflDays, ...naflDays};
    if (hasNamazRecord) {
      // Merge: maujooda nishan jeet-ta hai, backup baqi jod deta hai.
      final merged = <String, Map<String, String>>{
        for (final e in importedNamaz.entries) e.key: {...e.value},
      };
      for (final e in store.namazRecord.entries) {
        merged[e.key] = {...?merged[e.key], ...e.value};
      }
      store.namazRecord = merged;
    }
    if (hasQazaNamaz) {
      // Merge mein bari ginti rakho taake qaza kam na ho jaye.
      for (final e in importedQaza.entries) {
        final current = store.qazaNamaz[e.key] ?? 0;
        if (e.value > current) store.qazaNamaz[e.key] = e.value;
      }
    }
  } else {
    store.bookmarks = bookmarks;
    store.rozaDays = rozaDays;
    store.naflDays = naflDays;
    if (hasNamazRecord) store.namazRecord = importedNamaz;
    if (hasQazaNamaz) store.qazaNamaz = importedQaza;
  }

  await store.save();
  return BackupImportResult(
    bookmarksImported: bookmarks.length,
    rozaDaysImported: rozaDays.length,
    naflDaysImported: naflDays.length,
    namazDaysImported: importedNamaz.length,
    settingsApplied: settingsApplied,
    skippedEntries: skipped,
  );
}

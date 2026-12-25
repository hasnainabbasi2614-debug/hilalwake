import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import 'quran_marks.dart';

/// Offline Quran bundle shipped inside the app (assets/quran/*.json.gz),
/// built by tool/build_quran_bundle.py:
///
/// - arabic.json.gz — complete Uthmani Arabic (AlQuran Cloud
///   `quran-uthmani`), every ayah with its mushaf page + juz.
/// - urdu.json.gz — complete Urdu translation (`ur.jalandhry`).
/// - english.json.gz — complete English translation (`en.sahih`).
/// - marks.json.gz — tilawat nishanaat: ruku ends (556), hizb-quarter
///   starts (240), sajdah ayahs (15), manzil starts (7).
/// - mushaf_pages.json.gz — all 604 Madani mushaf pages with real line
///   breaks (Quran.com API v4), in the same compact per-page shape as
///   encodeMushafPage() in quran_api.dart (end-marker flag as 1/0).
///
/// Everything here loads lazily on first use and is then kept in memory,
/// so app startup never pays for decompressing/parsing the bundle, and
/// the Quran works with no internet from the very first open. Other
/// translation languages still download once and cache (see QuranApi).

/// One ayah of the bundled Arabic text.
class BundledAyah {
  const BundledAyah({
    required this.text,
    required this.page,
    required this.juzz,
  });
  final String text;
  final int page;
  final int juzz;
}

class BundledQuran {
  BundledQuran._();

  static const arabicAsset = 'assets/quran/arabic.json.gz';
  static const urduAsset = 'assets/quran/urdu.json.gz';
  static const englishAsset = 'assets/quran/english.json.gz';
  static const mushafPagesAsset = 'assets/quran/mushaf_pages.json.gz';
  static const marksAsset = 'assets/quran/marks.json.gz';

  /// Translation editions that ship inside the app (no download needed).
  static const bundledTranslationEditions = {'ur.jalandhry', 'en.sahih'};

  static bool isBundledTranslation(String? edition) =>
      edition != null && bundledTranslationEditions.contains(edition);

  // Lazy one-time loads. The Future itself is cached so concurrent first
  // calls share a single decompress+parse; a failed load clears the cache
  // so a later call can retry instead of failing forever.
  static Future<List<List<BundledAyah>>>? _arabicFuture;
  static final _translationFutures = <String, Future<List<List<String>>>>{};
  static Future<List<Map<String, dynamic>>>? _mushafPagesFuture;
  static QuranMarks? _marksValue;

  static Future<List<List<BundledAyah>>> arabic() {
    return _arabicFuture ??= _load(arabicAsset, parseArabicJson).catchError((
      Object e,
    ) {
      _arabicFuture = null;
      throw e;
    });
  }

  /// Bundled translation for [edition] ('ur.jalandhry' / 'en.sahih'), or
  /// null when that edition is not bundled (caller downloads + caches it).
  static Future<List<List<String>>>? translation(String edition) {
    final asset = switch (edition) {
      'ur.jalandhry' => urduAsset,
      'en.sahih' => englishAsset,
      _ => null,
    };
    if (asset == null) return null;
    return _translationFutures.putIfAbsent(
      edition,
      () => _load(asset, parseTranslationJson).catchError((Object e) {
        _translationFutures.remove(edition);
        throw e;
      }),
    );
  }

  /// All 604 mushaf pages as raw compact maps (index 0 = page 1), in the
  /// encodeMushafPage() shape; decode one page with decodeMushafPageMap().
  static Future<List<Map<String, dynamic>>> mushafPages() {
    return _mushafPagesFuture ??= _load(mushafPagesAsset, parseMushafPagesJson)
        .catchError((Object e) {
          _mushafPagesFuture = null;
          throw e;
        });
  }

  /// Tilawat nishanaat (ruku / hizb-quarter / sajdah / manzil).
  static Future<QuranMarks> marks() async {
    // Value-cached (not Future-cached) so a completed load is
    // available immediately to every later reader.
    final cached = _marksValue;
    if (cached != null) return cached;
    final loaded = await _load(marksAsset, QuranMarks.parseJson);
    _marksValue = loaded;
    return loaded;
  }

  static Future<T> _load<T>(String asset, T Function(String json) parse) async {
    final data = await rootBundle.load(asset);
    return parse(decodeGzipBytes(data.buffer.asUint8List()));
  }

  /// Gzipped bundle bytes -> JSON text.
  static String decodeGzipBytes(List<int> bytes) =>
      utf8.decode(GZipCodec().decode(bytes));

  // ---------------------------------------------------------- pure parsing
  // Kept separate from asset loading so tests can verify the shipped
  // bundle files directly.

  /// arabic.json.gz content: {"surahs": [[[text, page, juz], ...], ...]}
  static List<List<BundledAyah>> parseArabicJson(String json) {
    final decoded = jsonDecode(json) as Map<String, dynamic>;
    return [
      for (final surah in decoded['surahs'] as List)
        [
          for (final ayah in surah as List)
            BundledAyah(
              text: (ayah as List)[0] as String,
              page: ayah[1] as int,
              juzz: ayah[2] as int,
            ),
        ],
    ];
  }

  /// urdu.json.gz / english.json.gz content:
  /// {"surahs": [[text, ...ayahs], ...114 surahs]}
  static List<List<String>> parseTranslationJson(String json) {
    final decoded = jsonDecode(json) as Map<String, dynamic>;
    return [
      for (final surah in decoded['surahs'] as List)
        [for (final ayah in surah as List) ayah as String],
    ];
  }

  /// mushaf_pages.json.gz content: {"pages": [compactPageMap, ...604]}
  static List<Map<String, dynamic>> parseMushafPagesJson(String json) {
    final decoded = jsonDecode(json) as Map<String, dynamic>;
    return [
      for (final page in decoded['pages'] as List) page as Map<String, dynamic>,
    ];
  }
}

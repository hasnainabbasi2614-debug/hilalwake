import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'bundled_quran.dart';
import 'quran_data.dart';
import 'store.dart';

/// Quran data sources (attributed in app/README):
/// - Mushaf pages: Quran.com API v4 `verses/by_page` with word-level
///   `line_number`, so each of the 604 Madani mushaf pages renders with
///   its real line breaks.
/// - Surah text + translations: AlQuran Cloud (Islamic Network) editions.
///
/// Offline bundle (assets/quran/*.json.gz, see bundled_quran.dart and
/// tool/build_quran_bundle.py): the complete Arabic Uthmani text, the
/// Urdu (ur.jalandhry) and English (en.sahih) translations and all 604
/// mushaf pages ship inside the app, so the Quran works with no internet
/// from the very first open. The bundle loads lazily on first Quran use
/// (never at app startup). Only other translation languages download —
/// once, then they are cached locally and work offline afterwards.
/// Every lookup below is bundle/cache first, network last.

// ---------------------------------------------------------------- models

class SurahMeta {
  SurahMeta({
    required this.number,
    required this.englishName,
    required this.arabicName,
    required this.ayahCount,
    required this.revelation,
    required this.startPage,
  });
  final int number;
  final String englishName;
  final String arabicName;
  final int ayahCount;
  final String revelation; // Makki | Madani
  final int startPage;

  factory SurahMeta.fromInfo(SurahInfo s) => SurahMeta(
    number: s.number,
    englishName: s.englishName,
    arabicName: s.arabicName,
    ayahCount: s.ayahCount,
    revelation: s.revelation,
    startPage: s.startPage,
  );
}

class Ayah {
  Ayah({
    required this.numberInSurah,
    required this.arabic,
    required this.translation,
    required this.page,
    required this.juzz,
  });
  final int numberInSurah;
  final String arabic;

  /// Translation in the user's chosen edition ('' when translation off).
  final String translation;
  final int page;
  final int juzz;
}

/// One word on a mushaf page (or the ayah-end marker).
class MushafWord {
  const MushafWord({
    required this.text,
    required this.surah,
    required this.ayah,
    required this.isEndMarker,
  });
  final String text;
  final int surah;
  final int ayah;
  final bool isEndMarker;
}

/// One printed line of the mushaf page.
class MushafLine {
  const MushafLine({required this.lineNumber, required this.words});
  final int lineNumber;
  final List<MushafWord> words;
}

/// One verse as it appears on a page (for translation list + bookmarks).
class PageVerse {
  const PageVerse({
    required this.surah,
    required this.ayah,
    required this.juzz,
  });
  final int surah;
  final int ayah;
  final int juzz;
  String get key => '$surah:$ayah';
}

class MushafPage {
  const MushafPage({
    required this.page,
    required this.juzz,
    required this.lines,
    required this.verses,
  });
  final int page;
  final int juzz;
  final List<MushafLine> lines;
  final List<PageVerse> verses;

  /// Surahs that begin on this page (ayah 1 present).
  List<int> get surahsStarting =>
      verses.where((v) => v.ayah == 1).map((v) => v.surah).toList();

  /// Line number on which [surah] begins on this page, or null.
  int? lineWhereSurahStarts(int surah) {
    for (final line in lines) {
      if (line.words.any((w) => w.surah == surah && w.ayah == 1)) {
        return line.lineNumber;
      }
    }
    return null;
  }
}

class TranslationEdition {
  const TranslationEdition({
    required this.identifier,
    required this.language,
    required this.name,
    required this.englishName,
    required this.direction,
  });
  final String identifier; // e.g. ur.jalandhry
  final String language; // e.g. ur
  final String name;
  final String englishName;
  final String direction; // ltr | rtl

  String get languageName => translationLanguageName(language);
  String get displayName => '$languageName — $englishName';

  Map<String, dynamic> toJson() => {
    'identifier': identifier,
    'language': language,
    'name': name,
    'englishName': englishName,
    'direction': direction,
  };

  factory TranslationEdition.fromJson(Map<String, dynamic> json) =>
      TranslationEdition(
        identifier: json['identifier'] as String? ?? '',
        language: json['language'] as String? ?? '',
        name: json['name'] as String? ?? '',
        englishName: json['englishName'] as String? ?? '',
        direction: json['direction'] as String? ?? 'ltr',
      );
}

/// Curated fallback used only if the editions API cannot be reached and
/// nothing is cached yet. Identifiers verified against the live API.
const fallbackTranslationEditions = <TranslationEdition>[
  TranslationEdition(
    identifier: 'ur.jalandhry',
    language: 'ur',
    name: 'فتح محمد جالندھری',
    englishName: 'Fateh Muhammad Jalandhry',
    direction: 'rtl',
  ),
  TranslationEdition(
    identifier: 'en.sahih',
    language: 'en',
    name: 'Saheeh International',
    englishName: 'Saheeh International',
    direction: 'ltr',
  ),
  TranslationEdition(
    identifier: 'bn.bengali',
    language: 'bn',
    name: 'মুহিউদ্দীন খান',
    englishName: 'Muhiuddin Khan',
    direction: 'ltr',
  ),
  TranslationEdition(
    identifier: 'tr.diyanet',
    language: 'tr',
    name: 'Diyanet İşleri',
    englishName: 'Diyanet Isleri',
    direction: 'ltr',
  ),
  TranslationEdition(
    identifier: 'id.indonesian',
    language: 'id',
    name: 'Bahasa Indonesia',
    englishName: 'Indonesian Ministry of Religious Affairs',
    direction: 'ltr',
  ),
  TranslationEdition(
    identifier: 'ms.basmeih',
    language: 'ms',
    name: 'Basmeih',
    englishName: 'Abdullah Muhammad Basmeih',
    direction: 'ltr',
  ),
  TranslationEdition(
    identifier: 'fa.makarem',
    language: 'fa',
    name: 'مکارم شیرازی',
    englishName: 'Naser Makarem Shirazi',
    direction: 'rtl',
  ),
  TranslationEdition(
    identifier: 'ps.abdulwali',
    language: 'ps',
    name: 'عبدالولي',
    englishName: 'Abdul Wali Khan',
    direction: 'rtl',
  ),
  TranslationEdition(
    identifier: 'sd.amroti',
    language: 'sd',
    name: 'امروٽي',
    englishName: 'Taj Mehmood Amroti',
    direction: 'rtl',
  ),
  TranslationEdition(
    identifier: 'ha.gumi',
    language: 'ha',
    name: 'Abubakar Mahmoud Gumi',
    englishName: 'Abubakar Mahmoud Gumi',
    direction: 'ltr',
  ),
  TranslationEdition(
    identifier: 'sw.barwani',
    language: 'sw',
    name: 'Ali Muhsin Al-Barwani',
    englishName: 'Ali Muhsin Al-Barwani',
    direction: 'ltr',
  ),
  TranslationEdition(
    identifier: 'fr.hamidullah',
    language: 'fr',
    name: 'Muhammad Hamidullah',
    englishName: 'Muhammad Hamidullah',
    direction: 'ltr',
  ),
  TranslationEdition(
    identifier: 'es.cortes',
    language: 'es',
    name: 'Julio Cortes',
    englishName: 'Julio Cortes',
    direction: 'ltr',
  ),
  TranslationEdition(
    identifier: 'de.bubenheim',
    language: 'de',
    name: 'Bubenheim & Elyas',
    englishName: 'A. S. F. Bubenheim and N. Elyas',
    direction: 'ltr',
  ),
  TranslationEdition(
    identifier: 'ru.kuliev',
    language: 'ru',
    name: 'Эльмир Кулиев',
    englishName: 'Elmir Kuliev',
    direction: 'ltr',
  ),
  TranslationEdition(
    identifier: 'hi.hindi',
    language: 'hi',
    name: 'हिन्दी',
    englishName: 'Suhel Farooq Khan and Saifur Rahman Nadwi',
    direction: 'ltr',
  ),
  TranslationEdition(
    identifier: 'ta.tamil',
    language: 'ta',
    name: 'தமிழ்',
    englishName: 'Jan Trust Foundation',
    direction: 'ltr',
  ),
  TranslationEdition(
    identifier: 'ml.abdulhameed',
    language: 'ml',
    name: 'ചെറിയമുണ്ടം അബ്ദുൽ ഹമീദ്',
    englishName: 'Cheriyamundam Abdul Hameed and Kunhi Mohammed',
    direction: 'ltr',
  ),
  TranslationEdition(
    identifier: 'ku.asan',
    language: 'ku',
    name: 'تەفسیری ئاسان',
    englishName: 'Burhan Muhammad-Amin',
    direction: 'rtl',
  ),
  TranslationEdition(
    identifier: 'az.musayev',
    language: 'az',
    name: 'Musayev',
    englishName: 'Alikhan Musayev',
    direction: 'ltr',
  ),
  TranslationEdition(
    identifier: 'uz.sodik',
    language: 'uz',
    name: 'Мухаммад Содик',
    englishName: 'Muhammad Sodik Muhammad Yusuf',
    direction: 'ltr',
  ),
  TranslationEdition(
    identifier: 'sq.ahmeti',
    language: 'sq',
    name: 'Sherif Ahmeti',
    englishName: 'Sherif Ahmeti',
    direction: 'ltr',
  ),
  TranslationEdition(
    identifier: 'bs.korkut',
    language: 'bs',
    name: 'Besim Korkut',
    englishName: 'Besim Korkut',
    direction: 'ltr',
  ),
  TranslationEdition(
    identifier: 'zh.jian',
    language: 'zh',
    name: '马坚',
    englishName: 'Ma Jian',
    direction: 'ltr',
  ),
];

// ---------------------------------------------------------------- parsing

/// Parse a Quran.com `verses/by_page` response into lines of words,
/// preserving the printed mushaf line breaks.
MushafPage parseMushafPage(String body, int page) {
  final decoded = jsonDecode(body) as Map<String, dynamic>;
  final versesJson = decoded['verses'] as List? ?? const [];
  final verses = <PageVerse>[];
  final byLine = <int, List<MushafWord>>{};
  var juzz = juzzForPage(page);
  for (final v in versesJson) {
    final verse = v as Map<String, dynamic>;
    final key = (verse['verse_key'] as String? ?? '1:1').split(':');
    final surah = int.tryParse(key.first) ?? 1;
    final ayah = key.length > 1 ? (int.tryParse(key[1]) ?? 1) : 1;
    juzz = verse['juz_number'] as int? ?? juzz;
    verses.add(PageVerse(surah: surah, ayah: ayah, juzz: juzz));
    final words = verse['words'] as List? ?? const [];
    for (final w in words) {
      final word = w as Map<String, dynamic>;
      final line = word['line_number'] as int? ?? 1;
      byLine
          .putIfAbsent(line, () => [])
          .add(
            MushafWord(
              text:
                  word['text_uthmani'] as String? ??
                  word['text'] as String? ??
                  '',
              surah: surah,
              ayah: ayah,
              isEndMarker: word['char_type_name'] == 'end',
            ),
          );
    }
  }
  final lineNumbers = byLine.keys.toList()..sort();
  return MushafPage(
    page: page,
    juzz: juzz,
    verses: verses,
    lines: [
      for (final n in lineNumbers) MushafLine(lineNumber: n, words: byLine[n]!),
    ],
  );
}

/// Compact cache form of a mushaf page (much smaller than the raw API
/// response, which carries audio/translation fields we do not use).
String encodeMushafPage(MushafPage page) => jsonEncode({
  'page': page.page,
  'juzz': page.juzz,
  'verses': [
    for (final v in page.verses) [v.surah, v.ayah, v.juzz],
  ],
  'lines': [
    for (final l in page.lines)
      {
        'n': l.lineNumber,
        'w': [
          for (final w in l.words) [w.text, w.surah, w.ayah, w.isEndMarker],
        ],
      },
  ],
});

MushafPage decodeMushafPage(String body) =>
    decodeMushafPageMap(jsonDecode(body) as Map<String, dynamic>);

/// Decode one compact page map (the encodeMushafPage shape). The bundled
/// mushaf pages use the same shape with the end-marker flag as 1/0, so
/// both bool and int flags are accepted here.
MushafPage decodeMushafPageMap(Map<String, dynamic> m) {
  return MushafPage(
    page: m['page'] as int,
    juzz: m['juzz'] as int? ?? 1,
    verses: [
      for (final v in m['verses'] as List)
        PageVerse(
          surah: (v as List)[0] as int,
          ayah: v[1] as int,
          juzz: v[2] as int,
        ),
    ],
    lines: [
      for (final l in m['lines'] as List)
        MushafLine(
          lineNumber: (l as Map<String, dynamic>)['n'] as int,
          words: [
            for (final w in l['w'] as List)
              MushafWord(
                text: (w as List)[0] as String,
                surah: w[1] as int,
                ayah: w[2] as int,
                isEndMarker: w[3] == true || w[3] == 1,
              ),
          ],
        ),
    ],
  );
}

/// Parse the AlQuran Cloud editions list, keeping text translations only,
/// sorted by language name then translator.
List<TranslationEdition> parseTranslationEditions(String body) {
  final decoded = jsonDecode(body) as Map<String, dynamic>;
  final data = decoded['data'] as List? ?? const [];
  final editions = <TranslationEdition>[];
  for (final e in data) {
    final m = e as Map<String, dynamic>;
    if (m['format'] != 'text' || m['type'] != 'translation') continue;
    final edition = TranslationEdition.fromJson(m);
    if (edition.identifier.isEmpty) continue;
    editions.add(edition);
  }
  editions.sort((a, b) {
    final byLang = a.languageName.compareTo(b.languageName);
    return byLang != 0 ? byLang : a.englishName.compareTo(b.englishName);
  });
  return editions;
}

// ------------------------------------------------------------------- API

class QuranApi {
  QuranApi(this.store);
  final AppStore store;
  static const _alquran = 'https://api.alquran.cloud/v1';
  static const _quranCom = 'https://api.quran.com/api/v4';

  /// Surah metadata is bundled with the app — instant and offline.
  List<SurahMeta> surahList() =>
      surahs.map(SurahMeta.fromInfo).toList(growable: false);

  Future<String> _get(
    Uri uri, {
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final res = await http.get(uri).timeout(timeout);
    if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
    return res.body;
  }

  /// One mushaf page with real line breaks. Served from the offline
  /// bundle (all 604 pages ship in the app); the local cache and then
  /// the network are only fallbacks if the bundle cannot be read.
  Future<MushafPage> mushafPage(int page) async {
    final p = clampMushafPage(page);
    try {
      final pages = await BundledQuran.mushafPages();
      final parsed = decodeMushafPageMap(pages[p - 1]);
      if (parsed.page == p && parsed.lines.isNotEmpty) return parsed;
      throw Exception('Bundled page $p is empty/mismatched');
    } catch (_) {
      // Bundle unreadable: fall through to cache, then network.
    }
    final cacheKey = 'mushaf_page_$p';
    final cached = store.cachedString(cacheKey);
    if (cached != null) {
      try {
        return decodeMushafPage(cached);
      } catch (_) {
        // Corrupt cache: fall through and refetch.
      }
    }
    final body = await _get(
      Uri.parse(
        '$_quranCom/verses/by_page/$p'
        '?words=true&word_fields=text_uthmani,line_number&per_page=50',
      ),
    );
    final parsed = parseMushafPage(body, p);
    if (parsed.lines.isEmpty) throw Exception('Empty page $p');
    await store.cacheString(cacheKey, encodeMushafPage(parsed));
    return parsed;
  }

  /// All translation editions the API offers. Cache-first so the list is
  /// instant and always available offline: a cached list returns
  /// immediately while a fresh one downloads in the background for next
  /// time. With nothing cached yet, one short network attempt is made
  /// (so a first online open still gets the full list), and offline the
  /// curated fallback list is returned instead of an error.
  Future<List<TranslationEdition>> translationEditions() async {
    const cacheKey = 'translation_editions';
    final cached = store.cachedString(cacheKey);
    if (cached != null) {
      try {
        final editions = (jsonDecode(cached) as List)
            .map((e) => TranslationEdition.fromJson(e as Map<String, dynamic>))
            .where((e) => e.identifier.isNotEmpty)
            .toList();
        if (editions.isNotEmpty) {
          // Refresh for next time; failure (offline) keeps the cache.
          unawaited(() async {
            try {
              await _refreshTranslationEditions(cacheKey);
            } catch (_) {
              // Offline: cached list already returned above.
            }
          }());
          return editions;
        }
      } catch (_) {
        // Corrupt cache: fall through to the network attempt below.
      }
    }
    try {
      return await _refreshTranslationEditions(
        cacheKey,
        timeout: const Duration(seconds: 10),
      );
    } catch (_) {
      return fallbackTranslationEditions;
    }
  }

  Future<List<TranslationEdition>> _refreshTranslationEditions(
    String cacheKey, {
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final body = await _get(
      Uri.parse('$_alquran/edition?format=text&type=translation'),
      timeout: timeout,
    );
    final editions = parseTranslationEditions(body);
    if (editions.isEmpty) throw Exception('No editions');
    await store.cacheString(
      cacheKey,
      jsonEncode(editions.map((e) => e.toJson()).toList()),
    );
    return editions;
  }

  /// A surah's Arabic text plus (optionally) the chosen translation.
  /// Arabic always comes from the offline bundle, as do the Urdu
  /// (ur.jalandhry) and English (en.sahih) translations — no internet
  /// needed, even on first open. Other languages are cache-first, then
  /// downloaded once and cached. If the bundle cannot be read, the
  /// cache/network path below is the fallback.
  Future<List<Ayah>> surah(int number, {String? translationEdition}) async {
    final n = number < 1 ? 1 : (number > 114 ? 114 : number);
    final edition = translationEdition;
    if (edition == null || BundledQuran.isBundledTranslation(edition)) {
      try {
        final arabic = (await BundledQuran.arabic())[n - 1];
        final translated = edition == null
            ? const <String>[]
            : (await BundledQuran.translation(edition)!)[n - 1];
        if (arabic.isEmpty) throw Exception('Bundled surah $n is empty');
        return List.generate(arabic.length, (i) {
          final a = arabic[i];
          return Ayah(
            numberInSurah: i + 1,
            arabic: a.text,
            translation: i < translated.length ? translated[i] : '',
            page: a.page,
            juzz: a.juzz,
          );
        });
      } catch (_) {
        // Bundle unreadable: fall through to cache, then network.
      }
    }
    final cacheKey = 'surah_${n}_${edition ?? 'arabic'}';
    final cached = store.cachedString(cacheKey);
    if (cached != null) {
      try {
        return _parseSurahBody(cached, n);
      } catch (_) {
        // Corrupt cache: fall through and refetch.
      }
    }
    final editions = edition == null
        ? 'quran-uthmani'
        : 'quran-uthmani,$edition';
    final body = await _get(Uri.parse('$_alquran/surah/$n/editions/$editions'));
    final parsed = _parseSurahBody(body, n);
    await store.cacheString(cacheKey, body);
    return parsed;
  }

  List<Ayah> _parseSurahBody(String body, int number) {
    final editionList =
        (jsonDecode(body) as Map<String, dynamic>)['data'] as List;
    List<dynamic> ayahsOf(int i) =>
        (editionList[i] as Map<String, dynamic>)['ayahs'] as List;
    final arabic = ayahsOf(0);
    final translated = editionList.length > 1 ? ayahsOf(1) : const [];
    return List.generate(arabic.length, (i) {
      final a = arabic[i] as Map<String, dynamic>;
      return Ayah(
        numberInSurah: a['numberInSurah'] as int? ?? i + 1,
        arabic: a['text'] as String? ?? '',
        translation: i < translated.length
            ? (translated[i] as Map<String, dynamic>)['text'] as String? ?? ''
            : '',
        page: a['page'] as int? ?? surahInfo(number).startPage,
        juzz: a['juz'] as int? ?? 1,
      );
    });
  }

  /// Translation of every ayah on a mushaf page, keyed by "surah:ayah".
  /// Urdu/English are picked out of the offline bundle (the page's
  /// verses come from the bundled mushaf page); other languages are
  /// cache-first, then downloaded once and cached.
  Future<Map<String, String>> pageTranslation(int page, String edition) async {
    final p = clampMushafPage(page);
    if (BundledQuran.isBundledTranslation(edition)) {
      try {
        final verses = (await mushafPage(p)).verses;
        final translation = await BundledQuran.translation(edition)!;
        return {
          for (final v in verses) v.key: translation[v.surah - 1][v.ayah - 1],
        };
      } catch (_) {
        // Bundle unreadable: fall through to cache, then network.
      }
    }
    final cacheKey = 'page_translation_${p}_$edition';
    final cached = store.cachedString(cacheKey);
    if (cached != null) {
      try {
        return _parsePageTranslationBody(cached);
      } catch (_) {
        // Corrupt cache: fall through and refetch.
      }
    }
    final body = await _get(Uri.parse('$_alquran/page/$p/$edition'));
    final parsed = _parsePageTranslationBody(body);
    await store.cacheString(cacheKey, body);
    return parsed;
  }

  Map<String, String> _parsePageTranslationBody(String body) {
    final data =
        (jsonDecode(body) as Map<String, dynamic>)['data']
            as Map<String, dynamic>;
    final ayahs = data['ayahs'] as List? ?? const [];
    final result = <String, String>{};
    for (final a in ayahs) {
      final m = a as Map<String, dynamic>;
      final surahNumber =
          (m['surah'] as Map<String, dynamic>?)?['number'] as int?;
      final numberInSurah = m['numberInSurah'] as int?;
      if (surahNumber == null || numberInSurah == null) continue;
      result['$surahNumber:$numberInSurah'] = m['text'] as String? ?? '';
    }
    return result;
  }
}

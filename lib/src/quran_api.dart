import 'dart:convert';

import 'package:http/http.dart' as http;

import 'store.dart';

/// Quran text via AlQuran Cloud API (Islamic Network), attributed in app/README.
/// Editions: quran-uthmani (Arabic), ur.jalandhry (Urdu), en.sahih (English).
/// Responses are cached locally so a surah read once works offline.
class SurahMeta {
  SurahMeta({
    required this.number,
    required this.englishName,
    required this.arabicName,
    required this.ayahCount,
    required this.revelation,
  });
  final int number;
  final String englishName;
  final String arabicName;
  final int ayahCount;
  final String revelation;
}

class Ayah {
  Ayah({
    required this.numberInSurah,
    required this.arabic,
    required this.urdu,
    required this.english,
  });
  final int numberInSurah;
  final String arabic;
  final String urdu;
  final String english;
}

class QuranApi {
  QuranApi(this.store);
  final AppStore store;
  static const _base = 'https://api.alquran.cloud/v1';

  Future<List<SurahMeta>> surahList() async {
    final cached = store.cachedSurahList();
    String body;
    try {
      final res = await http
          .get(Uri.parse('$_base/surah'))
          .timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
      body = res.body;
      await store.cacheSurahList(body);
    } catch (_) {
      if (cached == null) rethrow;
      body = cached;
    }
    final data = (jsonDecode(body) as Map<String, dynamic>)['data'] as List;
    return data.map((e) {
      final m = e as Map<String, dynamic>;
      return SurahMeta(
        number: m['number'] as int,
        englishName: m['englishName'] as String? ?? '',
        arabicName: m['name'] as String? ?? '',
        ayahCount: m['numberOfAyahs'] as int? ?? 0,
        revelation: m['revelationType'] as String? ?? '',
      );
    }).toList();
  }

  Future<List<Ayah>> surah(int number) async {
    final cached = store.cachedSurah(number);
    String body;
    try {
      final res = await http
          .get(
            Uri.parse(
              '$_base/surah/$number/editions/quran-uthmani,ur.jalandhry,en.sahih',
            ),
          )
          .timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
      body = res.body;
      await store.cacheSurah(number, body);
    } catch (_) {
      if (cached == null) rethrow;
      body = cached;
    }
    final editions = (jsonDecode(body) as Map<String, dynamic>)['data'] as List;
    List<dynamic> ayahsOf(int i) =>
        (editions[i] as Map<String, dynamic>)['ayahs'] as List;
    final arabic = ayahsOf(0);
    final urdu = ayahsOf(1);
    final english = ayahsOf(2);
    return List.generate(arabic.length, (i) {
      String text(List<dynamic> list) =>
          (list[i] as Map<String, dynamic>)['text'] as String? ?? '';
      return Ayah(
        numberInSurah:
            (arabic[i] as Map<String, dynamic>)['numberInSurah'] as int? ??
            i + 1,
        arabic: text(arabic),
        urdu: text(urdu),
        english: text(english),
      );
    });
  }
}

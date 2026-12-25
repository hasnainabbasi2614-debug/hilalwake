import 'dart:convert';

/// Tilawat nishanaat (recitation marks) of the printed mushaf, bundled
/// offline in assets/quran/marks.json.gz (built by
/// tool/build_quran_bundle.py from AlQuran Cloud `quran-uthmani` ayah
/// metadata: ruku / hizbQuarter / sajda / manzil fields):
///
/// - Ruku ends: 556 — the ع mark at the end of each ruku.
/// - Hizb-quarter starts: 240 — ۞ at the start of every rub' al-hizb
///   (ربع / نصف / ثلاثة أرباع / حزب), 60 hizb × 4 quarters.
/// - Sajdah ayahs: 15 in the source (includes the second sajdah of
///   Surah Al-Hajj, 22:77; the Hanafi count of 14 excludes it).
/// - Manzil starts: 7 — the seven weekly portions.
class QuranMarks {
  QuranMarks._({
    required this.rukuEnds,
    required this.hizbQuarterStarts,
    required this.sajdahs,
    required this.manzilStarts,
  });

  /// "surah:ayah" -> ruku number (1..556), at the ayah where it ends.
  final Map<String, int> rukuEnds;

  /// "surah:ayah" -> hizb quarter number (1..240), at its first ayah.
  final Map<String, int> hizbQuarterStarts;

  /// "surah:ayah" -> sajdah number (1..15).
  final Map<String, int> sajdahs;

  /// "surah:ayah" -> manzil number (1..7), at its first ayah.
  final Map<String, int> manzilStarts;

  static String key(int surah, int ayah) => '$surah:$ayah';

  int? rukuEndingAt(int surah, int ayah) => rukuEnds[key(surah, ayah)];
  int? hizbQuarterStartingAt(int surah, int ayah) =>
      hizbQuarterStarts[key(surah, ayah)];
  int? sajdahAt(int surah, int ayah) => sajdahs[key(surah, ayah)];
  int? manzilStartingAt(int surah, int ayah) => manzilStarts[key(surah, ayah)];

  bool get isEmpty =>
      rukuEnds.isEmpty && hizbQuarterStarts.isEmpty && sajdahs.isEmpty;

  static final empty = QuranMarks._(
    rukuEnds: const {},
    hizbQuarterStarts: const {},
    sajdahs: const {},
    manzilStarts: const {},
  );

  /// marks.json.gz content:
  /// {"rukuEnds":[[surah,ayah,ruku],...],
  ///  "hizbQuarterStarts":[[surah,ayah,quarter],...],
  ///  "sajdahs":[[surah,ayah,id,obligatory01],...],
  ///  "manzilStarts":[[surah,ayah,manzil],...]}
  static QuranMarks parseJson(String json) {
    final decoded = jsonDecode(json) as Map<String, dynamic>;
    Map<String, int> entries(String name) => {
      for (final e in (decoded[name] as List? ?? const []))
        key((e as List)[0] as int, e[1] as int): e[2] as int,
    };
    return QuranMarks._(
      rukuEnds: entries('rukuEnds'),
      hizbQuarterStarts: entries('hizbQuarterStarts'),
      sajdahs: entries('sajdahs'),
      manzilStarts: entries('manzilStarts'),
    );
  }
}

/// Arabic margin word for a hizb-quarter start, as printed in the
/// Madani mushaf: quarter 1 of a hizb is حزب (or جزء when it also
/// starts a juz), then ربع، نصف، ثلاثة أرباع.
String hizbQuarterArabicLabel(int hizbQuarter) {
  final position = (hizbQuarter - 1) % 4 + 1;
  return switch (position) {
    1 => (hizbQuarter - 1) % 8 == 0 ? 'جزء' : 'حزب',
    2 => 'ربع',
    3 => 'نصف',
    _ => 'ثلاثة أرباع',
  };
}

/// Roman name for a hizb-quarter start (for chips/labels).
String hizbQuarterRomanLabel(int hizbQuarter) {
  final position = (hizbQuarter - 1) % 4 + 1;
  final hizb = (hizbQuarter - 1) ~/ 4 + 1;
  return switch (position) {
    1 => (hizbQuarter - 1) % 8 == 0 ? 'Juz ka aaghaz' : 'Hizb $hizb ka aaghaz',
    2 => "Rub'a — Hizb $hizb ka chautha hissa",
    3 => 'Nisf — Hizb $hizb ka aadha hissa',
    _ => "Thalatha Arba' — Hizb $hizb ke teen chauthai",
  };
}

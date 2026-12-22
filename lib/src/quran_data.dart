/// Static Quran metadata (Madani mushaf, 604 pages).
/// Surah names/ayah counts/start pages and juzz boundaries follow the
/// standard Madani mushaf as published by Quran.com API v4 metadata.
library;

class SurahInfo {
  const SurahInfo(
    this.number,
    this.englishName,
    this.arabicName,
    this.ayahCount,
    this.revelation,
    this.startPage,
  );
  final int number;
  final String englishName;
  final String arabicName;
  final int ayahCount;
  final String revelation; // Makki | Madani
  final int startPage; // first mushaf page (1-604)
}

const surahs = <SurahInfo>[
  SurahInfo(1, 'Al-Fatihah', 'الفاتحة', 7, 'Makki', 1),
  SurahInfo(2, 'Al-Baqarah', 'البقرة', 286, 'Madani', 2),
  SurahInfo(3, 'Ali \'Imran', 'آل عمران', 200, 'Madani', 50),
  SurahInfo(4, 'An-Nisa', 'النساء', 176, 'Madani', 77),
  SurahInfo(5, 'Al-Ma\'idah', 'المائدة', 120, 'Madani', 106),
  SurahInfo(6, 'Al-An\'am', 'الأنعام', 165, 'Makki', 128),
  SurahInfo(7, 'Al-A\'raf', 'الأعراف', 206, 'Makki', 151),
  SurahInfo(8, 'Al-Anfal', 'الأنفال', 75, 'Madani', 177),
  SurahInfo(9, 'At-Tawbah', 'التوبة', 129, 'Madani', 187),
  SurahInfo(10, 'Yunus', 'يونس', 109, 'Makki', 208),
  SurahInfo(11, 'Hud', 'هود', 123, 'Makki', 221),
  SurahInfo(12, 'Yusuf', 'يوسف', 111, 'Makki', 235),
  SurahInfo(13, 'Ar-Ra\'d', 'الرعد', 43, 'Madani', 249),
  SurahInfo(14, 'Ibrahim', 'ابراهيم', 52, 'Makki', 255),
  SurahInfo(15, 'Al-Hijr', 'الحجر', 99, 'Makki', 262),
  SurahInfo(16, 'An-Nahl', 'النحل', 128, 'Makki', 267),
  SurahInfo(17, 'Al-Isra', 'الإسراء', 111, 'Makki', 282),
  SurahInfo(18, 'Al-Kahf', 'الكهف', 110, 'Makki', 293),
  SurahInfo(19, 'Maryam', 'مريم', 98, 'Makki', 305),
  SurahInfo(20, 'Taha', 'طه', 135, 'Makki', 312),
  SurahInfo(21, 'Al-Anbya', 'الأنبياء', 112, 'Makki', 322),
  SurahInfo(22, 'Al-Hajj', 'الحج', 78, 'Madani', 332),
  SurahInfo(23, 'Al-Mu\'minun', 'المؤمنون', 118, 'Makki', 342),
  SurahInfo(24, 'An-Nur', 'النور', 64, 'Madani', 350),
  SurahInfo(25, 'Al-Furqan', 'الفرقان', 77, 'Makki', 359),
  SurahInfo(26, 'Ash-Shu\'ara', 'الشعراء', 227, 'Makki', 367),
  SurahInfo(27, 'An-Naml', 'النمل', 93, 'Makki', 377),
  SurahInfo(28, 'Al-Qasas', 'القصص', 88, 'Makki', 385),
  SurahInfo(29, 'Al-\'Ankabut', 'العنكبوت', 69, 'Makki', 396),
  SurahInfo(30, 'Ar-Rum', 'الروم', 60, 'Makki', 404),
  SurahInfo(31, 'Luqman', 'لقمان', 34, 'Makki', 411),
  SurahInfo(32, 'As-Sajdah', 'السجدة', 30, 'Makki', 415),
  SurahInfo(33, 'Al-Ahzab', 'الأحزاب', 73, 'Madani', 418),
  SurahInfo(34, 'Saba', 'سبإ', 54, 'Makki', 428),
  SurahInfo(35, 'Fatir', 'فاطر', 45, 'Makki', 434),
  SurahInfo(36, 'Ya-Sin', 'يس', 83, 'Makki', 440),
  SurahInfo(37, 'As-Saffat', 'الصافات', 182, 'Makki', 446),
  SurahInfo(38, 'Sad', 'ص', 88, 'Makki', 453),
  SurahInfo(39, 'Az-Zumar', 'الزمر', 75, 'Makki', 458),
  SurahInfo(40, 'Ghafir', 'غافر', 85, 'Makki', 467),
  SurahInfo(41, 'Fussilat', 'فصلت', 54, 'Makki', 477),
  SurahInfo(42, 'Ash-Shuraa', 'الشورى', 53, 'Makki', 483),
  SurahInfo(43, 'Az-Zukhruf', 'الزخرف', 89, 'Makki', 489),
  SurahInfo(44, 'Ad-Dukhan', 'الدخان', 59, 'Makki', 496),
  SurahInfo(45, 'Al-Jathiyah', 'الجاثية', 37, 'Makki', 499),
  SurahInfo(46, 'Al-Ahqaf', 'الأحقاف', 35, 'Makki', 502),
  SurahInfo(47, 'Muhammad', 'محمد', 38, 'Madani', 507),
  SurahInfo(48, 'Al-Fath', 'الفتح', 29, 'Madani', 511),
  SurahInfo(49, 'Al-Hujurat', 'الحجرات', 18, 'Madani', 515),
  SurahInfo(50, 'Qaf', 'ق', 45, 'Makki', 518),
  SurahInfo(51, 'Adh-Dhariyat', 'الذاريات', 60, 'Makki', 520),
  SurahInfo(52, 'At-Tur', 'الطور', 49, 'Makki', 523),
  SurahInfo(53, 'An-Najm', 'النجم', 62, 'Makki', 526),
  SurahInfo(54, 'Al-Qamar', 'القمر', 55, 'Makki', 528),
  SurahInfo(55, 'Ar-Rahman', 'الرحمن', 78, 'Madani', 531),
  SurahInfo(56, 'Al-Waqi\'ah', 'الواقعة', 96, 'Makki', 534),
  SurahInfo(57, 'Al-Hadid', 'الحديد', 29, 'Madani', 537),
  SurahInfo(58, 'Al-Mujadila', 'المجادلة', 22, 'Madani', 542),
  SurahInfo(59, 'Al-Hashr', 'الحشر', 24, 'Madani', 545),
  SurahInfo(60, 'Al-Mumtahanah', 'الممتحنة', 13, 'Madani', 549),
  SurahInfo(61, 'As-Saf', 'الصف', 14, 'Madani', 551),
  SurahInfo(62, 'Al-Jumu\'ah', 'الجمعة', 11, 'Madani', 553),
  SurahInfo(63, 'Al-Munafiqun', 'المنافقون', 11, 'Madani', 554),
  SurahInfo(64, 'At-Taghabun', 'التغابن', 18, 'Madani', 556),
  SurahInfo(65, 'At-Talaq', 'الطلاق', 12, 'Madani', 558),
  SurahInfo(66, 'At-Tahrim', 'التحريم', 12, 'Madani', 560),
  SurahInfo(67, 'Al-Mulk', 'الملك', 30, 'Makki', 562),
  SurahInfo(68, 'Al-Qalam', 'القلم', 52, 'Makki', 564),
  SurahInfo(69, 'Al-Haqqah', 'الحاقة', 52, 'Makki', 566),
  SurahInfo(70, 'Al-Ma\'arij', 'المعارج', 44, 'Makki', 568),
  SurahInfo(71, 'Nuh', 'نوح', 28, 'Makki', 570),
  SurahInfo(72, 'Al-Jinn', 'الجن', 28, 'Makki', 572),
  SurahInfo(73, 'Al-Muzzammil', 'المزمل', 20, 'Makki', 574),
  SurahInfo(74, 'Al-Muddaththir', 'المدثر', 56, 'Makki', 575),
  SurahInfo(75, 'Al-Qiyamah', 'القيامة', 40, 'Makki', 577),
  SurahInfo(76, 'Al-Insan', 'الانسان', 31, 'Madani', 578),
  SurahInfo(77, 'Al-Mursalat', 'المرسلات', 50, 'Makki', 580),
  SurahInfo(78, 'An-Naba', 'النبإ', 40, 'Makki', 582),
  SurahInfo(79, 'An-Nazi\'at', 'النازعات', 46, 'Makki', 583),
  SurahInfo(80, '\'Abasa', 'عبس', 42, 'Makki', 585),
  SurahInfo(81, 'At-Takwir', 'التكوير', 29, 'Makki', 586),
  SurahInfo(82, 'Al-Infitar', 'الإنفطار', 19, 'Makki', 587),
  SurahInfo(83, 'Al-Mutaffifin', 'المطففين', 36, 'Makki', 587),
  SurahInfo(84, 'Al-Inshiqaq', 'الإنشقاق', 25, 'Makki', 589),
  SurahInfo(85, 'Al-Buruj', 'البروج', 22, 'Makki', 590),
  SurahInfo(86, 'At-Tariq', 'الطارق', 17, 'Makki', 591),
  SurahInfo(87, 'Al-A\'la', 'الأعلى', 19, 'Makki', 591),
  SurahInfo(88, 'Al-Ghashiyah', 'الغاشية', 26, 'Makki', 592),
  SurahInfo(89, 'Al-Fajr', 'الفجر', 30, 'Makki', 593),
  SurahInfo(90, 'Al-Balad', 'البلد', 20, 'Makki', 594),
  SurahInfo(91, 'Ash-Shams', 'الشمس', 15, 'Makki', 595),
  SurahInfo(92, 'Al-Layl', 'الليل', 21, 'Makki', 595),
  SurahInfo(93, 'Ad-Duhaa', 'الضحى', 11, 'Makki', 596),
  SurahInfo(94, 'Ash-Sharh', 'الشرح', 8, 'Makki', 596),
  SurahInfo(95, 'At-Tin', 'التين', 8, 'Makki', 597),
  SurahInfo(96, 'Al-\'Alaq', 'العلق', 19, 'Makki', 597),
  SurahInfo(97, 'Al-Qadr', 'القدر', 5, 'Makki', 598),
  SurahInfo(98, 'Al-Bayyinah', 'البينة', 8, 'Madani', 598),
  SurahInfo(99, 'Az-Zalzalah', 'الزلزلة', 8, 'Madani', 599),
  SurahInfo(100, 'Al-\'Adiyat', 'العاديات', 11, 'Makki', 599),
  SurahInfo(101, 'Al-Qari\'ah', 'القارعة', 11, 'Makki', 600),
  SurahInfo(102, 'At-Takathur', 'التكاثر', 8, 'Makki', 600),
  SurahInfo(103, 'Al-\'Asr', 'العصر', 3, 'Makki', 601),
  SurahInfo(104, 'Al-Humazah', 'الهمزة', 9, 'Makki', 601),
  SurahInfo(105, 'Al-Fil', 'الفيل', 5, 'Makki', 601),
  SurahInfo(106, 'Quraysh', 'قريش', 4, 'Makki', 602),
  SurahInfo(107, 'Al-Ma\'un', 'الماعون', 7, 'Makki', 602),
  SurahInfo(108, 'Al-Kawthar', 'الكوثر', 3, 'Makki', 602),
  SurahInfo(109, 'Al-Kafirun', 'الكافرون', 6, 'Makki', 603),
  SurahInfo(110, 'An-Nasr', 'النصر', 3, 'Madani', 603),
  SurahInfo(111, 'Al-Masad', 'المسد', 5, 'Makki', 603),
  SurahInfo(112, 'Al-Ikhlas', 'الإخلاص', 4, 'Makki', 604),
  SurahInfo(113, 'Al-Falaq', 'الفلق', 5, 'Makki', 604),
  SurahInfo(114, 'An-Nas', 'الناس', 6, 'Makki', 604),
];

/// Common Urdu names of the surahs (same order as [surahs]), so the
/// surah search works when the user types the Urdu name — e.g.
/// "الکہف", "یس" or "الرحمن" — not only the English transliteration.
/// Where a surah is widely known by two names, both are listed.
const surahUrduNames = <String>[
  'الفاتحہ',
  'البقرہ',
  'آل عمران',
  'النساء',
  'المائدہ',
  'الانعام',
  'الاعراف',
  'الانفال',
  'التوبہ',
  'یونس',
  'ہود',
  'یوسف',
  'الرعد',
  'ابراہیم',
  'الحجر',
  'النحل',
  'الاسراء بنی اسرائیل',
  'الکہف',
  'مریم',
  'طہ',
  'الانبیاء',
  'الحج',
  'المؤمنون',
  'النور',
  'الفرقان',
  'الشعراء',
  'النمل',
  'القصص',
  'العنکبوت',
  'الروم',
  'لقمان',
  'السجدہ',
  'الاحزاب',
  'سبا',
  'فاطر',
  'یس',
  'الصافات',
  'ص',
  'الزمر',
  'المؤمن غافر',
  'حم السجدہ فصلت',
  'الشوری',
  'الزخرف',
  'الدخان',
  'الجاثیہ',
  'الاحقاف',
  'محمد',
  'الفتح',
  'الحجرات',
  'ق',
  'الذاریات',
  'الطور',
  'النجم',
  'القمر',
  'الرحمن',
  'الواقعہ',
  'الحدید',
  'المجادلہ',
  'الحشر',
  'الممتحنہ',
  'الصف',
  'الجمعہ',
  'المنافقون',
  'التغابن',
  'الطلاق',
  'التحریم',
  'الملک',
  'القلم',
  'الحاقہ',
  'المعارج',
  'نوح',
  'الجن',
  'المزمل',
  'المدثر',
  'القیامہ',
  'الانسان الدھر',
  'المرسلات',
  'النباء',
  'النازعات',
  'عبس',
  'التکویر',
  'الانفطار',
  'المطففین',
  'الانشقاق',
  'البروج',
  'الطارق',
  'الاعلی',
  'الغاشیہ',
  'الفجر',
  'البلد',
  'الشمس',
  'اللیل',
  'الضحی',
  'الانشراح الشرح',
  'التین',
  'العلق',
  'القدر',
  'البینہ',
  'الزلزال الزلزلہ',
  'العادیات',
  'القارعہ',
  'التکاثر',
  'العصر',
  'الہمزہ',
  'الفیل',
  'قریش',
  'الماعون',
  'الکوثر',
  'الکافرون',
  'النصر',
  'اللہب المسد',
  'الاخلاص',
  'الفلق',
  'الناس',
];

extension SurahUrduName on SurahInfo {
  /// Common Urdu name, e.g. "الکہف" for Al-Kahf.
  String get urduName => surahUrduNames[number - 1];
}

/// Roman-Urdu spellings people commonly type that differ from the
/// English transliteration (surah number -> extra search words).
const _surahRomanAliases = <int, String>{
  1: 'fatiha fateha',
  2: 'baqara baqarah',
  3: 'imran ale imran',
  4: 'nisa',
  5: 'maida maidah',
  6: 'anaam inaam',
  7: 'araaf araf',
  9: 'tauba toba',
  10: 'younus',
  12: 'yousuf',
  14: 'ibrahim',
  17: 'bani israil isra',
  18: 'kahaf',
  19: 'mariam',
  20: 'taha',
  23: 'mominoon muminun',
  26: 'shuara',
  36: 'yaseen yasin',
  40: 'momin ghafir',
  41: 'hameem sajda fussilat',
  55: 'rehman rahman',
  56: 'waqia waqiah',
  67: 'mulk',
  76: 'dahar dahr insaan',
  78: 'naba',
  94: 'inshirah alam nashrah',
  97: 'qadar laylatul qadr',
  99: 'zalzala zilzal',
  105: 'feel fil',
  108: 'kausar kauthar',
  109: 'kafiroon',
  111: 'lahab masad abu lahab',
  112: 'ikhlas ikhlaas',
  113: 'falaq',
  114: 'naas',
};

/// Normalise a surah search query / name for comparison: lowercase,
/// strip spaces, hyphens and punctuation, drop Arabic vowel marks,
/// and unify Arabic/Urdu letter variants (ي/ی, ك/ک, ة/ہ, إأآ/ا,
/// ى/ی, ؤ/و, ئ/ی) so typing with either keyboard still matches.
String normalizeSurahSearch(String input) {
  final buffer = StringBuffer();
  for (final rune in input.toLowerCase().runes) {
    // Arabic vowel marks / superscript signs: skip.
    if ((rune >= 0x064B && rune <= 0x0652) ||
        rune == 0x0670 ||
        (rune >= 0x06D6 && rune <= 0x06ED)) {
      continue;
    }
    final ch = switch (rune) {
      0x064A => 'ی', // ي -> ی
      0x0643 => 'ک', // ك -> ک
      0x0629 => 'ہ', // ة -> ہ
      0x0625 || 0x0623 || 0x0622 || 0x0671 => 'ا', // إ أ آ ٱ -> ا
      0x0649 => 'ی', // ى -> ی
      0x0624 => 'و', // ؤ -> و
      0x0626 => 'ی', // ئ -> ی
      0x06BE => 'ھ', // ھ stays distinct-ish; normalise to itself
      _ => String.fromCharCode(rune),
    };
    // Keep letters/digits only (drops spaces, hyphens, apostrophes).
    if (RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(ch)) {
      buffer.write(ch);
    }
  }
  return buffer.toString();
}

/// Does [surah] match a user-typed [query]? Matches the surah
/// number, English name, Arabic name, Urdu name and common
/// Roman-Urdu spellings. Empty query matches everything.
bool surahMatchesSearch(SurahInfo surah, String query) {
  final q = normalizeSurahSearch(query);
  if (q.isEmpty) return true;
  if (surah.number.toString() == q) return true;
  final haystacks = [
    surah.englishName,
    surah.arabicName,
    surah.urduName,
    _surahRomanAliases[surah.number] ?? '',
  ];
  return haystacks.any((h) => normalizeSurahSearch(h).contains(q));
}

class JuzzInfo {
  const JuzzInfo(this.number, this.startSurah, this.startAyah, this.startPage);
  final int number;
  final int startSurah;
  final int startAyah;
  final int startPage;
}

const ajza = <JuzzInfo>[
  JuzzInfo(1, 1, 1, 1),
  JuzzInfo(2, 2, 142, 22),
  JuzzInfo(3, 2, 253, 42),
  JuzzInfo(4, 3, 93, 62),
  JuzzInfo(5, 4, 24, 82),
  JuzzInfo(6, 4, 148, 102),
  JuzzInfo(7, 5, 82, 121),
  JuzzInfo(8, 6, 111, 142),
  JuzzInfo(9, 7, 88, 162),
  JuzzInfo(10, 8, 41, 182),
  JuzzInfo(11, 9, 93, 201),
  JuzzInfo(12, 11, 6, 222),
  JuzzInfo(13, 12, 53, 242),
  JuzzInfo(14, 15, 1, 262),
  JuzzInfo(15, 17, 1, 282),
  JuzzInfo(16, 18, 75, 302),
  JuzzInfo(17, 21, 1, 322),
  JuzzInfo(18, 23, 1, 342),
  JuzzInfo(19, 25, 21, 362),
  JuzzInfo(20, 27, 56, 382),
  JuzzInfo(21, 29, 46, 402),
  JuzzInfo(22, 33, 31, 422),
  JuzzInfo(23, 36, 28, 442),
  JuzzInfo(24, 39, 32, 462),
  JuzzInfo(25, 41, 47, 482),
  JuzzInfo(26, 46, 1, 502),
  JuzzInfo(27, 51, 31, 522),
  JuzzInfo(28, 58, 1, 542),
  JuzzInfo(29, 67, 1, 562),
  JuzzInfo(30, 78, 1, 582),
];

const totalMushafPages = 604;

/// Clamp any user-entered page number into the valid mushaf range.
int clampMushafPage(int page) =>
    page < 1 ? 1 : (page > totalMushafPages ? totalMushafPages : page);

bool isValidMushafPage(int page) => page >= 1 && page <= totalMushafPages;

SurahInfo surahInfo(int number) =>
    surahs[(number < 1 ? 1 : (number > 114 ? 114 : number)) - 1];

/// Juzz (1-30) that a mushaf page belongs to (the juzz that started most
/// recently at or before this page).
int juzzForPage(int page) {
  final p = clampMushafPage(page);
  var result = 1;
  for (final j in ajza) {
    if (j.startPage <= p) result = j.number;
  }
  return result;
}

/// Surahs whose first ayah falls on this page.
List<SurahInfo> surahsStartingOnPage(int page) =>
    surahs.where((s) => s.startPage == page).toList();

/// The surah most recently started at or before this page.
SurahInfo surahForPage(int page) {
  final p = clampMushafPage(page);
  var result = surahs.first;
  for (final s in surahs) {
    if (s.startPage <= p) result = s;
  }
  return result;
}

/// Bismillah is printed before every surah except Al-Fatihah (it is its
/// first ayah) and At-Tawbah (9).
bool surahHasBismillahHeader(int surah) => surah != 1 && surah != 9;

const bismillahText = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ';

/// A saved bookmark: one ayah, with the mushaf page it sits on so the
/// reader can jump straight there.
class Bookmark {
  const Bookmark({
    required this.surah,
    required this.ayah,
    required this.page,
    required this.createdAt,
  });
  final int surah;
  final int ayah;
  final int page;
  final int createdAt; // epoch millis

  String get key => '$surah:$ayah';

  Map<String, dynamic> toJson() => {
    'surah': surah,
    'ayah': ayah,
    'page': page,
    'createdAt': createdAt,
  };

  factory Bookmark.fromJson(Map<String, dynamic> json) => Bookmark(
    surah: json['surah'] as int? ?? 1,
    ayah: json['ayah'] as int? ?? 1,
    page: json['page'] as int? ?? 1,
    createdAt: json['createdAt'] as int? ?? 0,
  );
}

/// Human-readable names for the translation language codes that the
/// AlQuran Cloud editions API actually offers.
const translationLanguageNames = <String, String>{
  'am': 'Amharic',
  'ar': 'Arabic',
  'az': 'Azerbaijani',
  'ba': 'Bashkir',
  'ber': 'Berber (Tamazight)',
  'bg': 'Bulgarian',
  'bn': 'Bengali',
  'bs': 'Bosnian',
  'ce': 'Chechen',
  'cs': 'Czech',
  'de': 'German',
  'dv': 'Dhivehi',
  'en': 'English',
  'es': 'Spanish',
  'fa': 'Persian (Farsi)',
  'fr': 'French',
  'ha': 'Hausa',
  'hi': 'Hindi',
  'id': 'Indonesian',
  'it': 'Italian',
  'ja': 'Japanese',
  'ko': 'Korean',
  'ku': 'Kurdish',
  'ml': 'Malayalam',
  'ms': 'Malay',
  'my': 'Burmese',
  'nl': 'Dutch',
  'no': 'Norwegian',
  'pl': 'Polish',
  'ps': 'Pashto',
  'pt': 'Portuguese',
  'ro': 'Romanian',
  'ru': 'Russian',
  'sd': 'Sindhi',
  'si': 'Sinhala',
  'so': 'Somali',
  'sq': 'Albanian',
  'sv': 'Swedish',
  'sw': 'Swahili',
  'ta': 'Tamil',
  'tg': 'Tajik',
  'th': 'Thai',
  'tr': 'Turkish',
  'tt': 'Tatar',
  'ug': 'Uyghur',
  'ur': 'Urdu',
  'uz': 'Uzbek',
  'zh': 'Chinese',
};

String translationLanguageName(String code) =>
    translationLanguageNames[code] ?? code.toUpperCase();

/// Whether a translation language is normally read right-to-left.
bool isRtlTranslationLanguage(String code) =>
    const {'ar', 'fa', 'ps', 'sd', 'ur', 'ug', 'ku'}.contains(code);

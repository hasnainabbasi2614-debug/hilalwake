import 'cities.dart';
import 'quran_api.dart';
import 'quran_data.dart';

/// App-language support.
///
/// The language picker lists every language that has a Quran translation
/// in the AlQuran Cloud editions list (48 languages at last check).
/// Choosing one sets the Quran translation to that language.
///
/// UI coverage (saaf baat): English and Roman Urdu have the full UI.
/// The languages in [coreUiLanguages] have the core UI (tabs, home,
/// Ramadan, settings headings) translated; deeper screens fall back to
/// English. All other picker languages get the Quran translation in
/// that language with an English UI.
const coreUiLanguages = {
  'en',
  'ur',
  'ar',
  'bn',
  'tr',
  'id',
  'ms',
  'fr',
  'es',
  'hi',
  'fa',
  'ps',
  'sd',
  'ha',
  'sw',
  'de',
  'ru',
};

bool isRtlUiLanguage(String code) =>
    const {'ar', 'ur', 'fa', 'ps', 'sd', 'ku', 'ug'}.contains(code);

/// One picker entry: a language plus the default translation edition
/// chosen for it (first edition the API lists for that language).
class AppLanguageChoice {
  const AppLanguageChoice({
    required this.code,
    required this.name,
    required this.edition,
  });
  final String code;
  final String name;
  final TranslationEdition edition;

  bool get hasCoreUi => coreUiLanguages.contains(code);
  bool get isRtl => isRtlUiLanguage(code);
}

/// Group translation editions into one choice per language, sorted by
/// language name. Pure function so it is unit-testable.
List<AppLanguageChoice> languageChoicesFromEditions(
  List<TranslationEdition> editions,
) {
  final byCode = <String, TranslationEdition>{};
  for (final e in editions) {
    byCode.putIfAbsent(e.language, () => e);
  }
  final choices = [
    for (final e in byCode.values)
      AppLanguageChoice(
        code: e.language,
        name: translationLanguageName(e.language),
        edition: e,
      ),
  ];
  choices.sort((a, b) => a.name.compareTo(b.name));
  return choices;
}

/// Core UI strings for the major languages. Keys not present here fall
/// back to English (see HilalWakeApp.t).
const coreUiStrings = <String, Map<String, String>>{
  'ar': {
    'home': 'الرئيسية',
    'quran': 'القرآن',
    'ramadanTab': 'رمضان',
    'settings': 'الإعدادات',
    'nextPrayer': 'الصلاة القادمة',
    'sehriEnd': 'ينتهي السحور',
    'iftar': 'الإفطار',
    'language': 'اللغة',
    'translation': 'الترجمة',
    'sehriWakeSetting': 'منبه السحور',
    'widgetAdd': 'إضافة الأداة إلى الشاشة الرئيسية',
  },
  'bn': {
    'home': 'হোম',
    'quran': 'কুরআন',
    'ramadanTab': 'রমজান',
    'settings': 'সেটিংস',
    'nextPrayer': 'পরবর্তী নামাজ',
    'sehriEnd': 'সেহরি শেষ',
    'iftar': 'ইফতার',
    'language': 'ভাষা',
    'translation': 'অনুবাদ',
    'sehriWakeSetting': 'সেহরির অ্যালার্ম',
    'widgetAdd': 'হোম স্ক্রিনে উইজেট যোগ করুন',
  },
  'tr': {
    'home': 'Ana Sayfa',
    'quran': 'Kur’an',
    'ramadanTab': 'Ramazan',
    'settings': 'Ayarlar',
    'nextPrayer': 'Sonraki namaz',
    'sehriEnd': 'Sahur bitişi',
    'iftar': 'İftar',
    'language': 'Dil',
    'translation': 'Çeviri',
    'sehriWakeSetting': 'Sahur alarmı',
    'widgetAdd': 'Ana ekrana widget ekle',
  },
  'id': {
    'home': 'Beranda',
    'quran': 'Al-Qur’an',
    'ramadanTab': 'Ramadan',
    'settings': 'Pengaturan',
    'nextPrayer': 'Sholat berikutnya',
    'sehriEnd': 'Sahur berakhir',
    'iftar': 'Buka puasa',
    'language': 'Bahasa',
    'translation': 'Terjemahan',
    'sehriWakeSetting': 'Alarm sahur',
    'widgetAdd': 'Tambahkan widget ke layar utama',
  },
  'ms': {
    'home': 'Laman Utama',
    'quran': 'Al-Quran',
    'ramadanTab': 'Ramadan',
    'settings': 'Tetapan',
    'nextPrayer': 'Solat seterusnya',
    'sehriEnd': 'Sahur tamat',
    'iftar': 'Berbuka',
    'language': 'Bahasa',
    'translation': 'Terjemahan',
    'sehriWakeSetting': 'Penggera sahur',
    'widgetAdd': 'Tambah widget ke skrin utama',
  },
  'fr': {
    'home': 'Accueil',
    'quran': 'Coran',
    'ramadanTab': 'Ramadan',
    'settings': 'Réglages',
    'nextPrayer': 'Prochaine prière',
    'sehriEnd': 'Fin du suhoor',
    'iftar': 'Iftar',
    'language': 'Langue',
    'translation': 'Traduction',
    'sehriWakeSetting': 'Alarme du suhoor',
    'widgetAdd': 'Ajouter le widget à l’écran d’accueil',
  },
  'es': {
    'home': 'Inicio',
    'quran': 'Corán',
    'ramadanTab': 'Ramadán',
    'settings': 'Ajustes',
    'nextPrayer': 'Próxima oración',
    'sehriEnd': 'Fin del suhur',
    'iftar': 'Iftar',
    'language': 'Idioma',
    'translation': 'Traducción',
    'sehriWakeSetting': 'Alarma del suhur',
    'widgetAdd': 'Añadir widget a la pantalla de inicio',
  },
  'hi': {
    'home': 'होम',
    'quran': 'क़ुरआन',
    'ramadanTab': 'रमज़ान',
    'settings': 'सेटिंग्स',
    'nextPrayer': 'अगली नमाज़',
    'sehriEnd': 'सहरी समाप्त',
    'iftar': 'इफ़्तार',
    'language': 'भाषा',
    'translation': 'अनुवाद',
    'sehriWakeSetting': 'सहरी अलार्म',
    'widgetAdd': 'होम स्क्रीन पर विजेट जोड़ें',
  },
  'fa': {
    'home': 'خانه',
    'quran': 'قرآن',
    'ramadanTab': 'رمضان',
    'settings': 'تنظیمات',
    'nextPrayer': 'نماز بعدی',
    'sehriEnd': 'پایان سحری',
    'iftar': 'افطار',
    'language': 'زبان',
    'translation': 'ترجمه',
    'sehriWakeSetting': 'زنگ سحری',
    'widgetAdd': 'افزودن ابزارک به صفحه اصلی',
  },
  'ps': {
    'home': 'کور',
    'quran': 'قرآن',
    'ramadanTab': 'روژه',
    'settings': 'تنظیمات',
    'nextPrayer': 'راتلونکی لمونځ',
    'sehriEnd': 'پیشلمي پای',
    'iftar': 'روژه ماتول',
    'language': 'ژبه',
    'translation': 'ژباړه',
    'sehriWakeSetting': 'د پیشلمي الارم',
    'widgetAdd': 'ویجټ کور سکرین ته اضافه کړئ',
  },
  'sd': {
    'home': 'گهر',
    'quran': 'قرآن',
    'ramadanTab': 'رمضان',
    'settings': 'سيٽنگون',
    'nextPrayer': 'ايندڙ نماز',
    'sehriEnd': 'سحري ختم',
    'iftar': 'افطار',
    'language': 'ٻولي',
    'translation': 'ترجمو',
    'sehriWakeSetting': 'سحري جو الارم',
    'widgetAdd': 'هوم اسڪرين تي وجيٽ شامل ڪريو',
  },
  'ha': {
    'home': 'Gida',
    'quran': 'Alƙur’ani',
    'ramadanTab': 'Ramadan',
    'settings': 'Saituna',
    'nextPrayer': 'Sallah ta gaba',
    'sehriEnd': 'Suhur ya ƙare',
    'iftar': 'Buɗe baki',
    'language': 'Harshe',
    'translation': 'Fassara',
    'sehriWakeSetting': 'Ƙararrawar suhur',
    'widgetAdd': 'Ƙara widget a allon gida',
  },
  'sw': {
    'home': 'Nyumbani',
    'quran': 'Quran',
    'ramadanTab': 'Ramadhani',
    'settings': 'Mipangilio',
    'nextPrayer': 'Swala inayofuata',
    'sehriEnd': 'Daku inaisha',
    'iftar': 'Kufuturu',
    'language': 'Lugha',
    'translation': 'Tafsiri',
    'sehriWakeSetting': 'Kengele ya daku',
    'widgetAdd': 'Ongeza widget kwenye skrini ya nyumbani',
  },
  'de': {
    'home': 'Start',
    'quran': 'Koran',
    'ramadanTab': 'Ramadan',
    'settings': 'Einstellungen',
    'nextPrayer': 'Nächstes Gebet',
    'sehriEnd': 'Suhur endet',
    'iftar': 'Iftar',
    'language': 'Sprache',
    'translation': 'Übersetzung',
    'sehriWakeSetting': 'Suhur-Wecker',
    'widgetAdd': 'Widget zum Startbildschirm hinzufügen',
  },
  'ru': {
    'home': 'Главная',
    'quran': 'Коран',
    'ramadanTab': 'Рамадан',
    'settings': 'Настройки',
    'nextPrayer': 'Следующий намаз',
    'sehriEnd': 'Сухур заканчивается',
    'iftar': 'Ифтар',
    'language': 'Язык',
    'translation': 'Перевод',
    'sehriWakeSetting': 'Будильник на сухур',
    'widgetAdd': 'Добавить виджет на главный экран',
  },
};

/// Display name for an app-language code ('ur' is the Roman Urdu UI,
/// even though its Quran translation is Urdu script).
String languageDisplayName(String code) =>
    code == 'ur' ? 'Roman Urdu' : translationLanguageName(code);

// ---------------------------------------------------------------------------
// Location-based language auto-set (first onboarding only)
// ---------------------------------------------------------------------------

/// Country -> app-language code, used once at onboarding when the user
/// first shares GPS location or picks a city manually. Keys are
/// lower-case country names as they appear in cities.dart, plus common
/// aliases. Only languages that exist in the 48-language Quran
/// translation list (see translationLanguageNames) AND have a verified
/// default edition in fallbackTranslationEditions are mapped here;
/// anything else (unknown country, Nepal, Netherlands, Norway, Sweden…)
/// falls back to English rather than guessing an edition identifier.
///
/// Notes on judgement calls:
/// - Arabic-speaking countries get the Arabic core UI ('ar'), but there
///   is NO Arabic translation edition in AlQuran Cloud (the Quran text
///   itself is Arabic; the 'ar' editions are transliteration/tafsir),
///   so their Quran translation is set to English (en.sahih) and the
///   onboarding dialog says so plainly. See [AutoLanguageChoice].
/// - India gets Hindi UI core + Hindi translation (hi.hindi), not Urdu:
///   Hindi is the most widely understood choice country-wide; Urdu
///   speakers can switch in Settings in two taps.
/// - Sri Lanka gets Tamil translation (ta.tamil, English UI): Sri
///   Lankan Muslims are largely Tamil-speaking. Sinhala is available
///   in the picker for anyone who prefers it.
/// - Singapore / South Africa / Ireland / New Zealand get English.
const countryLanguageCodes = <String, String>{
  'pakistan': 'ur',
  // Arabic-speaking countries: Arabic core UI, English translation
  // (no Arabic translation edition exists — see note above).
  'saudi arabia': 'ar',
  'uae': 'ar',
  'united arab emirates': 'ar',
  'egypt': 'ar',
  'qatar': 'ar',
  'kuwait': 'ar',
  'oman': 'ar',
  'jordan': 'ar',
  'iraq': 'ar',
  'syria': 'ar',
  'yemen': 'ar',
  'libya': 'ar',
  'algeria': 'ar',
  'morocco': 'ar',
  'tunisia': 'ar',
  'sudan': 'ar',
  'palestine': 'ar',
  'bahrain': 'ar',
  'lebanon': 'ar',
  'turkey': 'tr',
  'türkiye': 'tr',
  'turkiye': 'tr',
  'indonesia': 'id',
  'malaysia': 'ms',
  'brunei': 'ms',
  'bangladesh': 'bn',
  'united kingdom': 'en',
  'uk': 'en',
  'united states': 'en',
  'usa': 'en',
  'canada': 'en',
  'australia': 'en',
  'ireland': 'en',
  'new zealand': 'en',
  'singapore': 'en',
  'south africa': 'en',
  'france': 'fr',
  'spain': 'es',
  'germany': 'de',
  'india': 'hi',
  'iran': 'fa',
  'afghanistan': 'ps',
  'nigeria': 'ha',
  'tanzania': 'sw',
  'kenya': 'sw',
  'russia': 'ru',
  'china': 'zh',
  'uzbekistan': 'uz',
  'azerbaijan': 'az',
  'albania': 'sq',
  'bosnia': 'bs',
  'bosnia and herzegovina': 'bs',
  'sri lanka': 'ta',
};

/// The language + Quran translation edition to auto-set for a country.
class AutoLanguageChoice {
  const AutoLanguageChoice({
    required this.country,
    required this.languageCode,
    required this.translationEdition,
    required this.translationEditionName,
    required this.translationLanguageCode,
  });

  /// Country the choice was derived from (as given / nearest city).
  final String country;

  /// App UI language code, e.g. 'ur' (Roman Urdu), 'ar', 'tr'.
  final String languageCode;

  /// Quran translation edition identifier, e.g. 'ur.jalandhry'.
  final String translationEdition;
  final String translationEditionName;

  /// Language of [translationEdition]. Equals [languageCode] except
  /// for Arabic UI, where no Arabic translation edition exists and
  /// English is used instead.
  final String translationLanguageCode;

  String get languageName => languageDisplayName(languageCode);
  bool get translationMatchesUi => translationLanguageCode == languageCode;
}

/// Auto-set choice for a country name. Unknown countries fall back to
/// English UI + English translation. Pure function, unit-tested.
AutoLanguageChoice autoLanguageForCountry(String country) {
  final code = countryLanguageCodes[country.trim().toLowerCase()] ?? 'en';
  // Default edition = the curated fallback edition for that language
  // (identifiers verified against the live API). Arabic has no entry
  // there — no Arabic translation edition exists — so it lands on the
  // English edition, exactly as documented above.
  final edition = fallbackTranslationEditions.firstWhere(
    (e) => e.language == code,
    orElse: () =>
        fallbackTranslationEditions.firstWhere((e) => e.language == 'en'),
  );
  return AutoLanguageChoice(
    country: country,
    languageCode: code,
    translationEdition: edition.identifier,
    translationEditionName: edition.displayName,
    translationLanguageCode: edition.language,
  );
}

/// Auto-set choice from GPS coordinates: nearest built-in city's
/// country, entirely on-device (no internet, no geocoding).
AutoLanguageChoice autoLanguageForCoordinates(
  double latitude,
  double longitude,
) => autoLanguageForCountry(countryForCoordinates(latitude, longitude));

/// Onboarding dialog strings for the auto-set announcement, in the
/// core-UI languages. English + Roman Urdu live in app.dart's main
/// string table; HilalWakeApp.t falls back through this map, then
/// English. '{language}' is replaced with the chosen language name.
const autoSetStrings = <String, Map<String, String>>{
  'ar': {
    'languageAutoSetTitle': 'تم تعيين اللغة',
    'languageAutoSetBody':
        'تم تعيين لغة التطبيق إلى {language} حسب بلدك. '
        'إذا أردت تغييرها، يمكنك ذلك من الإعدادات.',
    'languageAutoSetTranslationNote':
        'ملاحظة: لا توجد طبعة ترجمة عربية (القرآن نفسه بالعربية)، '
        'لذا تم تعيين الترجمة إلى الإنجليزية. يمكنك تغييرها من الإعدادات.',
  },
  'bn': {
    'languageAutoSetTitle': 'ভাষা সেট করা হয়েছে',
    'languageAutoSetBody':
        'আপনার দেশ অনুযায়ী অ্যাপের ভাষা {language} সেট করা হয়েছে। '
        'বদলাতে চাইলে সেটিংস থেকে বদলাতে পারবেন।',
  },
  'tr': {
    'languageAutoSetTitle': 'Dil ayarlandı',
    'languageAutoSetBody':
        'Uygulama dili ülkenize göre {language} olarak ayarlandı. '
        'Değiştirmek isterseniz Ayarlar’dan değiştirebilirsiniz.',
  },
  'id': {
    'languageAutoSetTitle': 'Bahasa diatur',
    'languageAutoSetBody':
        'Bahasa aplikasi diatur ke {language} berdasarkan negara Anda. '
        'Jika ingin mengubahnya, buka Pengaturan.',
  },
  'ms': {
    'languageAutoSetTitle': 'Bahasa ditetapkan',
    'languageAutoSetBody':
        'Bahasa aplikasi ditetapkan kepada {language} berdasarkan '
        'negara anda. Jika mahu menukarnya, buka Tetapan.',
  },
  'fr': {
    'languageAutoSetTitle': 'Langue définie',
    'languageAutoSetBody':
        'La langue de l’application a été définie sur {language} selon '
        'votre pays. Vous pouvez la changer dans les Réglages.',
  },
  'es': {
    'languageAutoSetTitle': 'Idioma configurado',
    'languageAutoSetBody':
        'El idioma de la aplicación se ha configurado en {language} '
        'según tu país. Puedes cambiarlo en Ajustes.',
  },
  'hi': {
    'languageAutoSetTitle': 'भाषा सेट हो गई',
    'languageAutoSetBody':
        'आपके देश के हिसाब से ऐप की भाषा {language} सेट कर दी गई है। '
        'बदलना चाहें तो सेटिंग्स से बदल सकते हैं।',
  },
  'fa': {
    'languageAutoSetTitle': 'زبان تنظیم شد',
    'languageAutoSetBody':
        'زبان برنامه بر اساس کشور شما {language} تنظیم شد. '
        'اگر می‌خواهید آن را تغییر دهید، از تنظیمات تغییر دهید.',
  },
  'ps': {
    'languageAutoSetTitle': 'ژبه وټاکل شوه',
    'languageAutoSetBody':
        'د اپ ژبه ستاسو د هېواد له مخې {language} وټاکل شوه. '
        'که بدلول یې غواړئ، له تنظیماتو یې بدل کړئ.',
  },
  'sd': {
    'languageAutoSetTitle': 'ٻولي مقرر ٿي وئي',
    'languageAutoSetBody':
        'توهان جي ملڪ موجب ايپ جي ٻولي {language} مقرر ڪئي وئي آهي. '
        'بدلائڻ چاهيو ته سيٽنگن مان بدلايو.',
  },
  'ha': {
    'languageAutoSetTitle': 'An saita harshe',
    'languageAutoSetBody':
        'An saita harshen manhaja zuwa {language} bisa ga ƙasarku. '
        'Idan kuna son canzawa, ku je Saituna.',
  },
  'sw': {
    'languageAutoSetTitle': 'Lugha imewekwa',
    'languageAutoSetBody':
        'Lugha ya programu imewekwa kuwa {language} kulingana na nchi '
        'yako. Ukitaka kuibadilisha, nenda kwenye Mipangilio.',
  },
  'de': {
    'languageAutoSetTitle': 'Sprache eingestellt',
    'languageAutoSetBody':
        'Die App-Sprache wurde nach Ihrem Land auf {language} '
        'eingestellt. Ändern können Sie sie in den Einstellungen.',
  },
  'ru': {
    'languageAutoSetTitle': 'Язык установлен',
    'languageAutoSetBody':
        'Язык приложения установлен: {language} — по вашей стране. '
        'Изменить его можно в настройках.',
  },
};

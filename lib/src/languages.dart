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

import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';

import 'design.dart';
import 'ramadan_page.dart' show Translate;
import 'store.dart';

/// Premium — sirf aik cheez (Ali ka faisla 2026-12-25):
/// naam ke sath jagane wala alarm.
///
/// Premium lene wala apna naam likhta hai (masalan "Ali"). Fajr ke
/// waqt (Ramadan mein Sehri alarm par bhi) alarm khulne par phone
/// ki apni awaz (TTS, internet nahi chahiye) naam le kar bolti hai:
/// "Wake up Ali, wake up Ali, utho Fajr ka time ho gaya" — jab tak
/// "Main uth gaya" na dabaye. Us ke 5 minute baad reminder aata
/// hai: "Uth gaye ho ya nahi?" (zyada se zyada 2 martaba).
///
/// Sachai wali had, app mein saaf likhi hai: awaz tab bolti hai jab
/// alarm notification tap kar ke app khule; phone band, silent ya
/// battery restriction par Android ki had hai — guarantee nahi.
/// Aam azan alarm aur aam "Main uth gaya" repeat alarm free hain.

/// Naam saaf karo: extra spaces hatao, lambai had mein rakho.
String cleanPremiumName(String raw) {
  final cleaned = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
  return cleaned.length > 30 ? cleaned.substring(0, 30).trim() : cleaned;
}

/// Har core language ke jumlay. Ali ki hidayat: Turkey walay ko
/// Turkish jumla aur Turkish button mile, Pakistan walay ko
/// "Wake up Ali" / "Main uth gaya" — har mulk ki apni zuban.
/// Jis language ka jumla yahan nahi, wahan English fallback.
/// {name} ki jagah user ka naam waisa hi aata hai jaisa likha.
class WakePhrases {
  const WakePhrases({
    required this.fajr,
    required this.fajrNoName,
    required this.sehri,
    required this.sehriNoName,
    required this.check,
    required this.checkNoName,
    required this.awakeButton,
    required this.awakeYes,
    required this.notYet,
    required this.ttsLocale,
    required this.languageName,
  });
  final String fajr;
  final String fajrNoName;
  final String sehri;
  final String sehriNoName;
  final String check;
  final String checkNoName;
  final String awakeButton;
  final String awakeYes;
  final String notYet;
  final String ttsLocale;

  /// Language ka apna naam, premium screen ki choice ke liye.
  final String languageName;
}

const wakePhrasesByLang = <String, WakePhrases>{
  'en': WakePhrases(
    fajr: 'Wake up {name}, wake up {name}. It is time for Fajr, please wake up.',
    fajrNoName: 'Wake up, wake up. It is time for Fajr, please wake up.',
    sehri: 'Wake up {name}, wake up {name}. It is time for Sehri, please wake up.',
    sehriNoName: 'Wake up, wake up. It is time for Sehri, please wake up.',
    check: '{name}, are you awake?',
    checkNoName: 'Are you awake?',
    awakeButton: 'I am awake',
    awakeYes: 'Yes, I am awake',
    notYet: 'Not yet',
    ttsLocale: 'en-US',
    languageName: 'English',
  ),
  'ur': WakePhrases(
    fajr: 'Utho {name}, utho {name}. Fajr ka time ho gaya hai, uth jao.',
    fajrNoName: 'Utho, utho. Fajr ka time ho gaya hai, uth jao.',
    sehri: 'Utho {name}, utho {name}. Sehri ka time ho gaya hai, uth jao.',
    sehriNoName: 'Utho, utho. Sehri ka time ho gaya hai, uth jao.',
    check: '{name}, uth gaye ho ya nahi?',
    checkNoName: 'Uth gaye ho ya nahi?',
    awakeButton: 'Main uth gaya',
    awakeYes: 'Han, uth gaya hun',
    notYet: 'Abhi nahi',
    ttsLocale: 'ur-PK',
    languageName: 'Urdu',
  ),
  'ar': WakePhrases(
    fajr: 'استيقظ يا {name}، استيقظ يا {name}. حان وقت صلاة الفجر، استيقظ.',
    fajrNoName: 'استيقظ، استيقظ. حان وقت صلاة الفجر، استيقظ.',
    sehri: 'استيقظ يا {name}، استيقظ يا {name}. حان وقت السحور، استيقظ.',
    sehriNoName: 'استيقظ، استيقظ. حان وقت السحور، استيقظ.',
    check: '{name}، هل استيقظت؟',
    checkNoName: 'هل استيقظت؟',
    awakeButton: 'استيقظت',
    awakeYes: 'نعم، استيقظت',
    notYet: 'ليس بعد',
    ttsLocale: 'ar-SA',
    languageName: 'العربية',
  ),
  'bn': WakePhrases(
    fajr: 'ওঠো {name}, ওঠো {name}। ফজরের নামাজের সময় হয়েছে, ওঠো।',
    fajrNoName: 'ওঠো, ওঠো। ফজরের নামাজের সময় হয়েছে, ওঠো।',
    sehri: 'ওঠো {name}, ওঠো {name}। সেহরির সময় হয়েছে, ওঠো।',
    sehriNoName: 'ওঠো, ওঠো। সেহরির সময় হয়েছে, ওঠো।',
    check: '{name}, তুমি কি উঠেছ?',
    checkNoName: 'তুমি কি উঠেছ?',
    awakeButton: 'উঠেছি',
    awakeYes: 'হ্যাঁ, উঠেছি',
    notYet: 'এখনো না',
    ttsLocale: 'bn-BD',
    languageName: 'বাংলা',
  ),
  'tr': WakePhrases(
    fajr: 'Uyan {name}, uyan {name}. Sabah namazı vakti geldi, uyan.',
    fajrNoName: 'Uyan, uyan. Sabah namazı vakti geldi, uyan.',
    sehri: 'Uyan {name}, uyan {name}. Sahur vakti geldi, uyan.',
    sehriNoName: 'Uyan, uyan. Sahur vakti geldi, uyan.',
    check: '{name}, uyandın mı?',
    checkNoName: 'Uyandın mı?',
    awakeButton: 'Uyandım',
    awakeYes: 'Evet, uyandım',
    notYet: 'Henüz değil',
    ttsLocale: 'tr-TR',
    languageName: 'Türkçe',
  ),
  'id': WakePhrases(
    fajr: 'Bangun {name}, bangun {name}. Sudah waktu salat Subuh, bangun.',
    fajrNoName: 'Bangun, bangun. Sudah waktu salat Subuh, bangun.',
    sehri: 'Bangun {name}, bangun {name}. Sudah waktu sahur, bangun.',
    sehriNoName: 'Bangun, bangun. Sudah waktu sahur, bangun.',
    check: '{name}, sudah bangun?',
    checkNoName: 'Sudah bangun?',
    awakeButton: 'Saya sudah bangun',
    awakeYes: 'Ya, saya sudah bangun',
    notYet: 'Belum',
    ttsLocale: 'id-ID',
    languageName: 'Bahasa Indonesia',
  ),
  'ms': WakePhrases(
    fajr: 'Bangun {name}, bangun {name}. Sudah masuk waktu solat Subuh, bangun.',
    fajrNoName: 'Bangun, bangun. Sudah masuk waktu solat Subuh, bangun.',
    sehri: 'Bangun {name}, bangun {name}. Sudah masuk waktu sahur, bangun.',
    sehriNoName: 'Bangun, bangun. Sudah masuk waktu sahur, bangun.',
    check: '{name}, sudah bangun?',
    checkNoName: 'Sudah bangun?',
    awakeButton: 'Saya sudah bangun',
    awakeYes: 'Ya, saya sudah bangun',
    notYet: 'Belum lagi',
    ttsLocale: 'ms-MY',
    languageName: 'Bahasa Melayu',
  ),
  'fr': WakePhrases(
    fajr: "Réveille-toi {name}, réveille-toi {name}. C'est l'heure de la prière du Fajr, réveille-toi.",
    fajrNoName: "Réveille-toi, réveille-toi. C'est l'heure de la prière du Fajr, réveille-toi.",
    sehri: "Réveille-toi {name}, réveille-toi {name}. C'est l'heure du suhoor, réveille-toi.",
    sehriNoName: "Réveille-toi, réveille-toi. C'est l'heure du suhoor, réveille-toi.",
    check: '{name}, tu es réveillé ?',
    checkNoName: 'Tu es réveillé ?',
    awakeButton: 'Je suis réveillé',
    awakeYes: 'Oui, je suis réveillé',
    notYet: 'Pas encore',
    ttsLocale: 'fr-FR',
    languageName: 'Français',
  ),
  'es': WakePhrases(
    fajr: 'Despierta {name}, despierta {name}. Es hora de la oración del Fajr, despierta.',
    fajrNoName: 'Despierta, despierta. Es hora de la oración del Fajr, despierta.',
    sehri: 'Despierta {name}, despierta {name}. Es hora del suhoor, despierta.',
    sehriNoName: 'Despierta, despierta. Es hora del suhoor, despierta.',
    check: '{name}, ¿ya despertaste?',
    checkNoName: '¿Ya despertaste?',
    awakeButton: 'Ya desperté',
    awakeYes: 'Sí, ya desperté',
    notYet: 'Todavía no',
    ttsLocale: 'es-ES',
    languageName: 'Español',
  ),
  'hi': WakePhrases(
    fajr: 'उठो {name}, उठो {name}। फ़ज्र की नमाज़ का समय हो गया है, उठो।',
    fajrNoName: 'उठो, उठो। फ़ज्र की नमाज़ का समय हो गया है, उठो।',
    sehri: 'उठो {name}, उठो {name}। सेहरी का समय हो गया है, उठो।',
    sehriNoName: 'उठो, उठो। सेहरी का समय हो गया है, उठो।',
    check: '{name}, क्या तुम उठ गए?',
    checkNoName: 'क्या तुम उठ गए?',
    awakeButton: 'मैं उठ गया हूँ',
    awakeYes: 'हाँ, मैं उठ गया हूँ',
    notYet: 'अभी नहीं',
    ttsLocale: 'hi-IN',
    languageName: 'हिन्दी',
  ),
  'fa': WakePhrases(
    fajr: 'بیدار شو {name}، بیدار شو {name}. وقت نماز صبح شده است، بیدار شو.',
    fajrNoName: 'بیدار شو، بیدار شو. وقت نماز صبح شده است، بیدار شو.',
    sehri: 'بیدار شو {name}، بیدار شو {name}. وقت سحری شده است، بیدار شو.',
    sehriNoName: 'بیدار شو، بیدار شو. وقت سحری شده است، بیدار شو.',
    check: '{name}، بیدار شدی؟',
    checkNoName: 'بیدار شدی؟',
    awakeButton: 'بیدار شدم',
    awakeYes: 'بله، بیدار شدم',
    notYet: 'هنوز نه',
    ttsLocale: 'fa-IR',
    languageName: 'فارسی',
  ),
  'ps': WakePhrases(
    fajr: 'پاڅېږه {name}، پاڅېږه {name}. د سهار د لمانځه وخت شو، پاڅېږه.',
    fajrNoName: 'پاڅېږه، پاڅېږه. د سهار د لمانځه وخت شو، پاڅېږه.',
    sehri: 'پاڅېږه {name}، پاڅېږه {name}. د پېشلمي وخت شو، پاڅېږه.',
    sehriNoName: 'پاڅېږه، پاڅېږه. د پېشلمي وخت شو، پاڅېږه.',
    check: '{name}، پاڅېدلی یې؟',
    checkNoName: 'پاڅېدلی یې؟',
    awakeButton: 'پاڅېدلی یم',
    awakeYes: 'هو، پاڅېدلی یم',
    notYet: 'لا نه',
    ttsLocale: 'ps-AF',
    languageName: 'پښتو',
  ),
  'sd': WakePhrases(
    fajr: 'اٿ {name}، اٿ {name}. فجر جي نماز جو وقت ٿي ويو آهي، اٿ.',
    fajrNoName: 'اٿ، اٿ. فجر جي نماز جو وقت ٿي ويو آهي، اٿ.',
    sehri: 'اٿ {name}، اٿ {name}. سحري جو وقت ٿي ويو آهي، اٿ.',
    sehriNoName: 'اٿ، اٿ. سحري جو وقت ٿي ويو آهي، اٿ.',
    check: '{name}، اٿي ويو آهين؟',
    checkNoName: 'اٿي ويو آهين؟',
    awakeButton: 'اٿي ويو آهيان',
    awakeYes: 'ها، اٿي ويو آهيان',
    notYet: 'اڃا نه',
    ttsLocale: 'sd-PK',
    languageName: 'سنڌي',
  ),
  'ha': WakePhrases(
    fajr: 'Tashi {name}, tashi {name}. Lokacin sallar Asuba ya yi, tashi.',
    fajrNoName: 'Tashi, tashi. Lokacin sallar Asuba ya yi, tashi.',
    sehri: 'Tashi {name}, tashi {name}. Lokacin sahur ya yi, tashi.',
    sehriNoName: 'Tashi, tashi. Lokacin sahur ya yi, tashi.',
    check: '{name}, ka tashi?',
    checkNoName: 'Ka tashi?',
    awakeButton: 'Na tashi',
    awakeYes: 'Eh, na tashi',
    notYet: 'Ba tukuna ba',
    ttsLocale: 'ha-NG',
    languageName: 'Hausa',
  ),
  'sw': WakePhrases(
    fajr: 'Amka {name}, amka {name}. Ni wakati wa sala ya Alfajiri, amka.',
    fajrNoName: 'Amka, amka. Ni wakati wa sala ya Alfajiri, amka.',
    sehri: 'Amka {name}, amka {name}. Ni wakati wa daku, amka.',
    sehriNoName: 'Amka, amka. Ni wakati wa daku, amka.',
    check: '{name}, umeamka?',
    checkNoName: 'Umeamka?',
    awakeButton: 'Nimeamka',
    awakeYes: 'Ndiyo, nimeamka',
    notYet: 'Bado',
    ttsLocale: 'sw-KE',
    languageName: 'Kiswahili',
  ),
  'de': WakePhrases(
    fajr: 'Wach auf {name}, wach auf {name}. Es ist Zeit für das Fajr-Gebet, wach auf.',
    fajrNoName: 'Wach auf, wach auf. Es ist Zeit für das Fajr-Gebet, wach auf.',
    sehri: 'Wach auf {name}, wach auf {name}. Es ist Zeit für Suhoor, wach auf.',
    sehriNoName: 'Wach auf, wach auf. Es ist Zeit für Suhoor, wach auf.',
    check: '{name}, bist du wach?',
    checkNoName: 'Bist du wach?',
    awakeButton: 'Ich bin wach',
    awakeYes: 'Ja, ich bin wach',
    notYet: 'Noch nicht',
    ttsLocale: 'de-DE',
    languageName: 'Deutsch',
  ),
  'ru': WakePhrases(
    fajr: 'Просыпайся, {name}, просыпайся, {name}. Настало время намаза Фаджр, просыпайся.',
    fajrNoName: 'Просыпайся, просыпайся. Настало время намаза Фаджр, просыпайся.',
    sehri: 'Просыпайся, {name}, просыпайся, {name}. Настало время сухура, просыпайся.',
    sehriNoName: 'Просыпайся, просыпайся. Настало время сухура, просыпайся.',
    check: '{name}, ты проснулся?',
    checkNoName: 'Ты проснулся?',
    awakeButton: 'Я проснулся',
    awakeYes: 'Да, я проснулся',
    notYet: 'Ещё нет',
    ttsLocale: 'ru-RU',
    languageName: 'Русский',
  ),
};

/// Language ke jumlay; na mile to English fallback.
WakePhrases wakePhrasesFor(String lang) =>
    wakePhrasesByLang[lang] ?? wakePhrasesByLang['en']!;

/// Awaz jo jumla bole gi. [sehri] true ho to Sehri wala jumla,
/// warna Fajr wala. Naam khaali ho to baghair naam ke.
String wakeVoicePhrase({
  required String name,
  required String lang,
  bool sehri = false,
}) {
  final n = cleanPremiumName(name);
  final p = wakePhrasesFor(lang);
  final template = sehri
      ? (n.isEmpty ? p.sehriNoName : p.sehri)
      : (n.isEmpty ? p.fajrNoName : p.fajr);
  return template.replaceAll('{name}', n);
}

/// "Uth gaye ho ya nahi?" check reminder ka jumla, user ki zuban mein.
String awakeCheckPhrase({required String name, required String lang}) {
  final n = cleanPremiumName(name);
  final p = wakePhrasesFor(lang);
  return (n.isEmpty ? p.checkNoName : p.check).replaceAll('{name}', n);
}

/// "Main uth gaya" ke baad check reminders kab aayen ge:
/// pehla 5 minute baad, doosra 10 minute baad — phir ruk jata hai.
/// Confirm karne par dono cancel ho jate hain.
List<DateTime> awakeCheckTimes(DateTime awakeAt) => [
  awakeAt.add(const Duration(minutes: 5)),
  awakeAt.add(const Duration(minutes: 10)),
];

/// Phone ki apni text-to-speech awaz. Har user ka naam usi ke
/// phone par bolta hai, internet nahi chahiye. TTS na mile ya
/// fail ho jaye to khamoshi se wapas — app crash nahi hoti,
/// azan/alarm notification apni jagah bajti rehti hai.
class WakeVoice {
  WakeVoice({FlutterTts? tts}) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  bool _stopped = false;
  bool _speaking = false;

  bool get isSpeaking => _speaking;

  Future<bool> _prepare(String lang) async {
    try {
      // Har zuban ki awaz har phone par nahi hoti; na mile to
      // English awaz jumla parh degi — khamoshi se behtar hai.
      final locale = wakePhrasesFor(lang).ttsLocale;
      final available = await _tts.isLanguageAvailable(locale);
      await _tts.setLanguage(available == true ? locale : 'en-US');
      await _tts.setSpeechRate(0.45);
      await _tts.setVolume(1.0);
      await _tts.awaitSpeakCompletion(true);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Aik martaba bolo (test button ke liye). True = awaz chali.
  Future<bool> speakOnce(String phrase, String lang) async {
    _stopped = false;
    if (!await _prepare(lang)) return false;
    try {
      _speaking = true;
      final result = await _tts.speak(phrase);
      _speaking = false;
      return result == 1;
    } catch (_) {
      _speaking = false;
      return false;
    }
  }

  /// Jumla baar baar bolo jab tak [stop] na ho — zyada se zyada
  /// [maxRepeats] martaba, taake phone hamesha bolta na rahe.
  Future<void> speakLoop(
    String phrase,
    String lang, {
    int maxRepeats = 12,
  }) async {
    _stopped = false;
    if (!await _prepare(lang)) return;
    _speaking = true;
    try {
      for (var i = 0; i < maxRepeats && !_stopped; i++) {
        final result = await _tts.speak(phrase);
        if (result != 1) break;
        if (!_stopped) {
          await Future<void>.delayed(const Duration(milliseconds: 700));
        }
      }
    } catch (_) {
      // TTS fail: khamoshi, crash nahi.
    }
    _speaking = false;
  }

  Future<void> stop() async {
    _stopped = true;
    _speaking = false;
    try {
      await _tts.stop();
    } catch (_) {}
  }
}

/// Premium page — sirf naam walay alarm ke liye. Locked haalat
/// mein faida + qeemat + (test build mein) test-unlock; unlock ke
/// baad naam, awaz ki zuban, test button aur on/off.
class PremiumWakePage extends StatefulWidget {
  const PremiumWakePage({
    super.key,
    required this.store,
    required this.t,
    required this.onChanged,
    this.voice,
  });
  final AppStore store;
  final Translate t;
  final Future<void> Function() onChanged;

  /// Test ke liye nakli awaz; asal mein phone ki TTS.
  final WakeVoice? voice;

  @override
  State<PremiumWakePage> createState() => _PremiumWakePageState();
}

class _PremiumWakePageState extends State<PremiumWakePage> {
  late final TextEditingController _nameController;
  late final WakeVoice _voice;
  bool _testing = false;

  AppStore get store => widget.store;
  Translate get t => widget.t;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: store.premiumName);
    _voice = widget.voice ?? WakeVoice();
  }

  @override
  void dispose() {
    _nameController.dispose();
    unawaited(_voice.stop());
    super.dispose();
  }

  Future<void> _changed() async {
    await widget.onChanged();
    if (mounted) setState(() {});
  }

  Future<void> _saveName(String raw) async {
    store.premiumName = cleanPremiumName(raw);
    await _changed();
  }

  Future<void> _testVoice() async {
    await _saveName(_nameController.text);
    if (!mounted) return;
    setState(() => _testing = true);
    final ok = await _voice.speakOnce(
      wakeVoicePhrase(name: store.premiumName, lang: store.effectivePremiumVoiceLang),
      store.effectivePremiumVoiceLang,
    );
    if (!mounted) return;
    setState(() => _testing = false);
    if (!ok) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t('premiumVoiceFailed'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final unlocked = store.premiumUnlocked;
    return Scaffold(
      appBar: AppBar(title: Text(t('premiumTitle'))),
      body: SkyBackground(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Center(child: IconBadge(Icons.record_voice_over, size: 92)),
            const SizedBox(height: 14),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(t('premiumHeadline'), style: HW.cardTitle),
                  const SizedBox(height: 8),
                  Text(t('premiumBody'), style: HW.bodyMuted),
                  const SizedBox(height: 10),
                  Text(t('premiumFreeNote'), style: HW.bodyMuted),
                  const SizedBox(height: 10),
                  Text(t('premiumLimitNote'), style: HW.bodyMuted),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (!unlocked) ...[
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lock_outline, color: HW.accent),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            t('premiumPrice'),
                            style: TextStyle(
                              color: HW.ink,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(t('premiumPaymentNote'), style: HW.bodyMuted),
                    if (kDebugMode) ...[
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: HW.primary,
                          foregroundColor: HW.onPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        icon: const Icon(Icons.lock_open_outlined),
                        label: Text(t('premiumTestUnlock')),
                        onPressed: () async {
                          store.premiumTestUnlock = true;
                          await _changed();
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ] else ...[
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: Icon(Icons.alarm, color: HW.primary),
                      title: Text(
                        t('premiumNameAlarm'),
                        style: TextStyle(
                          color: HW.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(t('premiumNameAlarmSub')),
                      value: store.premiumNameAlarmEnabled,
                      activeThumbColor: HW.primary,
                      activeTrackColor: HW.sehriDeep,
                      onChanged: (v) async {
                        store.premiumNameAlarmEnabled = v;
                        await _changed();
                      },
                    ),
                    const SizedBox(height: 10),
                    Text(
                      t('premiumYourName'),
                      style: TextStyle(
                        color: HW.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      maxLength: 30,
                      decoration: InputDecoration(
                        hintText: t('premiumNameHint'),
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (v) => store.premiumName = cleanPremiumName(v),
                      onSubmitted: _saveName,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      t('premiumVoiceLang'),
                      style: TextStyle(
                        color: HW.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(t('premiumVoiceLangNote'), style: HW.bodyMuted),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        // Default: app ki language (mulk ke hisaab se
                        // auto-set). Ya user khud koi zuban chune.
                        for (final (code, label) in [
                          ('app', t('premiumVoiceLangApp')),
                          for (final entry in wakePhrasesByLang.entries)
                            (entry.key, entry.value.languageName),
                        ])
                          ChoiceChip(
                            label: Text(label),
                            selected: store.premiumVoiceLang == code,
                            selectedColor: HW.primary,
                            backgroundColor: HW.surface,
                            side: BorderSide(color: HW.border),
                            labelStyle: TextStyle(
                              color: store.premiumVoiceLang == code
                                  ? HW.onPrimary
                                  : HW.ink,
                              fontWeight: FontWeight.w600,
                            ),
                            onSelected: (_) async {
                              store.premiumVoiceLang = code;
                              await _changed();
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: HW.primary,
                        foregroundColor: HW.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      icon: const Icon(Icons.volume_up_outlined),
                      label: Text(
                        _testing ? t('premiumTesting') : t('premiumTestVoice'),
                      ),
                      onPressed: _testing ? null : _testVoice,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      wakeVoicePhrase(
                        name: store.premiumName,
                        lang: store.effectivePremiumVoiceLang,
                      ),
                      style: HW.bodyMuted,
                      textAlign: TextAlign.center,
                    ),
                    if (kDebugMode) ...[
                      const SizedBox(height: 14),
                      TextButton(
                        onPressed: () async {
                          store.premiumTestUnlock = false;
                          await _voice.stop();
                          await _changed();
                        },
                        child: Text(t('premiumTestLock')),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Alarm khulne par ye screen aati hai: naam wali awaz baar baar
/// bolti hai jab tak "Main uth gaya" na dabaye. Dabanay par awaz
/// band, din mark, aur 5-minute check reminders lag jate hain
/// ([onAwake] ke zariye).
class WakeVoiceScreen extends StatefulWidget {
  const WakeVoiceScreen({
    super.key,
    required this.store,
    required this.t,
    required this.onAwake,
    this.sehri = false,
    this.voice,
  });
  final AppStore store;
  final Translate t;
  final Future<void> Function() onAwake;
  final bool sehri;
  final WakeVoice? voice;

  @override
  State<WakeVoiceScreen> createState() => _WakeVoiceScreenState();
}

class _WakeVoiceScreenState extends State<WakeVoiceScreen> {
  late final WakeVoice _voice;
  bool _done = false;

  AppStore get store => widget.store;
  Translate get t => widget.t;

  @override
  void initState() {
    super.initState();
    _voice = widget.voice ?? WakeVoice();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        _voice.speakLoop(
          wakeVoicePhrase(
            name: store.premiumName,
            lang: store.effectivePremiumVoiceLang,
            sehri: widget.sehri,
          ),
          store.effectivePremiumVoiceLang,
        ),
      );
    });
  }

  @override
  void dispose() {
    unawaited(_voice.stop());
    super.dispose();
  }

  Future<void> _awake() async {
    if (_done) return;
    _done = true;
    await _voice.stop();
    await widget.onAwake();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final name = cleanPremiumName(store.premiumName);
    return Scaffold(
      body: SkyBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: IconBadge(Icons.alarm, size: 110)),
                const SizedBox(height: 24),
                Text(
                  wakeVoicePhrase(
                    name: name,
                    lang: store.effectivePremiumVoiceLang,
                    sehri: widget.sehri,
                  ),
                  style: TextStyle(
                    color: HW.ink,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    height: 1.35,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  t('premiumCheckNote'),
                  style: HW.bodyMuted,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: HW.primary,
                    foregroundColor: HW.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  icon: const Icon(Icons.wb_sunny_outlined),
                  label: Text(wakePhrasesFor(store.effectivePremiumVoiceLang).awakeButton),
                  onPressed: _awake,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 5-minute check reminder tap karne par: "Uth gaye ho ya nahi?"
/// Confirm karne par baqi reminder cancel ([onConfirm]); "abhi
/// nahi" par screen band, doosra reminder apne waqt par aayega.
class AwakeCheckScreen extends StatelessWidget {
  const AwakeCheckScreen({
    super.key,
    required this.store,
    required this.t,
    required this.onConfirm,
  });
  final AppStore store;
  final Translate t;
  final Future<void> Function() onConfirm;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SkyBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(
                  child: IconBadge(Icons.wb_sunny_outlined, size: 110),
                ),
                const SizedBox(height: 24),
                Text(
                  awakeCheckPhrase(
                    name: store.premiumName,
                    lang: store.effectivePremiumVoiceLang,
                  ),
                  style: TextStyle(
                    color: HW.ink,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: HW.primary,
                    foregroundColor: HW.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  icon: const Icon(Icons.check),
                  label: Text(wakePhrasesFor(store.effectivePremiumVoiceLang).awakeYes),
                  onPressed: () async {
                    await onConfirm();
                    if (context.mounted) Navigator.of(context).pop();
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(wakePhrasesFor(store.effectivePremiumVoiceLang).notYet),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

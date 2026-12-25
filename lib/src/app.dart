import 'dart:async';
import 'dart:ui' as ui;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import 'cities.dart';
import 'design.dart';
import 'device.dart';
import 'languages.dart';
import 'wake_alarm_page.dart';
import 'notifications.dart';
import 'premium_wake.dart';
import 'ramadan_page.dart';
import 'prayer_logic.dart';
import 'qibla_tasbih.dart';
import 'quran_pages.dart';
import 'store.dart';

const _strings = <String, Map<String, String>>{
  'en': {
    'appName': 'HilalWake',
    'tagline': 'Quran, Azan & Ramadan',
    'home': 'Home',
    'quran': 'Quran',
    'settings': 'Settings',
    'nextPrayer': 'Next prayer',
    'sehriEnd': 'Sehri ends',
    'iftar': 'Iftar',
    'sehriWake': 'Sehri wake-up alarm',
    'ramadan': 'Ramadan mode is ON',
    'allowLocation': 'Allow location',
    'chooseCity': 'Choose my city manually',
    'welcome': 'Assalamu alaikum',
    'welcomeBody':
        'HilalWake needs your location (or your city) so prayer, Sehri and '
        'Iftar times are correct for your time zone, anywhere in the world. '
        'Location is used once, stored only on your phone, and never tracked '
        'or sent anywhere.',
    'notifBody':
        'We will also ask for notification permission so the Azan reminder '
        'can ring at each prayer time.',
    'locationFailed':
        'Location not available. Please make sure location (GPS) is turned '
        'on and permission is allowed — or choose your city manually.',
    'locating': 'Finding your location…',
    'locationFailedTitle': 'Location not found',
    'tryAgain': 'Try again',
    'close': 'Close',
    'searchCity': 'Search city or country',
    'searchSurah': 'Search surah (English / Urdu / Arabic)',
    'translation': 'Translation',
    'urdu': 'Urdu',
    'english': 'English',
    'both': 'Both',
    'none': 'Arabic only',
    'city': 'City / Location',
    'method': 'Calculation method',
    'madhab': 'Asr time (Madhab)',
    'hanafi': 'Hanafi',
    'shafi': 'Shafi',
    'language': 'Language / Zuban',
    'notifications': 'All notifications (master switch)',
    'ramadanMode': 'Ramadan mode',
    'auto': 'Auto (Hijri calendar)',
    'on': 'Always on',
    'off': 'Off',
    'attribution':
        'Mushaf pages: Quran.com API (api.quran.com), Madani mushaf layout. '
        'Quran text & translations: AlQuran Cloud (alquran.cloud). '
        'Azan recording: "Beautiful adhan" by Adam-synagda, CC0 public '
        'domain (Wikimedia Commons). Prayer times calculated on-device. '
        'Hijri date is tabular and may '
        'differ by one day from local moon sighting.',
    'retry': 'Retry',
    'loadError':
        'Could not load. Check internet and retry. Pages and surahs you '
        'have opened before work offline.',
    'ayahs': 'ayahs',
    'useGps': 'Use my GPS location',
    'continueReading': 'CONTINUE READING',
    'startReading': 'START READING',
    'resume': 'Resume',
    'juzzIndex': 'Juzz Index',
    'surahIndex': 'Surah Index',
    'gotoPage': 'Goto Page',
    'gotoPageHint': 'Page number (1–604)',
    'openPage': 'Open',
    'invalidPage': 'Please enter a page number between 1 and 604.',
    'bookmarks': 'Bookmarks',
    'noBookmarks':
        'No bookmarks yet. Long-press any ayah while reading to bookmark it.',
    'bookmarkAdded': 'bookmark added',
    'bookmarkRemoved': 'bookmark removed',
    'delete': 'Delete',
    'page': 'Page',
    'juzz': 'Juzz',
    'ayah': 'Ayah',
    'rukuMark': 'Ruku',
    'sajdahMark': 'Sajdah-e-Tilawat',
    'manzilMark': 'Manzil',
    'translationOff': 'Translation is off',
    'chooseTranslation': 'Translation language',
    'searchTranslation': 'Search language or translator',
    'showTranslation': 'Show translation',
    'hideTranslation': 'Hide translation',
    'openMushaf': 'Mushaf page',
    'readingOptions': 'Quran Reading Options',
    'darkMode': 'Dark Mode',
    'darkModeSub': 'Black page, white text',
    'screenBrightness': 'Screen Brightness',
    'screenBrightnessSub': 'Adjust brightness while reading',
    'lockOrientation': 'Lock Orientation',
    'lockOrientationSub': 'Keep the screen upright',
    'vibrationSwipe': 'Vibration',
    'vibrationSwipeSub': 'Vibrate on page swipe',
    'verticalScroll': 'Vertical Scroll',
    'verticalScrollSub': 'Pages scroll downwards instead of sideways',
    'autoScroll': 'Auto Scrolling',
    'autoScrollSub': 'Pages move on their own; touch to pause',
    'autoScrollSpeed': 'Speed',
    'fontSize': 'Text size',
    'fontSizeSub': 'Make surah view text bigger or smaller',
    'azanAlarms': 'Azan alarms',
    'azanMaster': 'Azan at prayer times',
    'azanMasterSub': 'Recorded azan rings at each prayer you switch on',
    'listenAzan': 'Listen to azan',
    'stopAzan': 'Stop azan',
    'azanNote':
        'The recorded azan is 2 min 34 s. At prayer time Android plays '
        'it as the alarm sound; some phones cut notification sounds '
        'short. Tap the bell on the home screen or switch below to '
        'turn any prayer off.',
    'alarmPermission': 'Alarm permission',
    'alarmPermissionSub':
        'Allow exact alarms so the azan rings exactly on time',
    'alarmPermissionGranted':
        'Permission granted — azan will ring exactly on time',
    'alarmPermissionMissing':
        'Permission not granted — tap to open settings, otherwise '
        'the azan may ring a few minutes late',
    'alarmPermissionNotGranted':
        'Permission is still not granted, so the azan may ring a '
        'few minutes late. Tap again to open settings.',
    'alarmPermissionFailed':
        'Settings could not be opened on this phone. Open phone '
        'Settings, then Apps, then HilalWake, then "Alarms & '
        'reminders", and allow it there.',
    'sehriWakeSetting': 'Sehri wake-up alarm',
    'sehriWakeSub': 'Rings before Sehri ends in Ramadan',
    'sehriWakeBefore': 'How early?',
    'minutesBefore': 'minutes before Sehri ends',
    'widgetTitle': 'Home screen widget',
    'widgetSub':
        'Live time, Hijri date, next prayer, Sehri & Iftar on your home screen',
    'widgetAdd': 'Add widget to home screen',
    'widgetSteps':
        'If the widget is not added automatically: long-press an empty '
        'place on your home screen, tap Widgets, find HilalWake and drag '
        'it onto the screen.',
    'ramadanTab': 'Ramadan',
    'sehriAlarmAt': 'Sehri alarm rings at',
    'customMinutes': 'Custom time',
    'iftarAzan': 'Iftar azan alarm',
    'ramadanDay': 'Ramadan day',
    'daysUntilRamadan': 'days until Ramadan',
    'moonSightingNote':
        'Estimate from the Hijri calendar; actual start depends on '
        'moon sighting.',
    'rozaTracker': 'Roza tracker',
    'rozaTrackerSub': 'Tap a day to mark the fast as kept.',
    'sehriDuaTitle': 'Sehri intention (niyyah)',
    'sehriDuaMeaning': 'I intend to keep tomorrow\'s fast of Ramadan.',
    'sehriDuaSource':
        'The niyyah is made in the heart — waking for Sehri to fast is '
        'itself the intention; no words must be said aloud. The Arabic '
        'words above are a formula worded by later scholars to express '
        'the intention, not a hadith of the Prophet ﷺ. Deeds are by '
        'intentions: Sahih al-Bukhari 1, Sahih Muslim 1907. Intend '
        'before Fajr: Sunan Abi Dawud 2454. Schools differ on timing: '
        'Hanafi allows it until before midday for a Ramadan fast, '
        'Maliki accepts one intention for the month, Shafi\'i and '
        'Hanbali ask for it each night before Fajr. Ja\'fari: resolving '
        'in the heart to fast for Allah is enough, by the time of Subh '
        '(Ayatollah Sistani, Islamic Laws, Rulings 1529–1531).',
    'iftarDuaTitle': 'Iftar duas by school (fiqh)',
    'iftarDuaIntro':
        'Honest note: the four Sunni schools share the same two '
        'narrations — there is no separate exclusive iftar dua for each '
        'school. Their fiqh books cite the wordings below, with small '
        'additions in some books. Ja\'fari sources have their own '
        'narrations. Pick your school; its wording is shown first.',
    'duaMadhabPick': 'Your school',
    'duaSharedTitle': 'Shared by all four Sunni schools',
    'duaDhahabaMeaning':
        'The thirst has gone, the veins are moistened, and the reward '
        'is confirmed, if Allah wills. (Said after the first sip/date.)',
    'duaDhahabaSource':
        'Sunan Abi Dawud 2357, from Ibn Umar. Graded hasan (al-Daraqutni, '
        'Ibn Hajar, al-Albani) — the strongest chain for iftar.',
    'duaLakaSumtuMeaning':
        'O Allah, for You I fasted, and with Your provision I broke '
        'my fast.',
    'duaLakaSumtuSource':
        'Sunan Abi Dawud 2358. Its chain is mursal (Mu\'adh ibn Zuhrah '
        'did not name the Companion), so al-Albani graded it weak '
        '(da\'if); its meaning is sound and many scholars allow it as '
        'a personal dua. A supporting chain in al-Tabarani is noted by '
        'Ibn Hajar al-Haytami.',
    'duaHanafi': 'Hanafi',
    'duaHanafiMeaning':
        'O Allah, for You I fasted, in You I believe, in You I trust, '
        'and with Your provision I broke my fast; forgive my past and '
        'future sins.',
    'duaHanafiSource':
        'Wording cited in Hanafi fiqh books: al-Fatawa al-Hindiyyah, '
        'Tabyin al-Haqaiq, Majma\' al-Anhar. The core is Abu Dawud '
        '2358 (mursal, weak chain — see above); the added phrases '
        '(in You I believe / I trust / forgive…) are not established '
        'as the Prophet\'s ﷺ words in one hadith, so read them as a '
        'dua, not as a quoted hadith.',
    'duaShafi': "Shafi'i",
    'duaShafiSource':
        'Imam al-Nawawi cites both shared duas for iftar in al-Adhkar '
        '(nos. 575–576): "Allahumma laka sumtu…" and "Dhahaba '
        'az-zama\'u…". Shafi\'i books generally keep to the short '
        'wording above.',
    'duaMaliki': 'Maliki',
    'duaMalikiMeaning':
        'O Allah, for You I fasted, and with Your provision I broke '
        'my fast; forgive my past and future sins. The thirst has '
        'gone, the veins are moistened, and the reward is confirmed, '
        'if Allah wills.',
    'duaMalikiSource':
        'Maliki fiqh books cite the two shared duas together, with '
        '"faghfir li ma qaddamtu wa ma akhkhartu" added. Sources and '
        'grading are the same as above: Abu Dawud 2357 (hasan) and '
        '2358 (mursal, weak chain, sound meaning).',
    'duaHanbali': 'Hanbali',
    'duaHanbaliMeaning':
        'O Allah, for You I fasted, and with Your provision I broke '
        'my fast. Glory and praise be to You; O Allah, accept it from '
        'us — You are the All-Hearing, the All-Knowing.',
    'duaHanbaliSource':
        'Wording cited in Hanbali fiqh books, joining the shared core '
        '(Abu Dawud 2358, mursal/weak chain) with "subhanaka wa '
        'bihamdika, Allahumma taqabbal minna innaka antas-sami\'ul '
        '\'alim". The addition is a sound dua; it is not established '
        'as one Prophetic hadith.',
    'duaJafari': "Ja'fari (Shia)",
    'duaJafari1Meaning':
        'O Allah, for You I fasted, with Your provision I broke my '
        'fast, and in You I trust.',
    'duaJafari2Meaning':
        'In Allah\'s name. O Allah, for You we fasted, and with Your '
        'provision we broke our fast; accept it from us — You are the '
        'All-Hearing, the All-Knowing. (Narrated as Imam Ali\'s '
        'عليه السلام words at iftar.)',
    'duaJafari3Meaning':
        'At the first morsel: In the name of Allah, the Most '
        'Merciful — O Most Forgiving, forgive me.',
    'duaJafari4Meaning':
        'O Allah, for You we fasted, and with Your provision we broke '
        'our fast, so accept it from us. The thirst has gone, the '
        'veins are moistened, and the reward remains.',
    'duaJafariSource':
        'Mafatih al-Jinan (Shaykh Abbas Qummi), Ramadan iftar duas; '
        'the last wording is in Tahdhib al-Ahkam, vol. 4, p. 264, '
        'narrated from Imam Ja\'far al-Sadiq عليه السلام from his '
        'fathers, from the Prophet ﷺ. Note: in Ja\'fari fiqh, iftar '
        'time begins when the redness in the eastern sky has passed '
        'overhead after sunset (precaution of Ayatollah Sistani) — '
        'follow your marja.',
    'sectionAlarms': 'Alarms & reminders',
    'sectionTrackers': 'Trackers',
    'sectionDuas': 'Sehri & Iftar duas',
    'sectionLocation': 'Location & prayer times',
    'sectionLanguage': 'Language & translation',
    'sectionMore': 'More',
    'loading': 'Loading…',
    'noResults': 'Nothing found. Try another search.',
    'languageNote':
        'Every language with a Quran translation is listed. Choosing '
        'one also sets the Quran translation to that language.',
    'coreUiNote': 'App + Quran translation in this language',
    'translationOnlyNote': 'Quran translation; app in English',
    'languageAutoSetTitle': 'Language set for your country',
    'languageAutoSetBody':
        'Language has been set to {language} based on your country. '
        'If you want to change it, you can do so from Settings.',
    'languageAutoSetTranslationNote':
        'Note: there is no Arabic translation edition (the Quran '
        'itself is in Arabic), so the translation is set to English. '
        'You can change it in Settings.',
    'wakeAlarm': '"I am awake" repeat alarm',
    'wakeAlarmSub':
        'One alarm is easy to sleep through. This alarm rings again '
        'after Fajr (in Ramadan, after the Sehri alarm) until you '
        'open HilalWake and tap "I am awake" — at most 3 times, '
        'then it stops. That is an Android limit, not a promise '
        'that it will wake everyone.',
    'wakeEvery': 'Repeat every',
    'wakeMinutes': 'minutes',
    'awakeButton': 'I am awake',
    'awakeDone': 'Marked awake today. Remaining repeats are off.',
    'wakeCardSub': 'Rings again until you tap "I am awake" — free',
    'premiumTitle': 'Premium — Wake up by your name',
    'premiumCardSub': 'The alarm calls your name: "Wake up Ali"',
    'premiumHeadline': 'An alarm that calls your name',
    'premiumBody':
        'Write your name once. At Fajr time (and at the Sehri alarm '
        'in Ramadan) the alarm speaks in your phone\'s own voice: '
        '"Wake up Ali, wake up Ali, it is time for Fajr" — again '
        'and again until you tap "I am awake". Five minutes later '
        'it checks once more: "Ali, are you awake?" No internet '
        'needed for the voice.',
    'premiumFreeNote':
        'Everything else stays free: azan at every prayer, the '
        'repeat alarm, complete Quran, duas, tasbih and Qibla. '
        'Premium is only this name voice and the 5-minute check.',
    'premiumLimitNote':
        'Honest limit: the voice speaks when you tap the alarm '
        'notification and the app opens. If the phone is off, on '
        'silent, or the battery saver stops the app, Android may '
        'delay it — no alarm can promise to wake everyone.',
    'premiumPrice': 'PKR 299/month in Pakistan · \$3.99/month abroad',
    'premiumPaymentNote':
        'Payment is not live yet. Premium will start with the '
        'Google Play launch — nothing to pay inside the app today.',
    'premiumTestUnlock': 'Unlock premium for testing (test version only)',
    'premiumTestLock': 'Lock premium again (test version only)',
    'premiumNameAlarm': 'Wake me by my name',
    'premiumNameAlarmSub':
        'Fajr and Sehri alarms speak your name until you tap '
        '"I am awake", then check again after 5 minutes.',
    'premiumYourName': 'Your name',
    'premiumNameHint': 'For example: Ali',
    'premiumVoiceLang': 'Voice language',
    'premiumVoiceLangApp': 'App language (your country)',
    'premiumVoiceLangNote':
        'By default the alarm speaks your app language — Turkish '
        'in Turkey, Arabic in Arab countries, and so on. Or pick '
        'a voice language yourself. If your phone has no voice '
        'for that language, an English voice will read it.',
    'premiumTestVoice': 'Hear the voice',
    'premiumTesting': 'Speaking…',
    'premiumVoiceFailed':
        'Voice could not play on this phone. The azan alarm will '
        'still ring as usual.',
    'premiumCheckNote':
        'Tap "I am awake" to stop the voice. HilalWake will check '
        'once more after 5 minutes.',
    'premiumAwakeYes': 'Yes, I am awake',
    'premiumAwakeNotYet': 'Not yet',
    'theme': 'App theme',
    'themeLight': 'Light',
    'themeDark': 'Dark',
    'themeSystem': 'Phone setting',
    'themeSub': 'Dark theme applies to the whole app, Quran pages included',
    'exactAlarmBanner': 'Allow this so the azan rings exactly on time',
    'exactAlarmBannerSub':
        'Without this permission Android may ring the azan a few '
        'minutes late.',
    'exactAlarmAllow': 'Allow',
    'batteryTitle': 'Keep azan safe from battery saver',
    'batterySub':
        'Some phones stop apps in the background to save battery, '
        'and the azan can be missed. Open battery settings and set '
        'HilalWake to "Unrestricted" / "Don\'t optimize".',
    'batteryOpen': 'Open battery settings',
    'batteryDone': 'Battery setting is already unrestricted. Azan is safe.',
    'batterySetting': 'Battery setting for azan',
    'batterySettingSub':
        'Set HilalWake to unrestricted so the battery saver never '
        'stops the azan',
    'welcomeStart': 'Get started',
    'welcomeFeaturesTitle': 'What HilalWake does for you',
    'featQuranTitle': 'Complete Quran Pak',
    'featQuranSub': 'All 604 mushaf pages with translation, works offline.',
    'featAzanTitle': 'Real azan at every prayer',
    'featAzanSub':
        'Recorded azan rings at Fajr, Dhuhr, Asr, Maghrib and Isha. '
        'Switch any prayer off with its bell.',
    'featRamadanTitle': 'Sehri & Iftar with alarms',
    'featRamadanSub':
        'Sehri wake-up alarm, Iftar azan, duas, roza tracker and '
        'hadith of the day.',
    'featWidgetTitle': 'Home screen widget',
    'featWidgetSub':
        'Live time, Hijri date, next prayer, Sehri and Iftar on '
        'your home screen.',
    'featQiblaTitle': 'Qibla compass & Tasbih',
    'featQiblaSub': 'Find the Qibla direction and count dhikr daily.',
    'hijriAdjustTitle': 'Fix Islamic date (moon sighting)',
    'hijriAdjustSub':
        'If the moon was sighted a day earlier or later in your '
        'area, shift the Hijri date here. Ramadan, alarms and the '
        'widget follow the same date.',
    'hijriAdjustSame': 'As calculated',
    'hijriAdjustDay': 'day',
    'hijriAdjustDays': 'days',
    'prayerAdjustTitle': 'Match prayer times with your mosque',
    'prayerAdjustSub':
        'Shift any prayer by a few minutes. The shown time, azan '
        'alarm, Sehri/Iftar and widget all use the shifted time.',
    'prayerAdjustReset': 'Reset all to zero',
    'sectionQiblaTasbih': 'Qibla & Tasbih',
    'qiblaTitle': 'Qibla direction',
    'qiblaSub': 'Compass arrow towards the Kaaba from your city',
    'tasbihTitle': 'Tasbih counter',
    'tasbihSub': '33 / 99 counter, saved for today',
    'azanOnOff': 'Azan on/off',
    'bookmarkHint':
        'Tip: long-press any ayah while reading to bookmark it. '
        'Bookmarks are in the list below.',
    'notificationsSub':
        'Master switch for every alarm and reminder. The Azan '
        'switch above only controls the azan sound at prayer times; '
        'this one stops everything, including Sehri and reminders.',
  },
  'ur': {
    'appName': 'HilalWake',
    'tagline': 'Quran, Azan aur Ramadan',
    'home': 'Home',
    'quran': 'Quran Pak',
    'settings': 'Settings',
    'nextPrayer': 'Agli namaz',
    'sehriEnd': 'Sehri khatam',
    'iftar': 'Iftar',
    'sehriWake': 'Sehri uthne ka alarm',
    'ramadan': 'Ramadan mode ON hai',
    'allowLocation': 'Location ki ijazat dein',
    'chooseCity': 'Apna sheher khud chunein',
    'welcome': 'Assalamu alaikum',
    'welcomeBody':
        'HilalWake ko aap ki location (ya sheher) chahiye taake namaz, Sehri '
        'aur Iftar ke waqt aap ke time zone ke mutabiq sahi hon, duniya ke '
        'kisi bhi mulk mein. Location sirf ek dafa li jati hai, sirf aap ke '
        'phone mein rehti hai, tracking bilkul nahi hoti.',
    'notifBody':
        'Notification ki ijazat bhi mangi jayegi taake har namaz par Azan '
        'reminder baj sake.',
    'locationFailed':
        'Location nahi mili. Baraye meharbani check karein ke phone ki '
        'location (GPS) on hai aur ijazat di hui hai — ya apna sheher '
        'khud chunein.',
    'locating': 'Aap ki location dhoondh rahe hain…',
    'locationFailedTitle': 'Location nahi mili',
    'tryAgain': 'Dobara koshish karein',
    'close': 'Band karein',
    'searchCity': 'Sheher ya mulk talash karein',
    'searchSurah': 'Surah talash karein (English / Urdu / Arabic)',
    'translation': 'Tarjuma',
    'urdu': 'Urdu',
    'english': 'English',
    'both': 'Dono',
    'none': 'Sirf Arabic',
    'city': 'Sheher / Location',
    'method': 'Hisab ka tareeqa (Method)',
    'madhab': 'Asr ka waqt (Madhab)',
    'hanafi': 'Hanafi',
    'shafi': 'Shafi',
    'language': 'Zuban / Language',
    'notifications': 'Tamam notifications (master switch)',
    'ramadanMode': 'Ramadan mode',
    'auto': 'Auto (Hijri calendar)',
    'on': 'Hamesha on',
    'off': 'Band',
    'attribution':
        'Mushaf pages: Quran.com API (api.quran.com), Madani mushaf layout. '
        'Quran ka text aur tarjumay: AlQuran Cloud (alquran.cloud). '
        'Azan recording: "Beautiful adhan" by Adam-synagda, CC0 public '
        'domain (Wikimedia Commons). Namaz ke waqt phone par hi '
        'calculate hote hain. Hijri tareekh '
        'hisabi hai, chand dekhne se ek din ka farq ho sakta hai.',
    'retry': 'Dobara koshish karein',
    'loadError':
        'Load nahi ho saka. Internet check kar ke dobara koshish karein. '
        'Jo page ya surah pehle khul chuki hai woh offline bhi chalegi.',
    'ayahs': 'ayaat',
    'useGps': 'Meri GPS location use karein',
    'continueReading': 'PARHNA JAARI RAKHEIN',
    'startReading': 'PARHNA SHURU KAREIN',
    'resume': 'Wahin se parhein',
    'juzzIndex': 'Juzz Index',
    'surahIndex': 'Surah Index',
    'gotoPage': 'Page par jayein',
    'gotoPageHint': 'Page number (1–604)',
    'openPage': 'Kholain',
    'invalidPage': 'Baraye meharbani 1 se 604 ke darmiyan page number likhein.',
    'bookmarks': 'Bookmarks',
    'noBookmarks':
        'Abhi koi bookmark nahi. Parhte hue kisi ayah ko dair tak dabayein '
        'to bookmark lag jayega.',
    'bookmarkAdded': 'bookmark lag gaya',
    'bookmarkRemoved': 'bookmark hat gaya',
    'delete': 'Delete karein',
    'page': 'Page',
    'juzz': 'Juzz',
    'ayah': 'Ayah',
    'rukuMark': 'Ruku',
    'sajdahMark': 'Sajdah-e-Tilawat',
    'manzilMark': 'Manzil',
    'translationOff': 'Tarjuma band hai',
    'chooseTranslation': 'Tarjumay ki zuban',
    'searchTranslation': 'Zuban ya mutarjim talash karein',
    'showTranslation': 'Tarjuma dikhayein',
    'hideTranslation': 'Tarjuma chhupayein',
    'openMushaf': 'Mushaf page',
    'readingOptions': 'Quran Parhne ke Options',
    'darkMode': 'Dark Mode',
    'darkModeSub': 'Kala page, safed text',
    'screenBrightness': 'Screen Brightness',
    'screenBrightnessSub': 'Parhte hue roshni kam zyada karein',
    'lockOrientation': 'Lock Orientation',
    'lockOrientationSub': 'Screen seedhi hi rahe',
    'vibrationSwipe': 'Vibration',
    'vibrationSwipeSub': 'Page badalne par vibration ho',
    'verticalScroll': 'Vertical Scroll',
    'verticalScrollSub': 'Pages side ki bajaye neeche ki taraf jayein',
    'autoScroll': 'Auto Scrolling',
    'autoScrollSub': 'Pages khud chalein; chhoone par ruk jayein',
    'autoScrollSpeed': 'Raftaar',
    'fontSize': 'Harf ka size',
    'fontSizeSub': 'Surah view ke harf baray/chhotay karein',
    'azanAlarms': 'Azan alarms',
    'azanMaster': 'Namaz ke waqt Azan',
    'azanMasterSub': 'Jo namaz on hai, us ke waqt asal Azan bajegi',
    'listenAzan': 'Azan suno',
    'stopAzan': 'Azan band karo',
    'azanNote':
        'Record ki hui Azan 2 minute 34 second ki hai. Namaz ke waqt '
        'Android usay alarm ki awaz ke tor par bajata hai; kuch phone '
        'notification ki awaz jald kaat dete hain. Home screen par bell '
        'ya neeche walay switch se koi bhi namaz band kar sakte hain.',
    'alarmPermission': 'Alarm ki ijazat',
    'alarmPermissionSub':
        'Exact alarm ki ijazat dein taake Azan bilkul waqt par baje',
    'alarmPermissionGranted':
        'Ijazat mil gayi hai — azan bilkul waqt par bajegi',
    'alarmPermissionMissing':
        'Ijazat nahi mili — tap karke setting kholein, warna azan '
        'chand minute dair se baj sakti hai',
    'alarmPermissionNotGranted':
        'Ijazat abhi bhi nahi mili, is liye azan chand minute dair '
        'se baj sakti hai. Dobara tap karke setting kholein.',
    'alarmPermissionFailed':
        'Is phone par setting khul nahi saki. Phone ki Settings '
        'mein ja kar Apps, phir HilalWake, phir "Alarms & '
        'reminders" khol kar wahan se ijazat dein.',
    'sehriWakeSetting': 'Sehri uthne ka alarm',
    'sehriWakeSub': 'Ramadan mein Sehri khatam honay se pehle bajta hai',
    'sehriWakeBefore': 'Kitni dair pehle?',
    'minutesBefore': 'minute pehle Sehri khatam honay se',
    'widgetTitle': 'Home screen widget',
    'widgetSub':
        'Live time, Hijri tareekh, agli namaz, Sehri aur Iftar home screen par',
    'widgetAdd': 'Widget home screen par lagao',
    'widgetSteps':
        'Agar widget khud na lage to: home screen ki khaali jagah ko dair '
        'tak dabayein, Widgets par tap karein, HilalWake dhoondh kar usay '
        'screen par kheench lein.',
    'ramadanTab': 'Ramadan',
    'sehriAlarmAt': 'Sehri alarm bajega',
    'customMinutes': 'Apna waqt',
    'iftarAzan': 'Iftar azan alarm',
    'ramadanDay': 'Ramadan ka roza',
    'daysUntilRamadan': 'din Ramadan mein baqi',
    'moonSightingNote':
        'Hijri calendar ka andaza hai; asal shuruaat chand dekhne par hai.',
    'rozaTracker': 'Roza tracker',
    'rozaTrackerSub': 'Din par tap karein, roza rakha hua mark ho jayega.',
    'sehriDuaTitle': 'Sehri ki niyyat',
    'sehriDuaMeaning': 'Main ne Ramadan ke kal ke rozay ki niyyat ki.',
    'sehriDuaSource':
        'Niyyat dil mein ki jati hai — Sehri ke liye uthna hi niyyat '
        'hai, zuban se kuch kehna zaroori nahi. Upar walay Arabic alfaaz '
        'baad ke ulama ke banaye hue hain taake niyyat alfaaz mein aa '
        'jaye; ye Nabi ﷺ ki hadith nahi hain. Aamaal ka daromadar '
        'niyyaton par hai: Sahih Bukhari 1, Sahih Muslim 1907. Fajr se '
        'pehle niyyat karein: Sunan Abi Dawud 2454. Waqt mein fiqh ka '
        'ikhtilaf hai: Hanafi ke nazdeek Ramadan ke rozay ki niyyat '
        'dopehar se pehle tak ho sakti hai, Maliki ke nazdeek mahine '
        'bhar ki ek niyyat kaafi hai, Shafi aur Hanbali ke nazdeek har '
        'raat Fajr se pehle niyyat chahiye. Ja\'fari: dil mein Allah ke '
        'liye rozay ka irada hi kaafi hai, Subh ke waqt tak (Ayatullah '
        'Sistani, Tawzih-ul-Masail, Masla 1529–1531).',
    'iftarDuaTitle': 'Iftar ki duayein fiqh ke hisaab se',
    'iftarDuaIntro':
        'Saaf baat: chaaron Sunni fiqh mein wahi do riwayatein '
        'mushtarak hain — har madhab ki alag makhsoos iftar dua sabit '
        'nahi. Un ki fiqh ki kitabon mein neeche walay alfaaz aate '
        'hain, kuch kitabon mein chhoti ziyadti ke sath. Ja\'fari '
        'kitabon mein apni riwayatein hain. Apna madhab chunein; usi '
        'ki dua sab se upar dikhegi.',
    'duaMadhabPick': 'Aap ka madhab',
    'duaSharedTitle': 'Chaaron Sunni fiqh mein mushtarak',
    'duaDhahabaMeaning':
        'Pyaas bujh gayi, ragein tar ho gayin, aur ajar pakka ho '
        'gaya, In Sha Allah. (Pehla ghoont/khajoor khanay ke baad '
        'parhein.)',
    'duaDhahabaSource':
        'Sunan Abi Dawud 2357, Hazrat Ibn Umar se riwayat. Darja: '
        'hasan (Daraqutni, Ibn Hajar, Albani) — iftar ki sab se '
        'mazboot sanad wali dua.',
    'duaLakaSumtuMeaning':
        'Aye Allah, main ne Tere liye roza rakha aur Tere rizq se '
        'iftar kiya.',
    'duaLakaSumtuSource':
        'Sunan Abi Dawud 2358. Is ki sanad mursal hai (Mu\'adh ibn '
        'Zuhrah ne Sahabi ka naam nahi liya), is liye Albani ne isay '
        'zaeef kaha; maani durust hain aur bohat se ulama isay dua ke '
        'tor par parhne ki ijazat dete hain. Tabarani ki ek aur sanad '
        'ka zikr Ibn Hajar Haytami ne kiya hai.',
    'duaHanafi': 'Hanafi',
    'duaHanafiMeaning':
        'Aye Allah, main ne Tere liye roza rakha, Tujh par iman laya, '
        'Tujh par bharosa kiya aur Tere rizq se iftar kiya; mere agle '
        'pichle gunah maaf farma.',
    'duaHanafiSource':
        'Ye alfaaz Hanafi fiqh ki kitabon mein aate hain: Fatawa '
        'Hindiyyah (Alamgiri), Tabyin-ul-Haqaiq, Majma-ul-Anhar. Asal '
        'hissa Abu Dawud 2358 hai (mursal, sanad zaeef — upar dekhein); '
        'ziyada alfaaz (Tujh par iman laya / bharosa kiya / maaf '
        'farma) ek hadith mein Nabi ﷺ ke alfaaz ke tor par sabit '
        'nahi, is liye inhein dua samajh kar parhein, hadith keh kar '
        'nahi.',
    'duaShafi': 'Shafi',
    'duaShafiSource':
        'Imam Nawawi ne Al-Adhkar (number 575–576) mein iftar ke liye '
        'dono mushtarak duayein likhi hain: "Allahumma laka sumtu…" '
        'aur "Dhahaba az-zama\'u…". Shafi kitabon mein aam tor par '
        'upar wala mukhtasar alfaaz hi rehta hai.',
    'duaMaliki': 'Maliki',
    'duaMalikiMeaning':
        'Aye Allah, main ne Tere liye roza rakha aur Tere rizq se '
        'iftar kiya; mere agle pichle gunah maaf farma. Pyaas bujh '
        'gayi, ragein tar ho gayin, aur ajar pakka ho gaya, In Sha '
        'Allah.',
    'duaMalikiSource':
        'Maliki fiqh ki kitabon mein dono mushtarak duayein mila kar '
        'aati hain, "faghfir li ma qaddamtu wa ma akhkhartu" ki '
        'ziyadti ke sath. Hawale aur darja wahi hain jo upar hain: '
        'Abu Dawud 2357 (hasan) aur 2358 (mursal, sanad zaeef, maani '
        'durust).',
    'duaHanbali': 'Hanbali',
    'duaHanbaliMeaning':
        'Aye Allah, main ne Tere liye roza rakha aur Tere rizq se '
        'iftar kiya. Tu paak hai aur Teri hi tareef hai; aye Allah, '
        'hamari taraf se qubool farma — Tu hi sunnay wala, jaannay '
        'wala hai.',
    'duaHanbaliSource':
        'Ye alfaaz Hanbali fiqh ki kitabon mein aate hain: mushtarak '
        'asal (Abu Dawud 2358, mursal/zaeef sanad) ke sath "subhanaka '
        'wa bihamdika, Allahumma taqabbal minna innaka antas-sami\'ul '
        '\'alim" mila hua hai. Ziyadti durust dua hai; ek hi hadith '
        'ke tor par sabit nahi.',
    'duaJafari': "Ja'fari (Shia)",
    'duaJafari1Meaning':
        'Aye Allah, main ne Tere liye roza rakha, Tere rizq se iftar '
        'kiya aur Tujh par bharosa kiya.',
    'duaJafari2Meaning':
        'Allah ke naam se. Aye Allah, hum ne Tere liye roza rakha aur '
        'Tere rizq se iftar kiya; hamari taraf se qubool farma — Tu '
        'hi sunnay wala, jaannay wala hai. (Ye Hazrat Ali عليه السلام '
        'ke iftar ke alfaaz riwayat hue hain.)',
    'duaJafari3Meaning':
        'Pehla luqma khanay par: Allah ke naam se, jo bara meharban, '
        'nihayat reham wala hai — aye sab se zyada maaf karne walay, '
        'mujhe maaf farma.',
    'duaJafari4Meaning':
        'Aye Allah, hum ne Tere liye roza rakha aur Tere rizq se '
        'iftar kiya, hamari taraf se qubool farma. Pyaas bujh gayi, '
        'ragein tar ho gayin, aur ajar baqi reh gaya.',
    'duaJafariSource':
        'Mafatih-ul-Jinan (Sheikh Abbas Qummi), Ramadan ki iftar '
        'duayein; aakhri alfaaz Tahdhib-ul-Ahkam, jild 4, safha 264 '
        'mein Imam Ja\'far Sadiq عليه السلام se, un ke aaba se, Nabi '
        'ﷺ se riwayat hain. Note: Ja\'fari fiqh mein iftar ka waqt '
        'ghuroob ke baad mashriqi surkhi sar se guzar janay par shuru '
        'hota hai (Ayatullah Sistani ki ehtiyat) — apne marja ki '
        'taqleed karein.',
    'sectionAlarms': 'Alarms aur reminders',
    'sectionTrackers': 'Trackers',
    'sectionDuas': 'Sehri aur Iftar ki duayein',
    'sectionLocation': 'Location aur namaz ke waqt',
    'sectionLanguage': 'Zuban aur tarjuma',
    'sectionMore': 'Mazeed',
    'loading': 'Load ho raha hai…',
    'noResults': 'Kuch nahi mila. Doosri talash kar ke dekhein.',
    'languageNote':
        'Jin zubanon mein Quran ka tarjuma hai woh sab yahan hain. '
        'Zuban chunne se Quran ka tarjuma bhi usi zuban mein ho jayega.',
    'coreUiNote': 'App aur Quran tarjuma isi zuban mein',
    'translationOnlyNote': 'Quran tarjuma isi zuban mein; app English mein',
    'languageAutoSetTitle': 'Zuban set kar di hai',
    'languageAutoSetBody':
        'Language tumhare mulk ke hisaab se {language} set kar di hai, '
        'badalna chaho to Settings se badal lo.',
    'languageAutoSetTranslationNote':
        'Note: Arabic tarjumay ki edition nahi hai (Quran khud Arabic '
        'mein hai), is liye tarjuma English set kiya hai. Settings se '
        'badal sakte hain.',
    'wakeAlarm': '"Main uth gaya" repeat alarm',
    'wakeAlarmSub':
        'Aik alarm par neend aa jati hai. Ye alarm Fajr ke baad '
        '(Ramadan mein Sehri alarm ke baad) dobara bajta rahega jab '
        'tak HilalWake khol kar "Main uth gaya" na dabao — zyada se '
        'zyada 3 martaba, phir band. Ye Android ki had hai, ye '
        'guarantee nahi ke har koi lazmi uth jaye ga.',
    'wakeEvery': 'Har kitni dair baad',
    'wakeMinutes': 'minute',
    'awakeButton': 'Main uth gaya',
    'awakeDone': 'Aaj uthna mark ho gaya. Baqi repeat band hain.',
    'wakeCardSub': 'Dobara bajta rahega jab tak "Main uth gaya" na dabao — free',
    'premiumTitle': 'Premium — Naam le kar jagane wala alarm',
    'premiumCardSub': 'Alarm tumhara naam le ga: "Wake up Ali"',
    'premiumHeadline': 'Alarm jo tumhara naam le kar jagaye',
    'premiumBody':
        'Apna naam aik martaba likh do. Fajr ke waqt (Ramadan mein '
        'Sehri alarm par bhi) alarm phone ki apni awaz mein bole '
        'ga: "Wake up Ali, wake up Ali, utho Fajr ka time ho gaya" '
        '— baar baar, jab tak "Main uth gaya" na dabao. Us ke 5 '
        'minute baad phir pooche ga: "Ali, uth gaye ho ya nahi?" '
        'Awaz ke liye internet nahi chahiye.',
    'premiumFreeNote':
        'Baqi sab free rahe ga: har namaz ki azan, repeat alarm, '
        'poora Quran, duayein, tasbeeh aur Qibla. Premium sirf ye '
        'naam wali awaz aur 5 minute wala check hai.',
    'premiumLimitNote':
        'Sachai wali had: awaz tab bole gi jab alarm notification '
        'tap kar ke app khule gi. Phone band, silent, ya battery '
        'saver app ko roke to Android dair kar sakta hai — koi '
        'alarm guarantee nahi de sakta ke har koi lazmi uth jaye ga.',
    'premiumPrice': 'Pakistan mein PKR 299/month · bahar \$3.99/month',
    'premiumPaymentNote':
        'Payment abhi live nahi hai. Premium Google Play launch ke '
        'sath shuru hoga — aaj app ke andar kuch pay nahi karna.',
    'premiumTestUnlock': 'Test ke liye premium unlock karo (sirf test version)',
    'premiumTestLock': 'Premium dobara lock karo (sirf test version)',
    'premiumNameAlarm': 'Naam le kar jagao',
    'premiumNameAlarmSub':
        'Fajr aur Sehri alarm naam le kar bolen ge jab tak "Main '
        'uth gaya" na dabao, phir 5 minute baad check bhi hoga.',
    'premiumYourName': 'Tumhara naam',
    'premiumNameHint': 'Masalan: Ali',
    'premiumVoiceLang': 'Awaz ki zuban',
    'premiumVoiceLangApp': 'App ki zuban (tumhara mulk)',
    'premiumVoiceLangNote':
        'Default mein alarm app ki zuban bole ga — Turkey mein '
        'Turkish, Arab mulkon mein Arabic, isi tarah har mulk ki '
        'apni zuban. Ya khud koi zuban chun lo. Agar phone mein '
        'us zuban ki awaz na ho to English awaz parh de gi.',
    'premiumTestVoice': 'Awaz suno',
    'premiumTesting': 'Bol raha hai…',
    'premiumVoiceFailed':
        'Is phone par awaz nahi chal saki. Azan alarm apne waqt '
        'par waisay hi baje ga.',
    'premiumCheckNote':
        '"Main uth gaya" dabao to awaz band ho jaye gi. HilalWake '
        '5 minute baad aik martaba phir pooche ga.',
    'premiumAwakeYes': 'Han, uth gaya hun',
    'premiumAwakeNotYet': 'Abhi nahi',
    'theme': 'App ka theme',
    'themeLight': 'Light (roshan)',
    'themeDark': 'Dark (andhera)',
    'themeSystem': 'Phone ke mutabiq',
    'themeSub': 'Dark theme poori app par lagega, Quran ke safhay bhi',
    'exactAlarmBanner': 'Azan waqt par bajane ke liye ye ijazat dein',
    'exactAlarmBannerSub':
        'Is ijazat ke baghair Android azan chand minute dair se '
        'baja sakta hai.',
    'exactAlarmAllow': 'Ijazat dein',
    'batteryTitle': 'Azan ko battery saver se mehfooz rakhein',
    'batterySub':
        'Kuch phone battery bachane ke liye app ko peeche band kar '
        'dete hain, aur azan miss ho sakti hai. Battery setting '
        'khol kar HilalWake ko "Unrestricted" / "Don\'t optimize" '
        'par kar dein.',
    'batteryOpen': 'Battery setting kholein',
    'batteryDone':
        'Battery setting pehle se unrestricted hai. Azan mehfooz hai.',
    'batterySetting': 'Azan ke liye battery setting',
    'batterySettingSub':
        'HilalWake ko unrestricted kar dein taake battery saver '
        'azan kabhi na roke',
    'welcomeStart': 'Shuru karein',
    'welcomeFeaturesTitle': 'HilalWake aap ke liye kya karta hai',
    'featQuranTitle': 'Mukammal Quran Pak',
    'featQuranSub':
        '604 mushaf pages tarjumay ke sath, baghair internet ke bhi.',
    'featAzanTitle': 'Har namaz par asal azan',
    'featAzanSub':
        'Fajr, Dhuhr, Asr, Maghrib aur Isha par record ki hui azan '
        'bajti hai. Kisi namaz ki azan bell se band kar sakte hain.',
    'featRamadanTitle': 'Sehri aur Iftar alarms ke sath',
    'featRamadanSub':
        'Sehri uthne ka alarm, Iftar azan, duayein, roza tracker '
        'aur aaj ki hadith.',
    'featWidgetTitle': 'Home screen widget',
    'featWidgetSub':
        'Live time, Hijri tareekh, agli namaz, Sehri aur Iftar '
        'home screen par.',
    'featQiblaTitle': 'Qibla compass aur Tasbih',
    'featQiblaSub': 'Qibla ki simt maloom karein aur roz zikr ginein.',
    'hijriAdjustTitle': 'Islamic tareekh theek karein (chaand ke hisaab se)',
    'hijriAdjustSub':
        'Agar aap ke ilaqay mein chaand ek din pehle ya baad mein '
        'nazar aaya ho to Hijri tareekh yahan se theek karein. '
        'Ramadan, alarms aur widget sab isi tareekh par chalenge.',
    'hijriAdjustSame': 'Hisab wali tareekh',
    'hijriAdjustDay': 'din',
    'hijriAdjustDays': 'din',
    'prayerAdjustTitle': 'Namaz ke waqt masjid se milayein',
    'prayerAdjustSub':
        'Kisi bhi namaz ko chand minute aagay peechay karein. '
        'Dikhne wala waqt, azan alarm, Sehri/Iftar aur widget sab '
        'isi waqt par chalenge.',
    'prayerAdjustReset': 'Sab zero kar dein',
    'sectionQiblaTasbih': 'Qibla aur Tasbih',
    'qiblaTitle': 'Qibla ki simt',
    'qiblaSub': 'Aap ke sheher se Kaaba ki taraf compass ka teer',
    'tasbihTitle': 'Tasbih counter',
    'tasbihSub': '33 / 99 ginti, aaj ke liye save',
    'azanOnOff': 'Azan on/off',
    'bookmarkHint':
        'Hidayat: parhte hue kisi ayah ko dair tak dabayein to '
        'bookmark lag jayega. Bookmarks neeche wali list mein hain.',
    'notificationsSub':
        'Ye tamam alarms aur reminders ka master switch hai. Upar '
        'wala Azan switch sirf namaz ke waqt azan ki awaz ke liye '
        'hai; ye wala band karne se sab ruk jayega, Sehri alarm '
        'aur reminders bhi.',
  },
};

/// One-time location-based language auto-set + announcement dialog.
/// Does nothing when the user already chose a language themselves or
/// the auto-set already ran (see AppStore.applyAutoLanguage), so a
/// manual Settings choice is never overwritten. The dialog is shown
/// in the newly set language where strings exist (full English/Roman
/// Urdu, core-UI languages via autoSetStrings, English otherwise).
Future<void> maybeAutoSetLanguage({
  required BuildContext context,
  required AppStore store,
  required String Function(String) t,
  required AutoLanguageChoice choice,
}) async {
  final applied = store.applyAutoLanguage(
    code: choice.languageCode,
    edition: choice.translationEdition,
    editionName: choice.translationEditionName,
  );
  if (!applied) return;
  await store.save();
  if (!context.mounted) return;
  final body = t('languageAutoSetBody')
      .replaceAll('{language}', choice.languageName);
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: HW.deepTeal,
      icon: Icon(Icons.translate_outlined, color: HW.primary, size: 40),
      title: Text(t('languageAutoSetTitle'), style: TextStyle(color: HW.cream)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(body, style: TextStyle(color: HW.cream, height: 1.45)),
          if (!choice.translationMatchesUi) ...[
            const SizedBox(height: 10),
            Text(
              t('languageAutoSetTranslationNote'),
              style: TextStyle(color: HW.paleGold, height: 1.45),
            ),
          ],
        ],
      ),
      actions: [
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: HW.coral,
            foregroundColor: HW.onPrimary,
          ),
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

class HilalWakeApp extends StatefulWidget {
  const HilalWakeApp({
    super.key,
    required this.store,
    required this.notifications,
  });
  final AppStore store;
  final NotificationService notifications;

  @override
  State<HilalWakeApp> createState() => _HilalWakeAppState();
}

class _HilalWakeAppState extends State<HilalWakeApp>
    with WidgetsBindingObserver {
  int _tab = 0;
  bool _locating = false;

  /// Welcome flow for new users only: 0 = what the app does,
  /// 1 = city/location + permission with the reason. Existing
  /// (onboarded) users never see either step again.
  int _welcomeStep = 0;
  final _device = DeviceService();

  /// Alarm notification tap par awaz/check screen kholne ke liye.
  final _navigatorKey = GlobalKey<NavigatorState>();

  AppStore get store => widget.store;
  String t(String key) =>
      _strings[store.language]?[key] ??
      coreUiStrings[store.language]?[key] ??
      autoSetStrings[store.language]?[key] ??
      _strings['en']![key] ??
      key;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Tapping an azan/reminder notification tops up the 30-day alarm
    // horizon (and the home-screen widget) without a full restart.
    widget.notifications.onNotificationTap = (payload) {
      if (!store.onboarded) return;
      unawaited(_refreshAlarms(saveSettings: false));
      // Premium naam wala alarm: tap par awaz wali screen khule,
      // naam baar baar bole jab tak "Main uth gaya" na dabaye.
      // 5-minute check: confirm wali screen.
      if (payload == payloadWakeVoice ||
          payload == payloadWakeVoiceSehri ||
          payload == payloadAwakeCheck) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final nav = _navigatorKey.currentState;
          if (nav == null || !mounted) return;
          if (payload == payloadAwakeCheck) {
            unawaited(
              nav.push(
                MaterialPageRoute(
                  builder: (_) => AwakeCheckScreen(
                    store: store,
                    t: t,
                    onConfirm: () =>
                        widget.notifications.cancelAwakeChecks(store),
                  ),
                ),
              ),
            );
          } else if (store.premiumNameAlarmActive) {
            unawaited(
              nav.push(
                MaterialPageRoute(
                  builder: (_) => WakeVoiceScreen(
                    store: store,
                    t: t,
                    sehri: payload == payloadWakeVoiceSehri,
                    onAwake: _markAwakeWithCheck,
                  ),
                ),
              ),
            );
          }
        });
      }
    };
    if (store.onboarded) {
      // Keep alarms + home-screen widget fresh on every app open.
      // Deferred: UI renders first, alarm/widget refresh runs after.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Pehli screen ke baad, aur startup par settings save
        // nahi hoti (60 keys likhna hi susti thi).
        Future<void>.delayed(
          const Duration(milliseconds: 800),
          () => _refreshAlarms(saveSettings: false),
        );
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back in the foreground after a while: if the scheduled horizon
    // is running low (or was never set), re-schedule a fresh month.
    if (state == AppLifecycleState.resumed &&
        store.onboarded &&
        alarmScheduleNeedsRefresh(
          scheduledUntilMillis: store.alarmScheduledUntilMillis,
          now: DateTime.now(),
        )) {
      unawaited(_refreshAlarms(saveSettings: false));
    }
  }

  /// "Main uth gaya" (awaz wali screen se): aaj ka din mark karo
  /// taake repeat alarm band hon, aur premium 5-minute check
  /// reminders lagao ("Uth gaye ho ya nahi?").
  Future<void> _markAwakeWithCheck() async {
    final localNow = tz.TZDateTime.from(
      DateTime.now().toUtc(),
      tz.getLocation(store.city.timeZone),
    );
    store.awakeDateKey = dateKeyOf(
      DateTime(localNow.year, localNow.month, localNow.day),
    );
    await store.save();
    await widget.notifications.scheduleAwakeChecks(store);
    await _refreshAlarms();
  }

  Future<void> _refreshAlarms({bool saveSettings = true}) async {
    // Settings tabdeeli par save lazmi hai; startup/resume/tap par
    // kuch badla hi nahi hota, wahan 60 keys likhna khaali susti hai.
    if (saveSettings) await store.save();
    // Widget pehle, foran: sheher/waqt/tareekh badalte hi home
    // screen par naya data dikhe, 30 din ke alarm schedule honay ka
    // intezaar na karna pare.
    await _updateWidget();
    var scheduled = 0;
    try {
      scheduled = await widget.notifications.scheduleAll(store);
    } catch (_) {
      // Alarm scheduling fail ho jaye to bhi UI band na ho; agli
      // app open/resume par dobara koshish hogi.
    }
    // Kuch schedule hi nahi hua (fingerprint waisa hi tha) to
    // poori screen dobara banane ki bhi zaroorat nahi.
    if (mounted && scheduled > 0) setState(() {});
  }

  /// Push today's dates/times to the Android home-screen widget.
  Future<void> _updateWidget() async {
    final city = store.city;
    final now = DateTime.now().toUtc();
    final today = store.prayersForInstant(now);
    final next = store.nextPrayerFrom(now);
    final localNow = tz.TZDateTime.from(now, tz.getLocation(city.timeZone));
    final hijri = store.hijriDateFor(
      localNow.year,
      localNow.month,
      localNow.day,
    );
    final fmt = DateFormat.jm();
    final urdu = store.language == 'ur';
    // Widget par waqt + English date TextClock se live aate hain;
    // yahan sirf Hijri / namaz / Sehri / Iftar bhejte hain.
    // Label+value alag bhi, taake baray widget par chips saaf dikhen;
    // combined wali keys chhotay widget ke liye hain.
    await _device.updateHomeWidget({
      'hijri': hijri.label,
      'gregorian': DateFormat.yMMMMEEEEd().format(localNow),
      'nextPrayer':
          '${urdu ? 'Agli namaz' : 'Next'}: ${next.name} ${fmt.format(next.at)}',
      'nextLabel': urdu ? 'AGLI NAMAZ' : 'NEXT PRAYER',
      'nextValue': '${next.name}  ${fmt.format(next.at)}',
      'sehri':
          '${urdu ? 'Sehri khatam' : 'Sehri ends'} ${fmt.format(today.sehriEnd)}',
      'sehriLabel': urdu ? 'SEHRI KHATAM' : 'SEHRI ENDS',
      'sehriValue': fmt.format(today.sehriEnd),
      'iftar': 'Iftar ${fmt.format(today.iftar)}',
      'iftarLabel': 'IFTAR',
      'iftarValue': fmt.format(today.iftar),
      'city': city.label,
    });
  }

  /// Manual city path: opens the picker immediately (no permission
  /// requests blocking it). Notification permission is asked only after
  /// a city has been chosen.
  Future<void> _chooseCityManually(BuildContext context) async {
    final city = await Navigator.of(context).push<City>(
      MaterialPageRoute(
        builder: (_) => CityPickerPage(
          title: t('chooseCity'),
          searchHint: t('searchCity'),
          noResultsLabel: t('noResults'),
        ),
      ),
    );
    if (city == null) return;
    await widget.notifications.requestPermissions();
    if (!mounted || !context.mounted) return;
    // First city choice: set language from the city's country (once,
    // and only if the user has not picked a language themselves).
    await maybeAutoSetLanguage(
      context: context,
      store: store,
      t: t,
      choice: autoLanguageForCountry(city.country),
    );
    store
      ..cityId = city.id
      ..useGps = false
      ..method = city.defaultMethod
      ..onboarded = true;
    await _refreshAlarms();
  }

  /// GPS path: location first (with visible loading state), notification
  /// permission only after a fix is obtained. On failure a clear dialog
  /// offers retry or manual city selection — never silent nothing.
  Future<void> _allowLocation(BuildContext context) async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      final loc = await _device.requestLocation();
      if (!mounted || !context.mounted) return;
      if (loc == null) {
        setState(() => _locating = false);
        final action = await showDialog<String>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: HW.deepTeal,
            icon: Icon(Icons.location_off, color: HW.coral, size: 40),
            title: Text(
              t('locationFailedTitle'),
              style: TextStyle(color: HW.cream),
            ),
            content: Text(
              t('locationFailed'),
              style: TextStyle(color: HW.cream, height: 1.45),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop('close'),
                child: Text(t('close')),
              ),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop('retry'),
                child: Text(t('tryAgain')),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: HW.coral,
                  foregroundColor: HW.onPrimary,
                ),
                onPressed: () => Navigator.of(dialogContext).pop('manual'),
                child: Text(t('chooseCity')),
              ),
            ],
          ),
        );
        if (!mounted || !context.mounted) return;
        if (action == 'manual') {
          await _chooseCityManually(context);
        } else if (action == 'retry') {
          await _allowLocation(context);
        }
        return;
      }
      final zone = await _device.timeZoneId();
      // Location obtained — now ask for notification permission.
      await widget.notifications.requestPermissions();
      if (!mounted || !context.mounted) return;
      // First location share: guess the country from the nearest
      // built-in city (on-device, no internet) and set the language
      // from it — once, and only if not manually chosen already.
      await maybeAutoSetLanguage(
        context: context,
        store: store,
        t: t,
        choice: autoLanguageForCoordinates(loc.lat, loc.lng),
      );
      store
        ..gpsLat = loc.lat
        ..gpsLng = loc.lng
        ..gpsTimeZone = zone ?? 'Asia/Karachi'
        ..useGps = true
        ..onboarded = true;
      await _refreshAlarms();
    } finally {
      if (mounted && _locating) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Theme: Light (approved interface, default) / Dark / phone
    // ke mutabiq. HW palette build se pehle set hoti hai taake
    // har screen, dialog aur bottom nav aik hi theme mein ho.
    final systemDark =
        WidgetsBinding.instance.platformDispatcher.platformBrightness ==
        Brightness.dark;
    HW.dark = switch (store.themeModePref) {
      'dark' => true,
      'system' => systemDark,
      _ => false,
    };
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'HilalWake — Quran, Azan & Ramadan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: HW.dark ? Brightness.dark : Brightness.light,
        scaffoldBackgroundColor: HW.background,
        colorScheme: ColorScheme(
          brightness: HW.dark ? Brightness.dark : Brightness.light,
          primary: HW.primary,
          onPrimary: HW.onPrimary,
          secondary: HW.accent,
          onSecondary: HW.onPrimary,
          surface: HW.surface,
          onSurface: HW.ink,
          error: const Color(0xFFB3261E),
          onError: Colors.white,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: HW.background,
          foregroundColor: HW.ink,
          elevation: 0,
          scrolledUnderElevation: 0,
          titleTextStyle: TextStyle(
            color: HW.ink,
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: HW.primary,
            foregroundColor: HW.onPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(HW.radiusSmall),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: HW.primary,
            side: BorderSide(color: HW.primary),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(HW.radiusSmall),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        dividerColor: HW.border,
        chipTheme: ChipThemeData(
          backgroundColor: HW.surface,
          selectedColor: HW.primary,
          labelStyle: TextStyle(color: HW.ink, fontWeight: FontWeight.w600),
          side: BorderSide(color: HW.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        expansionTileTheme: ExpansionTileThemeData(
          iconColor: HW.primary,
          collapsedIconColor: HW.muted,
          textColor: HW.ink,
          collapsedTextColor: HW.ink,
        ),
        listTileTheme: ListTileThemeData(
          iconColor: HW.primary,
          textColor: HW.ink,
          minTileHeight: 56,
        ),
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
            TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
          },
        ),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.selected) ? HW.onPrimary : HW.muted,
          ),
          trackColor: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.selected) ? HW.primary : HW.border,
          ),
          trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
        ),
        sliderTheme: SliderThemeData(
          activeTrackColor: HW.primary,
          inactiveTrackColor: HW.primarySoft,
          thumbColor: HW.primary,
          overlayColor: Color(0x1F0B4F3A),
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: HW.primaryDark,
          contentTextStyle: const TextStyle(color: Colors.white, fontSize: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(HW.radiusSmall),
          ),
          behavior: SnackBarBehavior.floating,
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: HW.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(HW.radius),
          ),
          titleTextStyle: TextStyle(
            color: HW.ink,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
          contentTextStyle: TextStyle(color: HW.ink, height: 1.45),
        ),
        bottomSheetTheme: BottomSheetThemeData(
          backgroundColor: HW.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
        ),
        progressIndicatorTheme: ProgressIndicatorThemeData(color: HW.primary),
        segmentedButtonTheme: SegmentedButtonThemeData(
          style: SegmentedButton.styleFrom(
            foregroundColor: HW.ink,
            selectedForegroundColor: HW.onPrimary,
            selectedBackgroundColor: HW.primary,
            side: BorderSide(color: HW.border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(HW.radiusSmall),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: HW.surface,
          hintStyle: TextStyle(color: HW.muted),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(HW.radiusSmall),
            borderSide: BorderSide(color: HW.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(HW.radiusSmall),
            borderSide: BorderSide(color: HW.primary, width: 1.6),
          ),
        ),
      ),
      // Builder gives a context below MaterialApp so Navigator/dialogs
      // work from onboarding (the State context is above MaterialApp).
      home: Directionality(
        textDirection: isRtlUiLanguage(store.language)
            ? ui.TextDirection.rtl
            : ui.TextDirection.ltr,
        child: Builder(
          builder: (context) =>
              store.onboarded ? _shell() : _onboarding(context),
        ),
      ),
    );
  }

  Widget _gradient(Widget child) => SkyBackground(child: child);

  // ---------------- Onboarding / permission screen ----------------
  Widget _onboarding(BuildContext context) {
    final features = <(IconData, String, String)>[
      (Icons.menu_book_outlined, t('featQuranTitle'), t('featQuranSub')),
      (Icons.mosque_outlined, t('featAzanTitle'), t('featAzanSub')),
      (Icons.nightlight_round, t('featRamadanTitle'), t('featRamadanSub')),
      (Icons.widgets_outlined, t('featWidgetTitle'), t('featWidgetSub')),
      (Icons.explore_outlined, t('featQiblaTitle'), t('featQiblaSub')),
    ];
    return Scaffold(
      body: _gradient(
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: const Image(
                      image: AssetImage('assets/logo.png'),
                      width: 104,
                      height: 104,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  t('appName'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                    color: HW.cream,
                  ),
                ),
                Text(
                  t('tagline'),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: HW.muted),
                ),
                const SizedBox(height: 18),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'en', label: Text('English')),
                    ButtonSegment(value: 'ur', label: Text('Roman Urdu')),
                  ],
                  selected: {store.language == 'ur' ? 'ur' : 'en'},
                  onSelectionChanged: (s) async {
                    // Manual pick: marks languageManuallySet, so the
                    // location auto-set will not overwrite it.
                    store.language = s.first;
                    await store.save();
                    if (mounted) setState(() {});
                  },
                ),
                const SizedBox(height: 22),
                if (_welcomeStep == 0) ...[
                  // Step 1: pehle app ki khoobiyan, ijazat baad mein.
                  Text(
                    t('welcomeFeaturesTitle'),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: HW.ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GlassCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < features.length; i++) ...[
                          if (i > 0)
                            Divider(color: HW.border, height: 1, indent: 58),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                IconBadge(features[i].$1, size: 44),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        features[i].$2,
                                        style: TextStyle(
                                          color: HW.ink,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        features[i].$3,
                                        style: TextStyle(
                                          color: HW.muted,
                                          fontSize: 13.5,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: HW.primary,
                      foregroundColor: HW.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    icon: const Icon(Icons.arrow_forward),
                    label: Text(t('welcomeStart')),
                    onPressed: () => setState(() => _welcomeStep = 1),
                  ),
                ] else ...[
                  // Step 2: sheher/ijazat, wajah ke sath.
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          t('welcome'),
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: HW.cream,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          t('welcomeBody'),
                          style: TextStyle(color: HW.cream, height: 1.45),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          t('notifBody'),
                          style: TextStyle(color: HW.paleGold, height: 1.45),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: HW.coral,
                      foregroundColor: HW.onPrimary,
                      disabledBackgroundColor: HW.coral.withValues(alpha: 0.55),
                      disabledForegroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    icon: _locating
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.my_location_outlined),
                    label: Text(_locating ? t('locating') : t('allowLocation')),
                    onPressed: _locating ? null : () => _allowLocation(context),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: HW.primary,
                      side: BorderSide(color: HW.primary),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    icon: const Icon(Icons.location_city_outlined),
                    label: Text(t('chooseCity')),
                    onPressed: _locating
                        ? null
                        : () => _chooseCityManually(context),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: HW.muted),
                    icon: const Icon(Icons.arrow_back, size: 18),
                    label: Text(t('welcomeFeaturesTitle')),
                    onPressed: _locating
                        ? null
                        : () => setState(() => _welcomeStep = 0),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- Main shell ----------------
  Widget _shell() {
    final pages = [
      _HomePage(
        store: store,
        t: t,
        notifications: widget.notifications,
        onChanged: _refreshAlarms,
      ),
      QuranHomePage(store: store, t: t, onChanged: _refreshAlarms),
      RamadanPage(
        store: store,
        t: t,
        onChanged: _refreshAlarms,
        onAwake: () => widget.notifications.scheduleAwakeChecks(store),
      ),
      _SettingsPage(
        store: store,
        t: t,
        device: _device,
        notifications: widget.notifications,
        onChanged: _refreshAlarms,
      ),
    ];
    final destinations = <(IconData, IconData, String)>[
      (Icons.home_outlined, Icons.home, t('home')),
      (Icons.menu_book_outlined, Icons.menu_book, t('quran')),
      (Icons.nightlight_outlined, Icons.nightlight_round, t('ramadanTab')),
      (Icons.settings_outlined, Icons.settings, t('settings')),
    ];
    return Scaffold(
      body: _gradient(
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, animation) =>
              FadeTransition(opacity: animation, child: child),
          child: KeyedSubtree(key: ValueKey(_tab), child: pages[_tab]),
        ),
      ),
      // Saada professional bottom navigation: safed patti, upar patli
      // lakeer, selected tab sabz. Tartib wahi: Home, Quran Pak,
      // Ramadan, Settings.
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: HW.surface,
          border: Border(top: BorderSide(color: HW.border)),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              for (var i = 0; i < destinations.length; i++)
                Expanded(
                  child: _navItem(
                    icon: destinations[i].$1,
                    selectedIcon: destinations[i].$2,
                    label: destinations[i].$3,
                    selected: _tab == i,
                    onTap: () => setState(() => _tab = i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem({
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final color = selected ? HW.primary : HW.muted;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: HW.primary.withValues(alpha: 0.08),
        child: Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? HW.surfaceSoft : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Icon(
                  selected ? selectedIcon : icon,
                  size: 23,
                  color: color,
                ),
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Alarm permission" tap ka paighaam: har natijay par saaf jawab,
/// button kabhi mara hua na lage. [ExactAlarmRequestOutcome
/// .openedSettings] par paighaam resume par aata hai, yahan nahi.
String? exactAlarmOutcomeMessageKey(ExactAlarmRequestOutcome outcome) =>
    switch (outcome) {
      ExactAlarmRequestOutcome.alreadyGranted ||
      ExactAlarmRequestOutcome.granted => 'alarmPermissionGranted',
      ExactAlarmRequestOutcome.notGranted => 'alarmPermissionNotGranted',
      ExactAlarmRequestOutcome.failed => 'alarmPermissionFailed',
      ExactAlarmRequestOutcome.openedSettings => null,
    };

void showExactAlarmOutcome(
  BuildContext context,
  String Function(String) t,
  ExactAlarmRequestOutcome outcome,
) {
  final key = exactAlarmOutcomeMessageKey(outcome);
  if (key == null || !context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(t(key)), duration: const Duration(seconds: 5)),
    );
}

// ---------------- Home ----------------
class _HomePage extends StatefulWidget {
  const _HomePage({
    required this.store,
    required this.t,
    required this.notifications,
    required this.onChanged,
  });
  final AppStore store;
  final String Function(String) t;
  final NotificationService notifications;
  final Future<void> Function() onChanged;

  @override
  State<_HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<_HomePage> with WidgetsBindingObserver {
  Timer? _timer;
  AlarmPermissionStatus? _alarmStatus;

  /// True = battery optimization off (azan safe), false = on,
  /// null = abhi check nahi hua / maloom nahi.
  bool? _batteryUnrestricted;
  final _device = DeviceService();

  /// Native fallback se setting khuli thi; wapas aane par ijazat
  /// ka natija bata kar alarm dobara schedule karne hain.
  bool _exactRequestPending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() {});
    });
    _loadAlarmStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Wapas aaye hain (maslan exact-alarm ijazat de kar): banner ki
    // haalat dobara check karo, ijazat mil gayi ho to khud gayab.
    if (state == AppLifecycleState.resumed) _onResumed();
  }

  Future<void> _onResumed() async {
    await _loadAlarmStatus();
    if (!_exactRequestPending || !mounted) return;
    _exactRequestPending = false;
    final granted = _alarmStatus?.exactAlarmsAllowed ?? false;
    // Ijazat milte hi alarm exact waqt par dobara schedule karo.
    if (granted) await widget.onChanged();
    if (mounted) {
      showExactAlarmOutcome(
        context,
        widget.t,
        granted
            ? ExactAlarmRequestOutcome.granted
            : ExactAlarmRequestOutcome.notGranted,
      );
    }
  }

  Future<void> _loadAlarmStatus() async {
    try {
      final status = await widget.notifications.alarmPermissionStatus();
      if (mounted) setState(() => _alarmStatus = status);
    } catch (_) {
      // Permission haalat na mile to banner mat dikhao.
    }
    // Battery check alag se: is ka jawab ruk jaye to ijazat
    // banner/paighaam na ruke.
    unawaited(
      _device.isIgnoringBatteryOptimizations().then((battery) {
        if (mounted && battery != null) {
          setState(() => _batteryUnrestricted = battery);
        }
      }),
    );
  }

  bool get _showBatteryCard =>
      _batteryUnrestricted == false && !widget.store.batteryGuideDismissed;

  bool get _showExactAlarmBanner {
    final status = _alarmStatus;
    if (status == null) return false;
    return shouldShowExactAlarmBanner(
      status: status,
      dismissedAtMillis: widget.store.exactAlarmBannerDismissedAtMillis,
      now: DateTime.now(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final t = widget.t;
    final city = store.city;
    final now = DateTime.now().toUtc();
    final today = store.prayersForInstant(now);
    final next = store.nextPrayerFrom(now);
    final location = tz.getLocation(city.timeZone);
    final localNow = tz.TZDateTime.from(now, location);
    final hijri = store.hijriDateFor(
      localNow.year,
      localNow.month,
      localNow.day,
    );
    final ramadan = store.isRamadanOn(
      localNow.year,
      localNow.month,
      localNow.day,
    );
    final timeFmt = DateFormat.jm();
    String fmt(tz.TZDateTime d) => timeFmt.format(d);

    // Din ka guzra hissa arc ki progress ke liye.
    final arcStart = today.fajr.millisecondsSinceEpoch;
    final arcSpan = today.times['Isha']!.millisecondsSinceEpoch - arcStart;
    final arcProgress = arcSpan <= 0
        ? null
        : ((now.millisecondsSinceEpoch - arcStart) / arcSpan).clamp(0.0, 1.0);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          // Gehra sabz header: app, sheher, Hijri tareekh aur agli
          // namaz/countdown sab se numayan. Baqi screen saaf ivory.
          // Tartib wahi purani hai jo Ali ne approve ki thi.
          FadeSlideIn(
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
              decoration: BoxDecoration(
                color: HW.primaryDark,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: const Image(
                          image: AssetImage('assets/logo.png'),
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t('appName'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 23,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              // Sirf sheher ka naam; "Asia/Karachi"
                              // jaisi technical likhai nahi.
                              city.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.75),
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.nightlight_round,
                        color: Color(0xFFD9B45B),
                        size: 26,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.calendar_month_outlined,
                        color: Color(0xFFD9B45B),
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              store.language == 'ur'
                                  ? hijri.labelUrdu
                                  : hijri.label,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                height: 1.25,
                              ),
                            ),
                            Text(
                              DateFormat.yMMMMEEEEd().format(localNow),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.75),
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (ramadan)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            t('ramadan'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  CrescentArc(
                    onDark: true,
                    progress: arcProgress,
                    prayers: _arcPrayers(today, next, now, fmt),
                    centerTop: t('nextPrayer'),
                    centerTitle: next.name,
                    centerBottom:
                        '${fmt(next.at)}  •  '
                        '${formatCountdown(next.at.difference(now))}',
                  ),
                ],
              ),
            ),
          ),
          if (_showExactAlarmBanner) ...[
            const SizedBox(height: 14),
            _exactAlarmBanner(t),
          ],
          if (_showBatteryCard) ...[
            const SizedBox(height: 14),
            _batteryCard(t),
          ],
          const SizedBox(height: 14),
          FadeSlideIn(
            index: 3,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _fastingCard(
                    icon: Icons.nights_stay_outlined,
                    label: t('sehriEnd'),
                    time: fmt(today.sehriEnd),
                    active: now.isBefore(today.sehriEnd),
                    sub: ramadan && store.sehriWakeEnabled
                        ? '${t('sehriWake')}: ${fmt(today.sehriWakeAlarmAt(store.sehriWakeMinutes))}'
                        : null,
                    warm: false,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _fastingCard(
                    icon: Icons.wb_twilight,
                    label: t('iftar'),
                    time: fmt(today.iftar),
                    sub:
                        now.isBefore(today.iftar) &&
                            !now.isBefore(today.sehriEnd)
                        ? formatCountdown(today.iftar.difference(now))
                        : null,
                    warm: true,
                    active:
                        !now.isBefore(today.sehriEnd) &&
                        now.isBefore(today.iftar),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Qibla + Tasbih: wazeh entry, bottom nav wahi purani.
          FadeSlideIn(
            index: 4,
            child: Row(
              children: [
                Expanded(
                  child: _quickAction(
                    icon: Icons.explore_outlined,
                    title: t('qiblaTitle'),
                    sub: t('qiblaSub'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => QiblaPage(store: store),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _quickAction(
                    icon: Icons.fingerprint_outlined,
                    title: t('tasbihTitle'),
                    sub: t('tasbihSub'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            TasbihPage(store: store, onSave: store.save),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            index: 5,
            child: GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                children: [
                  for (final e in today.times.entries)
                    _prayerRow(
                      e.key,
                      fmt(e.value),
                      e.key == next.name,
                      e.value.isBefore(now),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(index: 6, child: _wakeCard(t)),
          if (!store.widgetInviteDismissed) ...[
            const SizedBox(height: 16),
            FadeSlideIn(
              index: 7,
              child: WidgetInviteCard(
                t: t,
                onChanged: widget.onChanged,
                onDismiss: () async {
                  store.widgetInviteDismissed = true;
                  await store.save();
                  if (mounted) setState(() {});
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// "Main uth gaya" wake alarm entry card (free feature).
  /// Approved home tartib ke aakhir mein hai, upar wala hissa
  /// bilkul nahi hilta.
  Widget _wakeCard(String Function(String) t) {
    return GlassCard(
      onTap: () async {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => WakeAlarmPage(
              store: widget.store,
              t: t,
              onChanged: widget.onChanged,
              onAwake: () =>
                  widget.notifications.scheduleAwakeChecks(widget.store),
            ),
          ),
        );
        if (mounted) setState(() {});
      },
      child: Row(
        children: [
          IconBadge(Icons.alarm, size: 48),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t('wakeAlarm'), style: HW.cardTitle),
                const SizedBox(height: 2),
                Text(
                  t('wakeCardSub'),
                  style: TextStyle(color: HW.muted, fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: HW.primary),
        ],
      ),
    );
  }

  /// Exact-alarm ijazat banner: wajah saaf, ek button ijazat ke
  /// liye, X se band (ek hafta chhupa rahega). Ijazat milte hi
  /// khud gayab ho jata hai.
  Widget _exactAlarmBanner(String Function(String) t) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      decoration: BoxDecoration(
        color: HW.iftarDeep,
        borderRadius: BorderRadius.circular(HW.radius),
        border: Border.all(color: HW.accent.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.alarm_outlined, color: HW.sunset, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  t('exactAlarmBanner'),
                  style: TextStyle(
                    color: HW.ink,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  t('exactAlarmBannerSub'),
                  style: TextStyle(color: HW.muted, fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: HW.primary,
                      foregroundColor: HW.onPrimary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                    ),
                    onPressed: () async {
                      final outcome = await widget.notifications
                          .requestExactAlarmPermission();
                      if (outcome == ExactAlarmRequestOutcome.openedSettings) {
                        // Natija wapas aane par (resume) bataein ge.
                        _exactRequestPending = true;
                        return;
                      }
                      await _loadAlarmStatus();
                      // Ijazat mil gayi ho to alarm exact waqt par
                      // dobara schedule karo, aur har natijay par
                      // saaf paighaam do — khamoshi kabhi nahi.
                      if (outcome == ExactAlarmRequestOutcome.granted ||
                          outcome == ExactAlarmRequestOutcome.alreadyGranted) {
                        await widget.onChanged();
                      }
                      if (mounted) {
                        showExactAlarmOutcome(context, t, outcome);
                      }
                    },
                    child: Text(t('exactAlarmAllow')),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: t('close'),
            icon: Icon(Icons.close, size: 20, color: HW.muted),
            onPressed: () async {
              widget.store.exactAlarmBannerDismissedAtMillis =
                  DateTime.now().millisecondsSinceEpoch;
              await widget.store.save();
              if (mounted) setState(() {});
            },
          ),
        ],
      ),
    );
  }

  /// Battery hidayat card: wajah asaan alfaaz mein, seedha setting
  /// kholne ka button, X se band (Settings mein hamesha maujood).
  /// Battery unrestricted ho jaye to khud gayab.
  Widget _batteryCard(String Function(String) t) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      decoration: BoxDecoration(
        color: HW.surface,
        borderRadius: BorderRadius.circular(HW.radius),
        border: Border.all(color: HW.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.battery_saver_outlined, color: HW.primary, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  t('batteryTitle'),
                  style: TextStyle(
                    color: HW.ink,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  t('batterySub'),
                  style: TextStyle(color: HW.muted, fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: HW.primary,
                      foregroundColor: HW.onPrimary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                    ),
                    onPressed: () async {
                      await _device.openBatterySettings();
                    },
                    child: Text(t('batteryOpen')),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: t('close'),
            icon: Icon(Icons.close, size: 20, color: HW.muted),
            onPressed: () async {
              widget.store.batteryGuideDismissed = true;
              await widget.store.save();
              if (mounted) setState(() {});
            },
          ),
        ],
      ),
    );
  }

  Widget _quickAction({
    required IconData icon,
    required String title,
    required String sub,
    required VoidCallback onTap,
  }) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(icon, size: 44),
          const SizedBox(height: 10),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: HW.ink,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            sub,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: HW.muted, fontSize: 12.5, height: 1.35),
          ),
        ],
      ),
    );
  }

  /// Arc par nuqton ki jagah: Fajr se Isha tak ke waqt ke hisaab se.
  List<ArcPrayer> _arcPrayers(
    DayPrayers today,
    NextPrayer next,
    DateTime now,
    String Function(tz.TZDateTime) fmt,
  ) {
    final names = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];
    final start = today.fajr.millisecondsSinceEpoch;
    final span = today.times['Isha']!.millisecondsSinceEpoch - start;
    return [
      for (final name in names)
        ArcPrayer(
          name: name,
          timeLabel: fmt(today.times[name]!),
          fraction: span <= 0
              ? 0
              : (today.times[name]!.millisecondsSinceEpoch - start) / span,
          state: name == next.name
              ? 1
              : today.times[name]!.isBefore(now)
              ? 0
              : 2,
        ),
    ];
  }

  Widget _prayerRow(String name, String time, bool isNext, bool passed) {
    final dim = passed && !isNext;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: isNext
          ? BoxDecoration(
              color: HW.surfaceSoft,
              borderRadius: BorderRadius.circular(HW.radiusSmall),
            )
          : null,
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            Icon(
              name == 'Sunrise'
                  ? Icons.wb_sunny_outlined
                  : Icons.mosque_outlined,
              color: isNext
                  ? HW.primary
                  : dim
                  ? HW.muted.withValues(alpha: 0.6)
                  : HW.muted,
              size: 21,
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  name,
                  maxLines: 1,
                  style: TextStyle(
                    color: dim ? HW.muted : HW.ink,
                    fontSize: 16,
                    fontWeight: isNext ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
              ),
            ),
            // Tang screen par badge chhupa do, warna row phat-ti hai;
            // agli namaz rang/bold se phir bhi wazeh rehti hai.
            if (isNext && constraints.maxWidth >= 250) ...[
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: HW.primary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      widget.t('nextPrayer'),
                      maxLines: 1,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  time,
                  maxLines: 1,
                  style: TextStyle(
                    color: isNext
                        ? HW.primary
                        : dim
                        ? HW.muted
                        : HW.ink,
                    fontSize: 16,
                    fontWeight: isNext ? FontWeight.w800 : FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
            if (azanPrayers.contains(name)) ...[
              const SizedBox(width: 4),
              IconButton(
                visualDensity: VisualDensity.compact,
                // Tang screen + bara font par row na phate.
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                tooltip: '${widget.t('azanOnOff')} — $name',
                icon: Icon(
                  widget.store.azanForPrayer(name)
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_off_outlined,
                  size: 20,
                  color: widget.store.azanForPrayer(name)
                      ? HW.primary
                      : HW.muted.withValues(alpha: 0.55),
                ),
                onPressed: () async {
                  if (widget.store.azanOffPrayers.contains(name)) {
                    widget.store.azanOffPrayers.remove(name);
                    widget.store.azanEnabled = true;
                  } else {
                    widget.store.azanOffPrayers.add(name);
                  }
                  await widget.onChanged();
                  if (mounted) setState(() {});
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Sehri / Iftar card: safed satah, halka rang icon mein, jo waqt
  /// chal raha ho us ki kinari sabz.
  Widget _fastingCard({
    required IconData icon,
    required String label,
    required String time,
    String? sub,
    required bool warm,
    bool active = false,
  }) {
    final accent = warm ? HW.sunset : HW.moonBlue;
    final soft = warm ? HW.iftarDeep : HW.sehriDeep;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: HW.surface,
        borderRadius: BorderRadius.circular(HW.radius),
        border: Border.all(
          color: active ? HW.primary : HW.border,
          width: active ? 1.6 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: HW.ink.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(shape: BoxShape.circle, color: soft),
            child: Icon(icon, color: accent, size: 25),
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label.toUpperCase(),
              maxLines: 1,
              style: TextStyle(
                color: HW.muted,
                fontSize: 12,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              time,
              maxLines: 1,
              style: TextStyle(
                color: HW.ink,
                fontSize: 27,
                fontWeight: FontWeight.w800,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (sub != null) ...[
            const SizedBox(height: 5),
            Text(
              sub,
              textAlign: TextAlign.center,
              style: TextStyle(color: HW.muted, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------- City picker ----------------
class CityPickerPage extends StatefulWidget {
  const CityPickerPage({
    super.key,
    required this.title,
    required this.searchHint,
    required this.noResultsLabel,
  });
  final String title;
  final String searchHint;
  final String noResultsLabel;

  @override
  State<CityPickerPage> createState() => _CityPickerPageState();
}

class _CityPickerPageState extends State<CityPickerPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final list = cities
        .where(
          (c) =>
              _query.isEmpty ||
              c.label.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SkyBackground(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                style: TextStyle(color: HW.cream),
                decoration: InputDecoration(
                  hintText: widget.searchHint,
                  hintStyle: TextStyle(color: HW.muted),
                  prefixIcon: Icon(Icons.search, color: HW.primary),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: HW.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: HW.coral),
                  ),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? EmptyState(
                      icon: Icons.search_off,
                      message: widget.noResultsLabel,
                    )
                  : ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (context, i) {
                        final c = list[i];
                        return ListTile(
                          leading: Icon(
                            Icons.location_city_outlined,
                            color: HW.primary,
                          ),
                          title: Text(
                            c.label,
                            style: TextStyle(color: HW.cream),
                          ),
                          onTap: () => Navigator.of(context).pop(c),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- Settings ----------------
class _SettingsPage extends StatefulWidget {
  const _SettingsPage({
    required this.store,
    required this.t,
    required this.device,
    required this.notifications,
    required this.onChanged,
  });
  final AppStore store;
  final String Function(String) t;
  final DeviceService device;
  final NotificationService notifications;
  final Future<void> Function() onChanged;

  @override
  State<_SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<_SettingsPage>
    with WidgetsBindingObserver {
  bool _azanPlaying = false;
  bool? _batteryUnrestricted;

  /// Exact-alarm ijazat ki maujooda haalat tile par dikhane ke
  /// liye: true = mili hui, false = nahi mili, null = abhi check
  /// nahi hua.
  bool? _exactAllowed;

  /// Native fallback se setting khuli thi; wapas aane par natija
  /// bata kar alarm dobara schedule karne hain.
  bool _exactRequestPending = false;

  AppStore get store => widget.store;
  String Function(String) get t => widget.t;
  DeviceService get device => widget.device;
  NotificationService get notifications => widget.notifications;
  Future<void> Function() get onChanged => widget.onChanged;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    device.isAzanPlaying().then((playing) {
      if (mounted) setState(() => _azanPlaying = playing);
    });
    _loadPermissionStates();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Setting page se wapas aaye: ijazat/battery haalat taaza karo.
    if (state == AppLifecycleState.resumed) _onResumed();
  }

  Future<void> _loadPermissionStates() async {
    // Dono alag alag: ek ka jawab ruk jaye to doosri haalat
    // tile par phir bhi taaza ho jaye.
    unawaited(
      device.isIgnoringBatteryOptimizations().then((unrestricted) {
        if (mounted && unrestricted != null) {
          setState(() => _batteryUnrestricted = unrestricted);
        }
      }),
    );
    final exact = await widget.notifications.hasExactAlarmPermission();
    if (mounted) setState(() => _exactAllowed = exact);
  }

  Future<void> _onResumed() async {
    await _loadPermissionStates();
    if (!_exactRequestPending || !mounted) return;
    _exactRequestPending = false;
    final granted = _exactAllowed ?? false;
    // Ijazat milte hi alarm exact waqt par dobara schedule karo.
    if (granted) await onChanged();
    if (mounted) {
      showExactAlarmOutcome(
        context,
        t,
        granted
            ? ExactAlarmRequestOutcome.granted
            : ExactAlarmRequestOutcome.notGranted,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          FadeSlideIn(
            child: ScreenTitle(
              title: t('settings'),
              icon: Icons.settings_outlined,
            ),
          ),
          SectionHeader(
            t('sectionLocation'),
            icon: Icons.location_city_outlined,
          ),
          GlassCard(
            padding: EdgeInsets.zero,
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: Icon(Icons.location_city_outlined, color: HW.primary),
              title: Text(t('city'), style: TextStyle(color: HW.cream)),
              subtitle: Text(
                store.city.label,
                style: TextStyle(color: HW.muted),
              ),
              trailing: Icon(Icons.chevron_right, color: HW.primary),
              onTap: () async {
                final city = await Navigator.of(context).push<City>(
                  MaterialPageRoute(
                    builder: (_) => CityPickerPage(
                      title: t('chooseCity'),
                      searchHint: t('searchCity'),
                      noResultsLabel: t('noResults'),
                    ),
                  ),
                );
                if (city == null) return;
                // No-op once auto-set ran or the user chose a
                // language in Settings themselves.
                if (context.mounted) {
                  await maybeAutoSetLanguage(
                    context: context,
                    store: store,
                    t: t,
                    choice: autoLanguageForCountry(city.country),
                  );
                }
                store
                  ..cityId = city.id
                  ..useGps = false
                  ..method = city.defaultMethod;
                await onChanged();
              },
            ),
          ),
          GlassCard(
            padding: EdgeInsets.zero,
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: Icon(Icons.my_location_outlined, color: HW.primary),
              title: Text(t('useGps'), style: TextStyle(color: HW.cream)),
              onTap: () async {
                showDialog<void>(
                  context: context,
                  barrierDismissible: false,
                  builder: (_) => AlertDialog(
                    backgroundColor: HW.deepTeal,
                    content: Row(
                      children: [
                        CircularProgressIndicator(color: HW.primary),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Text(
                            t('locating'),
                            style: TextStyle(color: HW.cream),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
                final loc = await device.requestLocation();
                if (!context.mounted) return;
                Navigator.of(context).pop(); // close loading dialog
                if (loc == null) {
                  await showDialog<void>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      backgroundColor: HW.deepTeal,
                      icon: Icon(Icons.location_off, color: HW.coral, size: 40),
                      title: Text(
                        t('locationFailedTitle'),
                        style: TextStyle(color: HW.cream),
                      ),
                      content: Text(
                        t('locationFailed'),
                        style: TextStyle(color: HW.cream, height: 1.45),
                      ),
                      actions: [
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: HW.coral,
                            foregroundColor: HW.onPrimary,
                          ),
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          child: Text(t('close')),
                        ),
                      ],
                    ),
                  );
                  return;
                }
                final zone = await device.timeZoneId();
                // No-op once auto-set ran or the user chose a
                // language in Settings themselves.
                if (context.mounted) {
                  await maybeAutoSetLanguage(
                    context: context,
                    store: store,
                    t: t,
                    choice: autoLanguageForCoordinates(loc.lat, loc.lng),
                  );
                }
                store
                  ..gpsLat = loc.lat
                  ..gpsLng = loc.lng
                  ..gpsTimeZone = zone ?? store.city.timeZone
                  ..useGps = true;
                await onChanged();
              },
            ),
          ),
          const SizedBox(height: 12),
          _dropdown(
            label: t('method'),
            value: store.method,
            items: methodLabels,
            onChanged: (v) async {
              store.method = v;
              await onChanged();
            },
          ),
          _dropdown(
            label: t('madhab'),
            value: store.madhab,
            items: {'hanafi': t('hanafi'), 'shafi': t('shafi')},
            onChanged: (v) async {
              store.madhab = v;
              await onChanged();
            },
          ),
          _dropdown(
            label: t('ramadanMode'),
            value: store.ramadanMode,
            items: {'auto': t('auto'), 'on': t('on'), 'off': t('off')},
            onChanged: (v) async {
              store.ramadanMode = v;
              await onChanged();
            },
          ),
          _hijriAdjustmentCard(),
          _prayerAdjustmentsCard(),
          SectionHeader(t('sectionLanguage'), icon: Icons.translate_outlined),
          GlassCard(
            padding: EdgeInsets.zero,
            margin: const EdgeInsets.only(bottom: 10),
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(Icons.translate_outlined, color: HW.primary),
                  title: Text(
                    t('translation'),
                    style: TextStyle(color: HW.cream),
                  ),
                  subtitle: Text(
                    store.translationOn
                        ? store.translationEditionName
                        : t('translationOff'),
                    style: TextStyle(color: HW.muted),
                  ),
                  value: store.translationOn,
                  activeThumbColor: HW.primary,
                  onChanged: (v) async {
                    store.translationOn = v;
                    await onChanged();
                  },
                ),
                Divider(color: HW.border, height: 1, indent: 20, endIndent: 20),
                ListTile(
                  leading: Icon(Icons.language_outlined, color: HW.primary),
                  title: Text(
                    t('chooseTranslation'),
                    style: TextStyle(color: HW.cream),
                  ),
                  subtitle: Text(
                    store.translationEditionName,
                    style: TextStyle(color: HW.muted),
                  ),
                  trailing: Icon(Icons.chevron_right, color: HW.primary),
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => TranslationPickerPage(
                          store: store,
                          t: t,
                          onChanged: onChanged,
                        ),
                      ),
                    );
                    await onChanged();
                  },
                ),
              ],
            ),
          ),
          GlassCard(
            padding: EdgeInsets.zero,
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: Icon(Icons.language_outlined, color: HW.primary),
              title: Text(t('language'), style: TextStyle(color: HW.cream)),
              subtitle: Text(
                languageDisplayName(store.language),
                style: TextStyle(color: HW.muted),
              ),
              trailing: Icon(Icons.chevron_right, color: HW.primary),
              onTap: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => LanguagePickerPage(
                      store: store,
                      t: t,
                      onChanged: onChanged,
                    ),
                  ),
                );
                await onChanged();
                if (mounted) setState(() {});
              },
            ),
          ),
          // ---- Theme: Light (approved interface) / Dark / System ----
          GlassCard(
            padding: EdgeInsets.zero,
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: Icon(
                HW.dark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                color: HW.primary,
              ),
              title: Text(t('theme'), style: TextStyle(color: HW.cream)),
              subtitle: Text(
                '${switch (store.themeModePref) {
                  'dark' => t('themeDark'),
                  'system' => t('themeSystem'),
                  _ => t('themeLight'),
                }} • ${t('themeSub')}',
                style: TextStyle(color: HW.muted),
              ),
              trailing: Icon(Icons.chevron_right, color: HW.primary),
              onTap: () async {
                final picked = await showDialog<String>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: Text(t('theme')),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final option in [
                          ('light', t('themeLight'), Icons.light_mode_outlined),
                          ('dark', t('themeDark'), Icons.dark_mode_outlined),
                          (
                            'system',
                            t('themeSystem'),
                            Icons.brightness_auto_outlined,
                          ),
                        ])
                          ListTile(
                            leading: Icon(option.$3, color: HW.primary),
                            title: Text(option.$2),
                            trailing: store.themeModePref == option.$1
                                ? Icon(Icons.check_circle, color: HW.primary)
                                : null,
                            onTap: () =>
                                Navigator.of(dialogContext).pop(option.$1),
                          ),
                      ],
                    ),
                  ),
                );
                if (picked != null && picked != store.themeModePref) {
                  store.themeModePref = picked;
                  // onChanged poori app dobara banata hai, naya
                  // theme foran har screen par lag jata hai aur
                  // save bhi ho jata hai.
                  await onChanged();
                  if (mounted) setState(() {});
                }
              },
            ),
          ),
          SectionHeader(t('sectionAlarms'), icon: Icons.mosque_outlined),
          // ---- Azan alarms: master + per-prayer + test + permission ----
          GlassCard(
            padding: EdgeInsets.zero,
            margin: const EdgeInsets.only(bottom: 10),
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(Icons.mosque_outlined, color: HW.primary),
                  title: Text(
                    t('azanMaster'),
                    style: TextStyle(color: HW.cream),
                  ),
                  subtitle: Text(
                    t('azanMasterSub'),
                    style: TextStyle(color: HW.muted),
                  ),
                  value: store.azanEnabled,
                  activeThumbColor: HW.primary,
                  onChanged: (v) async {
                    store.azanEnabled = v;
                    await onChanged();
                    if (mounted) setState(() {});
                  },
                ),
                for (final prayer in azanPrayers)
                  SwitchListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.only(left: 72, right: 16),
                    title: Text(
                      prayer,
                      style: TextStyle(
                        color: store.azanEnabled
                            ? HW.cream
                            : HW.cream.withValues(alpha: 0.4),
                      ),
                    ),
                    value: !store.azanOffPrayers.contains(prayer),
                    activeThumbColor: HW.primary,
                    onChanged: store.azanEnabled
                        ? (v) async {
                            if (v) {
                              store.azanOffPrayers.remove(prayer);
                            } else {
                              store.azanOffPrayers.add(prayer);
                            }
                            await onChanged();
                            if (mounted) setState(() {});
                          }
                        : null,
                  ),
                Divider(color: HW.border, height: 1, indent: 20, endIndent: 20),
                ListTile(
                  leading: Icon(
                    _azanPlaying
                        ? Icons.stop_circle_outlined
                        : Icons.play_circle_outline,
                    color: HW.coral,
                  ),
                  title: Text(
                    _azanPlaying ? t('stopAzan') : t('listenAzan'),
                    style: TextStyle(color: HW.cream),
                  ),
                  subtitle: Text(
                    t('azanNote'),
                    style: TextStyle(color: HW.muted, fontSize: 12),
                  ),
                  onTap: () async {
                    if (_azanPlaying) {
                      await device.stopAzan();
                      if (mounted) setState(() => _azanPlaying = false);
                    } else {
                      final started = await device.playAzan();
                      if (mounted) setState(() => _azanPlaying = started);
                    }
                  },
                ),
                ListTile(
                  leading: Icon(
                    _exactAllowed == true
                        ? Icons.alarm_on_outlined
                        : Icons.alarm_outlined,
                    color: HW.primary,
                  ),
                  title: Text(
                    t('alarmPermission'),
                    style: TextStyle(color: HW.cream),
                  ),
                  // Maujooda haalat yahin likhi hai: ijazat mili
                  // hui ho to saaf pata chale, warna tap karke
                  // setting kholne ki hidayat.
                  subtitle: Text(
                    _exactAllowed == true
                        ? t('alarmPermissionGranted')
                        : _exactAllowed == false
                        ? t('alarmPermissionMissing')
                        : t('alarmPermissionSub'),
                    style: TextStyle(color: HW.muted),
                  ),
                  trailing: Icon(
                    _exactAllowed == true
                        ? Icons.check_circle_outline
                        : Icons.chevron_right,
                    color: HW.primary,
                  ),
                  onTap: () async {
                    final outcome = await widget.notifications
                        .requestExactAlarmPermission();
                    if (outcome == ExactAlarmRequestOutcome.openedSettings) {
                      // Natija wapas aane par (resume) bataein ge.
                      _exactRequestPending = true;
                      return;
                    }
                    await _loadPermissionStates();
                    // Har natijay par pehle saaf paighaam — ijazat
                    // pehle se mili ho tab bhi, taake button kabhi
                    // mara hua na lage. Phir ijazat mil gayi ho to
                    // alarm exact waqt par dobara schedule karo.
                    if (context.mounted) {
                      showExactAlarmOutcome(context, t, outcome);
                    }
                    if (outcome == ExactAlarmRequestOutcome.granted ||
                        outcome == ExactAlarmRequestOutcome.alreadyGranted) {
                      await onChanged();
                    }
                  },
                ),
                Divider(color: HW.border, height: 1, indent: 20, endIndent: 20),
                ListTile(
                  leading: Icon(
                    Icons.battery_saver_outlined,
                    color: HW.primary,
                  ),
                  title: Text(
                    t('batterySetting'),
                    style: TextStyle(color: HW.cream),
                  ),
                  subtitle: Text(
                    _batteryUnrestricted == true
                        ? t('batteryDone')
                        : t('batterySettingSub'),
                    style: TextStyle(color: HW.muted, fontSize: 12),
                  ),
                  trailing: Icon(Icons.chevron_right, color: HW.primary),
                  onTap: () async {
                    await device.openBatterySettings();
                  },
                ),
              ],
            ),
          ),
          // ---- Sehri wake-up alarm: always visible in Settings ----
          GlassCard(
            padding: EdgeInsets.zero,
            margin: const EdgeInsets.only(bottom: 10),
            child: SehriAlarmControl(
              store: store,
              t: t,
              onChanged: () async {
                await onChanged();
                if (mounted) setState(() {});
              },
            ),
          ),
          GlassCard(
            padding: EdgeInsets.zero,
            margin: const EdgeInsets.only(bottom: 10),
            child: SwitchListTile(
              secondary: Icon(Icons.notifications_outlined, color: HW.primary),
              title: Text(
                t('notifications'),
                style: TextStyle(color: HW.cream),
              ),
              subtitle: Text(
                t('notificationsSub'),
                style: TextStyle(color: HW.muted, fontSize: 12.5),
              ),
              value: store.notifications,
              activeThumbColor: HW.primary,
              onChanged: (v) async {
                store.notifications = v;
                await onChanged();
                if (mounted) setState(() {});
              },
            ),
          ),
          SectionHeader(t('sectionQiblaTasbih'), icon: Icons.explore_outlined),
          GlassCard(
            padding: EdgeInsets.zero,
            margin: const EdgeInsets.only(bottom: 10),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.explore_outlined, color: HW.primary),
                  title: Text(
                    t('qiblaTitle'),
                    style: TextStyle(color: HW.cream),
                  ),
                  subtitle: Text(
                    t('qiblaSub'),
                    style: TextStyle(color: HW.muted),
                  ),
                  trailing: Icon(Icons.chevron_right, color: HW.primary),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => QiblaPage(store: store)),
                  ),
                ),
                Divider(color: HW.border, height: 1, indent: 20, endIndent: 20),
                ListTile(
                  leading: Icon(Icons.fingerprint_outlined, color: HW.primary),
                  title: Text(
                    t('tasbihTitle'),
                    style: TextStyle(color: HW.cream),
                  ),
                  subtitle: Text(
                    t('tasbihSub'),
                    style: TextStyle(color: HW.muted),
                  ),
                  trailing: Icon(Icons.chevron_right, color: HW.primary),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          TasbihPage(store: store, onSave: store.save),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SectionHeader(t('sectionMore'), icon: Icons.widgets_outlined),
          // ---- Home-screen widget: wahi fixed card jo home par hai
          // (purana ListTile+trailing-button yahan bhi squeeze karta tha).
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: WidgetInviteCard(t: t, onChanged: onChanged),
          ),
          GlassCard(
            padding: EdgeInsets.zero,
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: Icon(Icons.alarm, color: HW.coral),
              title: Text(t('wakeAlarm'), style: TextStyle(color: HW.cream)),
              subtitle: Text(
                t('wakeCardSub'),
                style: TextStyle(color: HW.muted, fontSize: 12),
              ),
              trailing: Icon(Icons.chevron_right, color: HW.primary),
              onTap: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => WakeAlarmPage(
                      store: store,
                      t: t,
                      onChanged: onChanged,
                      onAwake: () => notifications.scheduleAwakeChecks(store),
                    ),
                  ),
                );
                if (mounted) setState(() {});
              },
            ),
          ),
          // Premium: sirf naam le kar jagane wala alarm.
          GlassCard(
            padding: EdgeInsets.zero,
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: Icon(Icons.record_voice_over, color: HW.accent),
              title: Text(
                t('premiumTitle'),
                style: TextStyle(color: HW.cream),
              ),
              subtitle: Text(
                t('premiumCardSub'),
                style: TextStyle(color: HW.muted, fontSize: 12),
              ),
              trailing: Icon(
                store.premiumUnlocked
                    ? Icons.chevron_right
                    : Icons.lock_outline,
                color: HW.primary,
              ),
              onTap: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PremiumWakePage(
                      store: store,
                      t: t,
                      onChanged: onChanged,
                    ),
                  ),
                );
                if (mounted) setState(() {});
              },
            ),
          ),
          const SizedBox(height: 20),
          Text(
            t('attribution'),
            style: TextStyle(color: HW.muted, fontSize: 12, height: 1.5),
          ),
        ],
      ),
    );
  }

  bool _refreshRunning = false;
  bool _refreshQueued = false;

  /// Stepper/chip taps update the UI at once; the (heavier) alarm +
  /// widget refresh is coalesced so rapid taps schedule once.
  Future<void> _refreshSoon() async {
    if (_refreshRunning) {
      _refreshQueued = true;
      return;
    }
    _refreshRunning = true;
    try {
      do {
        _refreshQueued = false;
        await onChanged();
      } while (_refreshQueued);
    } finally {
      _refreshRunning = false;
    }
    if (mounted) setState(() {});
  }

  /// Hijri tareekh chaand ke hisaab se -2..+2 din theek karein.
  /// Aaj ki tareekh neeche dikhti hai taake asar foran nazar aaye.
  Widget _hijriAdjustmentCard() {
    final localNow = tz.TZDateTime.from(
      DateTime.now().toUtc(),
      tz.getLocation(store.city.timeZone),
    );
    final hijri = store.hijriDateFor(
      localNow.year,
      localNow.month,
      localNow.day,
    );
    String labelFor(int days) {
      if (days == 0) return t('hijriAdjustSame');
      final unit = days.abs() == 1 ? t('hijriAdjustDay') : t('hijriAdjustDays');
      return '${days > 0 ? '+' : ''}$days $unit';
    }

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.nightlight_outlined, color: HW.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t('hijriAdjustTitle'),
                      style: TextStyle(
                        color: HW.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      t('hijriAdjustSub'),
                      style: TextStyle(
                        color: HW.muted,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var days = -2; days <= 2; days++)
                ChoiceChip(
                  label: Text(labelFor(days)),
                  selected: store.hijriAdjustmentDays == days,
                  selectedColor: HW.primary,
                  backgroundColor: HW.surface,
                  side: BorderSide(color: HW.border),
                  labelStyle: TextStyle(
                    color: store.hijriAdjustmentDays == days
                        ? HW.onPrimary
                        : HW.ink,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) async {
                    store.hijriAdjustmentDays = days;
                    if (mounted) setState(() {});
                    await _refreshSoon();
                  },
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            store.language == 'ur' ? hijri.labelUrdu : hijri.label,
            style: TextStyle(
              color: HW.primary,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  /// Har namaz ka waqt masjid ke timetable se milane ke liye
  /// -30..+30 minute stepper. Sath aaj ka asal waqt dikhta hai.
  Widget _prayerAdjustmentsCard() {
    final today = store.prayersForInstant(DateTime.now().toUtc());
    final fmt = DateFormat.jm();
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.schedule_outlined, color: HW.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t('prayerAdjustTitle'),
                      style: TextStyle(
                        color: HW.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      t('prayerAdjustSub'),
                      style: TextStyle(
                        color: HW.muted,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final prayer in prayerAdjustmentKeys)
            _prayerAdjustmentRow(prayer, fmt.format(today.times[prayer]!)),
          if (store.prayerAdjustments.isNotEmpty) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: HW.primary),
                icon: const Icon(Icons.restart_alt, size: 18),
                label: Text(t('prayerAdjustReset')),
                onPressed: () async {
                  store.prayerAdjustments = {};
                  if (mounted) setState(() {});
                  await _refreshSoon();
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _prayerAdjustmentRow(String prayer, String timeLabel) {
    final value = store.prayerAdjustmentFor(prayer);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  prayer,
                  style: TextStyle(
                    color: HW.ink,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  timeLabel,
                  style: TextStyle(color: HW.muted, fontSize: 12.5),
                ),
              ],
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: '$prayer -1 min',
            icon: Icon(Icons.remove_circle_outline, color: HW.primary),
            onPressed: value <= prayerAdjustmentMinMinutes
                ? null
                : () async {
                    store.setPrayerAdjustment(prayer, value - 1);
                    if (mounted) setState(() {});
                    await _refreshSoon();
                  },
          ),
          SizedBox(
            width: 58,
            child: Text(
              value == 0 ? '0 min' : '${value > 0 ? '+' : ''}$value min',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: value == 0 ? HW.muted : HW.primary,
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: '$prayer +1 min',
            icon: Icon(Icons.add_circle_outline, color: HW.primary),
            onPressed: value >= prayerAdjustmentMaxMinutes
                ? null
                : () async {
                    store.setPrayerAdjustment(prayer, value + 1);
                    if (mounted) setState(() {});
                    await _refreshSoon();
                  },
          ),
        ],
      ),
    );
  }

  Widget _dropdown({
    required String label,
    required String value,
    required Map<String, String> items,
    required Future<void> Function(String) onChanged,
  }) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: DropdownButtonFormField<String>(
          // Chhoti screen/baray font par lamba label overflow na kare.
          isExpanded: true,
          initialValue: items.containsKey(value) ? value : items.keys.first,
          dropdownColor: HW.surface,
          style: TextStyle(color: HW.cream),
          decoration: InputDecoration(
            labelText: label,
            labelStyle: TextStyle(color: HW.muted),
            border: InputBorder.none,
          ),
          items: items.entries
              .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

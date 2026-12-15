import 'dart:async';
import 'dart:ui' as ui;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import 'cities.dart';
import 'design.dart';
import 'device.dart';
import 'languages.dart';
import 'nafl_page.dart';
import 'notifications.dart';
import 'ramadan_page.dart';
import 'prayer_logic.dart';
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
    'searchSurah': 'Search surah',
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
    'notifications': 'Azan notifications',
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
    'sehriWakeSetting': 'Sehri wake-up alarm',
    'sehriWakeSub': 'Rings before Sehri ends in Ramadan',
    'sehriWakeBefore': 'How early?',
    'minutesBefore': 'minutes before Sehri ends',
    'widgetTitle': 'Home screen widget',
    'widgetSub': 'Hijri date, next prayer, Sehri & Iftar on your home screen',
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
    'taraweehReminder': 'Taraweeh reminder',
    'minutesAfterIsha': 'minutes after Isha',
    'laylatulQadr': 'Laylatul Qadr nights',
    'laylatulQadrSub':
        'Reminder at Maghrib starting the 21st, 23rd, 25th, 27th and '
        '29th nights.',
    'sehriDuaTitle': 'Sehri intention',
    'sehriDuaMeaning':
        'I intend to keep tomorrow\'s fast of Ramadan. The intention '
        'is made in the heart.',
    'sehriDuaSource': 'Intention: Sahih al-Bukhari 1, Sahih Muslim 1907.',
    'iftarDuaTitle': 'Iftar dua',
    'iftarDuaMeaning':
        'The thirst has gone, the veins are moistened, and the reward '
        'is confirmed, if Allah wills.',
    'iftarDuaSource': 'Sunan Abi Dawud 2357.',
    'quranGoal': 'Daily Quran goal',
    'pagesToday': 'pages today',
    'thirtyDays': '30 days — Sehri & Iftar',
    'languageNote':
        'Every language with a Quran translation is listed. Choosing '
        'one also sets the Quran translation to that language.',
    'coreUiNote': 'App + Quran translation in this language',
    'translationOnlyNote': 'Quran translation; app in English',
    'naflTitle': 'Nafli Roze (voluntary fasts)',
    'naflSub':
        'Authentic voluntary fasts with sources. The list and virtues '
        'are free for everyone.',
    'naflUpcoming': 'Upcoming nafl fasts',
    'naflFreeNote': 'Free: list, virtues and sources',
    'naflPremiumNote':
        'Premium: tracker, achievements, reminders and full-year '
        'calendar',
    'naflProhibitedNote':
        'Fasting is not allowed on Eid al-Fitr, Eid al-Adha and the '
        'days of Tashreeq (11–13 Dhul-Hijjah) — no reminders are set '
        'for those days. (Sahih Muslim 1141; Bukhari 1990)',
    'naflMoonNote':
        'Hijri dates are calculated and may differ by one day from '
        'local moon sighting.',
    'naflVirtues': 'Virtues & sources',
    'nafl_monThu_name': 'Monday & Thursday fasts',
    'nafl_monThu_virtue':
        'Deeds are presented on Monday and Thursday, and the Prophet '
        'ﷺ liked his deeds to be presented while fasting.',
    'nafl_ayyamBeed_name': 'Ayyam-e-Beed (13, 14, 15 of each month)',
    'nafl_ayyamBeed_virtue':
        'Fasting three days every month is like fasting the whole '
        'year; these are the bright days (13th, 14th, 15th).',
    'nafl_ashura_name': 'Ashura (9 & 10 Muharram)',
    'nafl_ashura_virtue':
        'The Ashura fast expiates the sins of the previous year. '
        'Fast the 9th with the 10th to differ from the Jews.',
    'nafl_arafah_name': 'Day of Arafah (9 Dhul-Hijjah)',
    'nafl_arafah_virtue':
        'Expiates the sins of the previous year and the coming year '
        '(for those not performing Hajj).',
    'nafl_shawwalSix_name': 'Six fasts of Shawwal',
    'nafl_shawwalSix_virtue':
        'Whoever fasts Ramadan then six days of Shawwal, it is as if '
        'he fasted the whole year. Any six days after Eid; the '
        'calendar suggests 2–7 Shawwal.',
    'nafl_shaban_name': "Sha'ban fasts",
    'nafl_shaban_virtue':
        "The Prophet ﷺ fasted most of Sha'ban — more than any other "
        'month besides Ramadan.',
    'nafl_muharram_name': 'Muharram fasts',
    'nafl_muharram_virtue':
        'The best fasts after Ramadan are in Allah\'s month, '
        'Muharram.',
    'nafl_dawud_name': 'Alternate-day fast (Dawud عليه السلام)',
    'nafl_dawud_virtue':
        'The most beloved fast to Allah is the fast of Dawud: fast '
        'one day, break the next. Advanced — switch it on below to '
        'add it to your calendar.',
    'naflDawudToggle': 'Follow alternate-day fast',
    'naflTracker': 'Nafl roza tracker',
    'naflTrackerSub':
        'Mark each nafl fast you keep. History & streak '
        'are saved.',
    'naflTotal': 'Total nafl fasts',
    'naflStreak': 'Current streak (days)',
    'naflAllFasts': 'Ramadan + nafl fasts together',
    'naflAchievements': 'Achievements',
    'ach_shawwalSix': 'Shawwal ke 6 mukammal',
    'ach_ayyamBeedMonth': 'Ayyam-e-Beed month complete',
    'ach_monThuStreak': 'Monday–Thursday 4-week streak',
    'ach_ashuraArafah': 'Ashura + Arafah',
    'ach_total10': '10 nafl fasts',
    'ach_total25': '25 nafl fasts',
    'ach_total50': '50 nafl fasts',
    'ach_total100': '100 nafl fasts',
    'naflReminders': 'Nafl reminders',
    'naflNightBefore': 'Reminder the night before',
    'naflNightBeforeSub': 'At Maghrib, the evening before the fast',
    'naflSehriAlarm': 'Sehri alarm on nafl days',
    'naflSehriAlarmSub': 'Uses your Sehri wake-up time setting',
    'naflYearCalendar': 'Full-year nafl calendar',
    'naflYearCalendarSub': 'Every nafl fast of the coming Hijri year',
    'premium': 'HilalWake Premium',
    'premiumLocked': 'Premium feature',
    'premiumTap': 'Tap to see Premium',
    'premiumBenefits':
        'Nafl roza tracker with history & streak\n'
        'Achievements & badges (Shawwal 6, Ayyam-e-Beed, streaks…)\n'
        'Night-before reminders + Sehri alarm for nafl fasts\n'
        'Full-year nafl calendar',
    'premiumPrice':
        'Test price: PKR 299/month in Pakistan, US\$3.99/month '
        'overseas. Final price will be confirmed at launch.',
    'premiumComingSoon':
        'Premium is coming soon with the Play Store launch. '
        'Payments are not live yet, so nothing can be bought here '
        'right now.',
    'premiumTestUnlock': 'Unlock Premium for testing (test build only)',
    'premiumTestNote':
        'Only for testing this build. This button will be removed '
        'before the Play Store release.',
    'premiumActive': 'Premium is active (test unlock)',
    'premiumTurnOff': 'Turn test Premium off',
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
    'searchSurah': 'Surah talash karein',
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
    'notifications': 'Azan notifications',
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
    'sehriWakeSetting': 'Sehri uthne ka alarm',
    'sehriWakeSub': 'Ramadan mein Sehri khatam honay se pehle bajta hai',
    'sehriWakeBefore': 'Kitni dair pehle?',
    'minutesBefore': 'minute pehle Sehri khatam honay se',
    'widgetTitle': 'Home screen widget',
    'widgetSub': 'Hijri tareekh, agli namaz, Sehri aur Iftar home screen par',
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
    'taraweehReminder': 'Taraweeh reminder',
    'minutesAfterIsha': 'minute Isha ke baad',
    'laylatulQadr': 'Laylatul Qadr ki raatein',
    'laylatulQadrSub':
        '21, 23, 25, 27 aur 29vi raat shuru honay par Maghrib mein '
        'reminder.',
    'sehriDuaTitle': 'Sehri ki niyyat',
    'sehriDuaMeaning':
        'Main ne Ramadan ke kal ke rozay ki niyyat ki. Niyyat dil mein '
        'ki jati hai.',
    'sehriDuaSource': 'Niyyat: Sahih Bukhari 1, Sahih Muslim 1907.',
    'iftarDuaTitle': 'Iftar ki dua',
    'iftarDuaMeaning':
        'Pyaas bujh gayi, ragein tar ho gayin, aur ajar pakka ho gaya, '
        'In Sha Allah.',
    'iftarDuaSource': 'Sunan Abi Dawud 2357.',
    'quranGoal': 'Rozana Quran ka target',
    'pagesToday': 'pages aaj',
    'thirtyDays': '30 din — Sehri aur Iftar',
    'languageNote':
        'Jin zubanon mein Quran ka tarjuma hai woh sab yahan hain. '
        'Zuban chunne se Quran ka tarjuma bhi usi zuban mein ho jayega.',
    'coreUiNote': 'App aur Quran tarjuma isi zuban mein',
    'translationOnlyNote': 'Quran tarjuma isi zuban mein; app English mein',
    'naflTitle': 'Nafli Roze',
    'naflSub':
        'Mustanad nafli roze hawalon ke sath. List aur fazail sab ke '
        'liye muft hain.',
    'naflUpcoming': 'Aane walay nafli roze',
    'naflFreeNote': 'Muft: list, fazail aur hawale',
    'naflPremiumNote':
        'Premium: tracker, achievements, reminders aur poore saal '
        'ka calendar',
    'naflProhibitedNote':
        'Eid-ul-Fitr, Eid-ul-Adha aur Ayyam-e-Tashreeq (11–13 '
        'Dhul-Hijjah) mein roza mana hai — un dinon par reminder '
        'nahi lagta. (Sahih Muslim 1141; Bukhari 1990)',
    'naflMoonNote':
        'Hijri tareekhein hisabi hain, chand dekhne se ek din ka '
        'farq ho sakta hai.',
    'naflVirtues': 'Fazail aur hawale',
    'nafl_monThu_name': 'Peer aur Jumerat ke roze',
    'nafl_monThu_virtue':
        'Peer aur Jumerat ko aamaal pesh hote hain, aur Nabi ﷺ '
        'pasand karte thay ke aamaal rozay ki haalat mein pesh hon.',
    'nafl_ayyamBeed_name': 'Ayyam-e-Beed (har mahine 13, 14, 15)',
    'nafl_ayyamBeed_virtue':
        'Har mahine teen roze poore saal ke rozon jaisay hain; ye '
        'roshan din hain (13, 14, 15 tareekh).',
    'nafl_ashura_name': 'Ashura (9 aur 10 Muharram)',
    'nafl_ashura_virtue':
        'Ashura ka roza pichle saal ke gunahon ka kaffara hai. '
        'Yahudiyon se mukhtalif honay ke liye 10 ke sath 9 ka roza '
        'bhi rakhein.',
    'nafl_arafah_name': 'Yawm-e-Arafah (9 Dhul-Hijjah)',
    'nafl_arafah_virtue':
        'Pichle saal aur aane walay saal ke gunahon ka kaffara hai '
        '(hajiyon ke ilawa).',
    'nafl_shawwalSix_name': 'Shawwal ke 6 roze',
    'nafl_shawwalSix_virtue':
        'Jiss ne Ramadan ke roze rakhe phir Shawwal ke 6 roze rakhe, '
        'goaya us ne poora saal roze rakhe. Eid ke baad koi se 6 '
        'din; calendar 2–7 Shawwal tajweez karta hai.',
    'nafl_shaban_name': "Sha'ban ke roze",
    'nafl_shaban_virtue':
        "Nabi ﷺ Sha'ban ke aksar din roza rakhte thay — Ramadan ke "
        'baad sab se zyada isi mahine mein.',
    'nafl_muharram_name': 'Muharram ke roze',
    'nafl_muharram_virtue':
        'Ramadan ke baad sab se afzal roze Allah ke mahine Muharram '
        'ke hain.',
    'nafl_dawud_name': 'Har doosre din roza (Dawud عليه السلام)',
    'nafl_dawud_virtue':
        'Allah ko sab se pasandeeda roza Dawud عليه السلام ka hai: '
        'ek din roza, ek din iftar. Ye advanced hai — neeche on '
        'karein to calendar mein shamil ho jayega.',
    'naflDawudToggle': 'Har doosre din roza follow karein',
    'naflTracker': 'Nafli roza tracker',
    'naflTrackerSub':
        'Jo nafli roza rakhein usay mark karein. History aur streak '
        'save rehti hai.',
    'naflTotal': 'Kul nafli roze',
    'naflStreak': 'Maujooda streak (din)',
    'naflAllFasts': 'Ramadan + nafli roze mila kar',
    'naflAchievements': 'Achievements',
    'ach_shawwalSix': 'Shawwal ke 6 mukammal',
    'ach_ayyamBeedMonth': 'Ayyam-e-Beed ka mahina mukammal',
    'ach_monThuStreak': 'Peer–Jumerat 4 haftay streak',
    'ach_ashuraArafah': 'Ashura + Arafah',
    'ach_total10': '10 nafli roze',
    'ach_total25': '25 nafli roze',
    'ach_total50': '50 nafli roze',
    'ach_total100': '100 nafli roze',
    'naflReminders': 'Nafli rozon ke reminders',
    'naflNightBefore': 'Ek raat pehle reminder',
    'naflNightBeforeSub': 'Rozay se pehle wali shaam Maghrib par',
    'naflSehriAlarm': 'Nafli rozay par Sehri alarm',
    'naflSehriAlarmSub': 'Aap ki Sehri alarm wali setting ke hisaab se',
    'naflYearCalendar': 'Poore saal ka nafli calendar',
    'naflYearCalendarSub': 'Aane walay Hijri saal ke tamam nafli roze',
    'premium': 'HilalWake Premium',
    'premiumLocked': 'Premium feature',
    'premiumTap': 'Premium dekhne ke liye tap karein',
    'premiumBenefits':
        'Nafli roza tracker history aur streak ke sath\n'
        'Achievements aur badges (Shawwal 6, Ayyam-e-Beed, streaks…)\n'
        'Ek raat pehle reminder + nafli rozay par Sehri alarm\n'
        'Poore saal ka nafli calendar',
    'premiumPrice':
        'Test qeemat: Pakistan mein PKR 299/mahina, bahir '
        'US\$3.99/mahina. Asal qeemat launch par pakki hogi.',
    'premiumComingSoon':
        'Premium Play Store launch ke sath jald aa raha hai. '
        'Payment abhi live nahi hai, is liye yahan abhi kuch khareeda '
        'nahi ja sakta.',
    'premiumTestUnlock': 'Test ke liye premium unlock karo (sirf test version)',
    'premiumTestNote':
        'Sirf is test version ko check karne ke liye hai. Play '
        'Store release se pehle ye button hata diya jayega.',
    'premiumActive': 'Premium active hai (test unlock)',
    'premiumTurnOff': 'Test Premium band karein',
  },
};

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

class _HilalWakeAppState extends State<HilalWakeApp> {
  int _tab = 0;
  bool _locating = false;
  final _device = DeviceService();

  AppStore get store => widget.store;
  String t(String key) =>
      _strings[store.language]?[key] ??
      coreUiStrings[store.language]?[key] ??
      _strings['en']![key] ??
      key;

  @override
  void initState() {
    super.initState();
    if (store.onboarded) {
      // Keep alarms + home-screen widget fresh on every app open.
      // Deferred: UI renders first, alarm/widget refresh runs after.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future<void>.delayed(const Duration(milliseconds: 800), _refreshAlarms);
      });
    }
  }

  Future<void> _refreshAlarms() async {
    await store.save();
    await widget.notifications.scheduleAll(store);
    await _updateWidget();
    if (mounted) setState(() {});
  }

  /// Push today's dates/times to the Android home-screen widget.
  Future<void> _updateWidget() async {
    final city = store.city;
    final now = DateTime.now().toUtc();
    final today = prayersFor(city, now, store.method, store.madhab);
    final next = nextPrayer(city, now, store.method, store.madhab);
    final localNow = tz.TZDateTime.from(now, tz.getLocation(city.timeZone));
    final hijri = hijriFromGregorian(
      localNow.year,
      localNow.month,
      localNow.day,
    );
    final fmt = DateFormat.jm();
    final urdu = store.language == 'ur';
    await _device.updateHomeWidget({
      'hijri': hijri.label,
      'gregorian': DateFormat.yMMMMEEEEd().format(localNow),
      'nextPrayer':
          '${urdu ? 'Agli namaz' : 'Next'}: ${next.name} ${fmt.format(next.at)}',
      'sehri':
          '${urdu ? 'Sehri khatam' : 'Sehri ends'} ${fmt.format(today.sehriEnd)}',
      'iftar': 'Iftar ${fmt.format(today.iftar)}',
      'city': city.label,
    });
  }

  /// Manual city path: opens the picker immediately (no permission
  /// requests blocking it). Notification permission is asked only after
  /// a city has been chosen.
  Future<void> _chooseCityManually(BuildContext context) async {
    final city = await Navigator.of(context).push<City>(
      MaterialPageRoute(
        builder: (_) =>
            CityPickerPage(title: t('chooseCity'), searchHint: t('searchCity')),
      ),
    );
    if (city == null) return;
    await widget.notifications.requestPermissions();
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
            icon: const Icon(Icons.location_off, color: HW.coral, size: 40),
            title: Text(
              t('locationFailedTitle'),
              style: const TextStyle(color: HW.cream),
            ),
            content: Text(
              t('locationFailed'),
              style: const TextStyle(color: HW.cream, height: 1.45),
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
                  foregroundColor: Colors.white,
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
    return MaterialApp(
      title: 'HilalWake — Quran, Azan & Ramadan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: HW.indigo,
        colorScheme: const ColorScheme.dark(
          primary: HW.gold,
          secondary: HW.coral,
          surface: HW.card,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: HW.cream,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: HW.cream,
            fontSize: 19,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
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
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(HW.radiusSmall),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        segmentedButtonTheme: SegmentedButtonThemeData(
          style: SegmentedButton.styleFrom(
            foregroundColor: HW.cream,
            selectedForegroundColor: HW.indigo,
            selectedBackgroundColor: HW.gold,
            side: BorderSide(color: HW.gold.withValues(alpha: 0.6)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(HW.radiusSmall),
            ),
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
    return Scaffold(
      body: _gradient(
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: HW.gold.withValues(alpha: 0.85),
                        width: 1.6,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: HW.gold.withValues(alpha: 0.35),
                          blurRadius: 34,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: const ClipOval(
                      child: Image(
                        image: AssetImage('assets/logo.png'),
                        width: 128,
                        height: 128,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  t('appName'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                    color: HW.cream,
                  ),
                ),
                Text(
                  t('tagline'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: HW.gold),
                ),
                const SizedBox(height: 26),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        t('welcome'),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: HW.cream,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        t('welcomeBody'),
                        style: const TextStyle(color: HW.cream, height: 1.45),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        t('notifBody'),
                        style: const TextStyle(
                          color: HW.paleGold,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: HW.coral,
                    foregroundColor: Colors.white,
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
                      : const Icon(Icons.my_location),
                  label: Text(_locating ? t('locating') : t('allowLocation')),
                  onPressed: _locating ? null : () => _allowLocation(context),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: HW.gold,
                    side: const BorderSide(color: HW.gold),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  icon: const Icon(Icons.location_city),
                  label: Text(t('chooseCity')),
                  onPressed: _locating
                      ? null
                      : () => _chooseCityManually(context),
                ),
                const SizedBox(height: 16),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'en', label: Text('English')),
                    ButtonSegment(value: 'ur', label: Text('Roman Urdu')),
                  ],
                  selected: {store.language == 'ur' ? 'ur' : 'en'},
                  onSelectionChanged: (s) async {
                    store.language = s.first;
                    await store.save();
                    if (mounted) setState(() {});
                  },
                ),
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
      _HomePage(store: store, t: t, onChanged: _refreshAlarms),
      QuranHomePage(store: store, t: t, onChanged: _refreshAlarms),
      RamadanPage(store: store, t: t, onChanged: _refreshAlarms),
      _SettingsPage(
        store: store,
        t: t,
        device: _device,
        notifications: widget.notifications,
        onChanged: _refreshAlarms,
      ),
    ];
    return Scaffold(
      body: _gradient(pages[_tab]),
      bottomNavigationBar: NavigationBar(
        backgroundColor: HW.deepTeal.withValues(alpha: 0.92),
        indicatorColor: HW.gold.withValues(alpha: 0.28),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.selected)
                ? HW.paleGold
                : HW.cream.withValues(alpha: 0.65),
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            label: t('home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            label: t('quran'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.nightlight_round),
            label: t('ramadanTab'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            label: t('settings'),
          ),
        ],
      ),
    );
  }
}

// ---------------- Home ----------------
class _HomePage extends StatefulWidget {
  const _HomePage({
    required this.store,
    required this.t,
    required this.onChanged,
  });
  final AppStore store;
  final String Function(String) t;
  final Future<void> Function() onChanged;

  @override
  State<_HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<_HomePage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final t = widget.t;
    final city = store.city;
    final now = DateTime.now().toUtc();
    final today = prayersFor(city, now, store.method, store.madhab);
    final next = nextPrayer(city, now, store.method, store.madhab);
    final location = tz.getLocation(city.timeZone);
    final localNow = tz.TZDateTime.from(now, location);
    final hijri = hijriFromGregorian(
      localNow.year,
      localNow.month,
      localNow.day,
    );
    final ramadan = isRamadanDay(
      store.ramadanMode,
      localNow.year,
      localNow.month,
      localNow.day,
    );
    final timeFmt = DateFormat.jm();
    String fmt(tz.TZDateTime d) => timeFmt.format(d);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: HW.gold.withValues(alpha: 0.8),
                    width: 1.2,
                  ),
                ),
                child: const ClipOval(
                  child: Image(
                    image: AssetImage('assets/logo.png'),
                    width: 42,
                    height: 42,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t('appName'),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: HW.cream,
                    ),
                  ),
                  Text(
                    '${city.label} • ${city.timeZone}',
                    style: const TextStyle(color: HW.gold, fontSize: 13),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(
              children: [
                const Icon(Icons.calendar_month, color: HW.gold, size: 30),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.store.language == 'ur'
                            ? hijri.labelUrdu
                            : hijri.label,
                        style: const TextStyle(
                          color: HW.paleGold,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        DateFormat.yMMMMEEEEd().format(localNow),
                        style: const TextStyle(color: HW.cream, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (ramadan) ...[
            const SizedBox(height: 8),
            Chip(
              avatar: const Icon(Icons.star, size: 16, color: HW.indigo),
              label: Text(t('ramadan')),
              backgroundColor: HW.gold,
              labelStyle: const TextStyle(color: HW.indigo),
            ),
          ],
          const SizedBox(height: 10),
          // Crescent arc: namazein aasmaan ke curve par sitaaray,
          // agli namaz chamakta coral nuqta, countdown darmiyan mein.
          CrescentArc(
            prayers: _arcPrayers(today, next, now, fmt),
            centerTop: t('nextPrayer'),
            centerTitle: next.name,
            centerBottom:
                '${fmt(next.at)}  •  ${formatCountdown(next.at.difference(now))}',
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _fastingCard(
                  icon: Icons.nights_stay,
                  label: t('sehriEnd'),
                  time: fmt(today.sehriEnd),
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
                  sub: null,
                  warm: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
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
          const SizedBox(height: 16),
          WidgetInviteCard(t: t, onChanged: widget.onChanged),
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Container(
            width: isNext ? 13 : 9,
            height: isNext ? 13 : 9,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isNext
                  ? HW.coral
                  : passed
                  ? HW.gold.withValues(alpha: 0.35)
                  : HW.paleGold,
              boxShadow: isNext
                  ? [
                      BoxShadow(
                        color: HW.coral.withValues(alpha: 0.65),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
          ),
          const SizedBox(width: 14),
          Icon(
            name == 'Sunrise' ? Icons.wb_sunny_outlined : Icons.mosque_outlined,
            color: isNext ? HW.coral : HW.gold,
            size: 21,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                color: passed && !isNext
                    ? HW.cream.withValues(alpha: 0.5)
                    : HW.cream,
                fontSize: 16,
                fontWeight: isNext ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ),
          Text(
            time,
            style: TextStyle(
              color: isNext ? HW.coral : HW.paleGold,
              fontSize: 16,
              fontWeight: isNext ? FontWeight.bold : FontWeight.w600,
            ),
          ),
          if (azanPrayers.contains(name)) ...[
            const SizedBox(width: 6),
            // Bell toggle: azan on/off for this prayer only.
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: name,
              icon: Icon(
                widget.store.azanForPrayer(name)
                    ? Icons.notifications_active
                    : Icons.notifications_off_outlined,
                size: 20,
                color: widget.store.azanForPrayer(name)
                    ? HW.gold
                    : HW.cream.withValues(alpha: 0.35),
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
    );
  }

  /// Sehri = thandi neeli chandni, Iftar = garam coral/gold ghuroob.
  Widget _fastingCard({
    required IconData icon,
    required String label,
    required String time,
    String? sub,
    required bool warm,
  }) {
    final accent = warm ? HW.sunset : HW.moonBlue;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(HW.radius),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: warm
              ? [HW.iftarDeep, HW.coral.withValues(alpha: 0.55)]
              : [HW.sehriDeep, HW.teal.withValues(alpha: 0.85)],
        ),
        border: Border.all(color: accent.withValues(alpha: 0.65), width: 0.9),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.30),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.18),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.55),
                  blurRadius: 16,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Icon(icon, color: accent, size: 26),
          ),
          const SizedBox(height: 10),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: accent,
              fontSize: 12,
              letterSpacing: 1.6,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            time,
            style: const TextStyle(
              color: HW.cream,
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (sub != null) ...[
            const SizedBox(height: 4),
            Text(
              sub,
              textAlign: TextAlign.center,
              style: const TextStyle(color: HW.paleGold, fontSize: 12),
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
  });
  final String title;
  final String searchHint;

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
                style: const TextStyle(color: HW.cream),
                decoration: InputDecoration(
                  hintText: widget.searchHint,
                  hintStyle: const TextStyle(color: HW.gold),
                  prefixIcon: const Icon(Icons.search, color: HW.gold),
                  enabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: HW.gold),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: HW.coral),
                  ),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final c = list[i];
                  return ListTile(
                    leading: const Icon(Icons.location_city, color: HW.gold),
                    title: Text(
                      c.label,
                      style: const TextStyle(color: HW.cream),
                    ),
                    subtitle: Text(
                      c.timeZone,
                      style: const TextStyle(color: HW.gold),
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

class _SettingsPageState extends State<_SettingsPage> {
  bool _azanPlaying = false;

  AppStore get store => widget.store;
  String Function(String) get t => widget.t;
  DeviceService get device => widget.device;
  Future<void> Function() get onChanged => widget.onChanged;

  @override
  void initState() {
    super.initState();
    device.isAzanPlaying().then((playing) {
      if (mounted) setState(() => _azanPlaying = playing);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            t('settings'),
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: HW.cream,
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            padding: EdgeInsets.zero,
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: const Icon(Icons.location_city, color: HW.gold),
              title: Text(t('city'), style: const TextStyle(color: HW.cream)),
              subtitle: Text(
                '${store.city.label} • ${store.city.timeZone}',
                style: const TextStyle(color: HW.gold),
              ),
              trailing: const Icon(Icons.chevron_right, color: HW.gold),
              onTap: () async {
                final city = await Navigator.of(context).push<City>(
                  MaterialPageRoute(
                    builder: (_) => CityPickerPage(
                      title: t('chooseCity'),
                      searchHint: t('searchCity'),
                    ),
                  ),
                );
                if (city == null) return;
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
              leading: const Icon(Icons.my_location, color: HW.gold),
              title: Text(t('useGps'), style: const TextStyle(color: HW.cream)),
              onTap: () async {
                showDialog<void>(
                  context: context,
                  barrierDismissible: false,
                  builder: (_) => AlertDialog(
                    backgroundColor: HW.deepTeal,
                    content: Row(
                      children: [
                        const CircularProgressIndicator(color: HW.gold),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Text(
                            t('locating'),
                            style: const TextStyle(color: HW.cream),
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
                      icon: const Icon(
                        Icons.location_off,
                        color: HW.coral,
                        size: 40,
                      ),
                      title: Text(
                        t('locationFailedTitle'),
                        style: const TextStyle(color: HW.cream),
                      ),
                      content: Text(
                        t('locationFailed'),
                        style: const TextStyle(color: HW.cream, height: 1.45),
                      ),
                      actions: [
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: HW.coral,
                            foregroundColor: Colors.white,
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
          GlassCard(
            padding: EdgeInsets.zero,
            margin: const EdgeInsets.only(bottom: 10),
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.translate, color: HW.gold),
                  title: Text(
                    t('translation'),
                    style: const TextStyle(color: HW.cream),
                  ),
                  subtitle: Text(
                    store.translationOn
                        ? store.translationEditionName
                        : t('translationOff'),
                    style: const TextStyle(color: HW.gold),
                  ),
                  value: store.translationOn,
                  activeThumbColor: HW.gold,
                  onChanged: (v) async {
                    store.translationOn = v;
                    await onChanged();
                  },
                ),
                const Divider(
                  color: HW.gold,
                  height: 1,
                  indent: 20,
                  endIndent: 20,
                ),
                ListTile(
                  leading: const Icon(Icons.language, color: HW.gold),
                  title: Text(
                    t('chooseTranslation'),
                    style: const TextStyle(color: HW.cream),
                  ),
                  subtitle: Text(
                    store.translationEditionName,
                    style: const TextStyle(color: HW.gold),
                  ),
                  trailing: const Icon(Icons.chevron_right, color: HW.gold),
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
              leading: const Icon(Icons.language, color: HW.gold),
              title: Text(
                t('language'),
                style: const TextStyle(color: HW.cream),
              ),
              subtitle: Text(
                store.language == 'ur'
                    ? 'Roman Urdu'
                    : store.translationEditionName,
                style: const TextStyle(color: HW.gold),
              ),
              trailing: const Icon(Icons.chevron_right, color: HW.gold),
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
          // ---- Azan alarms: master + per-prayer + test + permission ----
          GlassCard(
            padding: EdgeInsets.zero,
            margin: const EdgeInsets.only(bottom: 10),
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.mosque, color: HW.gold),
                  title: Text(
                    t('azanMaster'),
                    style: const TextStyle(color: HW.cream),
                  ),
                  subtitle: Text(
                    t('azanMasterSub'),
                    style: const TextStyle(color: HW.gold),
                  ),
                  value: store.azanEnabled,
                  activeThumbColor: HW.gold,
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
                    activeThumbColor: HW.gold,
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
                const Divider(
                  color: HW.gold,
                  height: 1,
                  indent: 20,
                  endIndent: 20,
                ),
                ListTile(
                  leading: Icon(
                    _azanPlaying ? Icons.stop_circle : Icons.play_circle,
                    color: HW.coral,
                  ),
                  title: Text(
                    _azanPlaying ? t('stopAzan') : t('listenAzan'),
                    style: const TextStyle(color: HW.cream),
                  ),
                  subtitle: Text(
                    t('azanNote'),
                    style: const TextStyle(color: HW.gold, fontSize: 12),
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
                  leading: const Icon(Icons.alarm, color: HW.gold),
                  title: Text(
                    t('alarmPermission'),
                    style: const TextStyle(color: HW.cream),
                  ),
                  subtitle: Text(
                    t('alarmPermissionSub'),
                    style: const TextStyle(color: HW.gold),
                  ),
                  trailing: const Icon(Icons.chevron_right, color: HW.gold),
                  onTap: () async {
                    await widget.notifications.requestExactAlarmPermission();
                    await onChanged();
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
          // ---- Home-screen widget ----
          GlassCard(
            padding: EdgeInsets.zero,
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: const Icon(Icons.widgets, color: HW.gold),
              title: Text(
                t('widgetTitle'),
                style: const TextStyle(color: HW.cream),
              ),
              subtitle: Text(
                '${t('widgetSub')}\n${t('widgetSteps')}',
                style: const TextStyle(color: HW.gold, fontSize: 12),
              ),
              trailing: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: HW.coral,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  await onChanged(); // fresh widget data first
                  await device.requestPinWidget();
                },
                child: Text(t('widgetAdd')),
              ),
            ),
          ),
          GlassCard(
            padding: EdgeInsets.zero,
            margin: const EdgeInsets.only(bottom: 10),
            child: SwitchListTile(
              title: Text(
                t('notifications'),
                style: const TextStyle(color: HW.cream),
              ),
              value: store.notifications,
              activeThumbColor: HW.gold,
              onChanged: (v) async {
                store.notifications = v;
                await onChanged();
              },
            ),
          ),
          GlassCard(
            padding: EdgeInsets.zero,
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: const Icon(Icons.workspace_premium, color: HW.coral),
              title: Text(
                t('premium'),
                style: const TextStyle(color: HW.cream),
              ),
              subtitle: Text(
                store.premiumUnlocked
                    ? t('premiumActive')
                    : t('premiumComingSoon'),
                style: const TextStyle(color: HW.gold, fontSize: 12),
              ),
              trailing: const Icon(Icons.chevron_right, color: HW.gold),
              onTap: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        PremiumPage(store: store, t: t, onChanged: onChanged),
                  ),
                );
                if (mounted) setState(() {});
              },
            ),
          ),
          const SizedBox(height: 20),
          Text(
            t('attribution'),
            style: const TextStyle(color: HW.gold, fontSize: 12, height: 1.5),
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
          initialValue: items.containsKey(value) ? value : items.keys.first,
          dropdownColor: HW.indigo,
          style: const TextStyle(color: HW.cream),
          decoration: InputDecoration(
            labelText: label,
            labelStyle: const TextStyle(color: HW.gold),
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

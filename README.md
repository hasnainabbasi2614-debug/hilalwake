# HilalWake — Quran, Azan & Ramadan

Ali ke liye banayi gayi simple Islamic Android app (Flutter). Ye Fajr Family
Care se alag app hai — is mein family check-in waghera nahi, sirf Quran,
namaz/Azan, Sehri/Iftar aur Ramadan alarms hain.

## Kya kaam karta hai (code mein tayyar)

- **Pehli dafa khulne par permission screen:** "Allow location" dabane par
  phone location + notification permission mangta hai. Location sirf ek dafa
  li jati hai, sirf phone mein save hoti hai, tracking nahi hoti, kahin bheji
  nahi jati. Agar location na dein to duniya ke 55 shehron ki list se apna
  sheher khud chun sakte hain. Device ka time zone khud pehchana jata hai,
  is liye kisi bhi country/time zone mein waqt sahi aayenge.
- **Home screen:** aaj ki 5 namazein + Sunrise, agli namaz ka countdown,
  **Sehri khatam (Fajr)** aur **Iftar (Maghrib)** wazeh cards mein, Hijri
  tareekh bhi.
- **Azan alarm (v1.2.0):** har namaz ke waqt **asal record ki hui Azan**
  bajti hai ("Beautiful adhan" by Adam-synagda, CC0 public domain,
  Wikimedia Commons; 2 minute 34 second, `res/raw/azan.ogg`). Android
  usay alarm sound ke tor par bajata hai — kuch phone notification ki
  awaz jald kaat dete hain; poori Azan Settings ke "Azan suno" button se
  sun/band kar sakte hain. Fajr par bhi wohi recording hai (license-safe
  Fajr-specific "as-salatu khayrun minan nawm" wali recording nahi mili).
  **Har namaz alag on/off** ho sakti hai (home list mein bell toggle +
  Settings switches) aur ek master Azan switch bhi hai. 7 din pehle se
  schedule, exact alarm ki ijazat Settings se mil sakti hai (warna
  inexact fallback), phone restart ke baad bhi alarms wapas lag jate hain.
- **Ramadan mode:** Iftar ke waqt Azan alarm (Maghrib toggle ke sath), aur
  **Sehri khatam honay se pehle uthne ka alarm** — default 1 ghanta pehle,
  lekin user waqt khud chun sakta hai (30/45/60/90/120 minute) aur alarm
  on/off bhi kar sakta hai. Ramadan khud Hijri calendar se pehchana jata
  hai (Auto), lekin Settings mein hamesha On/Off bhi kar sakte hain —
  chand dekhne se ek din ka farq ho to manual On kar dein.
- **Home-screen widget (v1.2.0):** phone ki home screen par HilalWake
  widget lag sakta hai — Hijri tareekh, English tareekh, agli namaz,
  Sehri khatam aur Iftar ke waqt, app ke deep teal/indigo/gold rangon
  mein. Settings se "Widget home screen par lagao" button (Android 12+
  pin dialog) ya manually: home screen long-press > Widgets > HilalWake.
  App khulne/settings badalne par widget data refresh hota hai, aur
  Android har 30 minute mein bhi refresh karta hai taake tareekh sahi rahe.
- **Pura Quran Pak (v1.1.0 upgrade):**
  - **Quran home:** Continue Reading card (aakhri parha page/surah yaad
    rehta hai), **Juzz Index** (30 ajza, har juzz ki pehli surah/ayah aur
    page), **Surah Index** (114 surahs, Arabic + English naam, ayah count,
    Makki/Madani, start page, search), **Goto Page** (1–604), **Bookmarks**
    (list, tap se wahan jayein, delete), aur **Translation section**.
  - **Mushaf page view:** asal Madani mushaf ke **604 pages**, har page par
    wahi ayaat aur wahi line breaks (Quran.com API ke word-level
    `line_number` se), page number, juzz number aur surah naam header mein.
    Swipe mushaf ki tarah (agla page bayein taraf). Surah shuru ho to banner
    + Bismillah (Surah Tauba ke ilawa; Fatiha mein Bismillah pehli ayah hai).
    Kisi ayah ko dair tak dabayein to bookmark lag/hat jata hai. **Saaray
    604 pages app ke andar bundle hain — baghair internet ke, pehli dafa
    bhi khultay hain** (neeche "Offline Quran bundle" dekhein).
  - **Reading options (gear icon):** Dark Mode (kala page, safed text) /
    parchment page, Screen Brightness slider (asal window brightness),
    Lock Orientation, page swipe par Vibration, Vertical Scroll (pages
    neeche ki taraf), Auto Scrolling speed ke sath (chhoone par pause,
    4 second baad khud jaari). Sab settings save hoti hain.
  - **Tarjuma apni marzi se:** on/off toggle + zuban/mutarjim chunna.
    List AlQuran Cloud editions API se live aati hai — is waqt 48 zubanon
    mein 118 tarjumay, jin mein Urdu, English, Bengali, Turkish, Indonesian,
    Malay, Persian, Pashto, Sindhi, Hausa, Swahili, French, Spanish,
    German, Russian, Hindi, Tamil, Malayalam, Kurdish, Azerbaijani, Uzbek,
    Albanian, Bosnian, Chinese waghera shamil hain. (Punjabi, Telugu,
    Gujarati aur Kazakh is API mein maujood nahi.) Tarjuma surah view mein
    har ayah ke neeche, aur mushaf page par translate button se neeche
    panel mein dikhta hai. **Urdu (ur.jalandhry) aur English (en.sahih)
    tarjumay poore ke poore app mein bundle hain** (offline, pehli dafa
    bhi); baqi zubanein pehli dafa internet se download hokar cache ho
    jati hain, phir offline chalti hain.
  - Surah view se bhi bookmark lagta hai (bookmark icon ya long-press),
    aur wahan se seedha mushaf page bhi khul sakta hai.
- **Hisab ke tareeqay:** 12 calculation methods (Karachi, Muslim World
  League, Umm al-Qura, ISNA, Diyanet waghera), Hanafi/Shafi Asr option.
  Sheher chunne par us ilaqay ka munasib method khud lag jata hai.
- **Design (v2, unique):** "night sky over the mihrab" pehchan — Home par
  bara **crescent arc** jis par din ki namazein sitaaron ki tarah lagi hain,
  agli namaz chamakta coral nuqta aur countdown arc ke darmiyan; Sehri card
  thandi neeli chandni, Iftar card garam coral/gold ghuroob; Islamic
  geometric (girih) pattern ka halka background texture (CustomPainter, koi
  image asset nahi), glassmorphism translucent cards gold hairline borders
  ke sath; Quran screen parchment/ivory satah par, surah header
  **mihrab-arch** shakal mein, Arabic bara aur saaf, Urdu teal aur English
  brown rang mein, surah/ayah number 8-point star badge mein; permission
  screen par bara logo sunehray halqay aur chand ki roshni ke sath. Rang
  wohi pehchan: deep teal, indigo, gold, coral — istemal zyada bold.
  Design preview: `~/workspace/hilalwake-assets/hilalwake-preview-v2.png`
  (mock preview hai, asal phone screenshot nahi).
- **Ramadan tab (v1.3.0, bottom navigation mein teesra):** Ramadan mode
  Auto/On/Off, **Sehri alarm sab se upar** (on/off + 30/45/60/90/120
  minute presets + 5–180 minute custom slider, asal alarm clock time
  wahi dikhta hai; yehi control Settings mein bhi hamesha visible hai,
  Ramadan mode off ho tab bhi), Iftar azan on/off, Ramadan countdown /
  roza number, aaj + agle 30 din ki Sehri/Iftar list Hijri tareekh ke
  sath, **roza tracker** (30 din mark, count save), Taraweeh reminder
  (Isha ke 0–90 minute baad), Laylatul Qadr raaton (21/23/25/27/29)
  ka Maghrib reminder, Sehri niyyat + Iftar dua source ke sath
  (Bukhari 1 / Muslim 1907; Abu Dawud 2357), aur rozana Quran pages
  goal + aaj ki progress.
- **Home page par tareekh:** Hijri tareekh Islamic saal ke sath
  (maslan "25 Jumada al-Thani 1447 AH", Roman Urdu mein Urdu script)
  aur English tareekh, numayan date card mein. Home page par widget
  lagane ka card bhi hai; widget par Hijri saal samait tareekh,
  English tareekh, agli namaz, Sehri/Iftar — preview image ke sath
  widget picker mein nazar aata hai.
- **Tez startup (v1.3.0):** pehle app khulne se pehle notifications
  init + 7 din ke alarms schedule hote thay aur launch screen dark/
  blank thi (~10 second). Ab logo wali branded launch screen foran
  dikhti hai, UI pehle render hoti hai, alarm/widget refresh baad
  mein background mein hota hai.
- **Zuban (v1.3.0):** language picker mein woh tamam 48 zubanein hain
  jin mein Quran tarjuma hai (live editions list/cache/fallback);
  zuban chunne se Quran tarjuma bhi usi zuban mein ho jata hai.
  English + Roman Urdu mein poori UI hai; Arabic, Bengali, Turkish,
  Indonesian, Malay, French, Spanish, Hindi, Persian, Pashto, Sindhi,
  Hausa, Swahili, German aur Russian mein core UI (tabs/home/Ramadan/
  settings headings) usi zuban mein hai, gehri screens English mein;
  baqi zubanon mein Quran tarjuma usi zuban mein aur app English mein.
  RTL zubanon mein UI direction bhi RTL ho jati hai.
- **Nafli Roze + Premium (v1.4.0, Ramadan tab ke andar section):**
  Mustanad nafli roze hawalon ke sath — Peer/Jumerat (Tirmidhi 747),
  Ayyam-e-Beed 13/14/15 (Tirmidhi 761, Abu Dawud 2449), Ashura 9+10
  Muharram (Muslim 1162, 1134), Yawm-e-Arafah (Muslim 1162), Shawwal
  ke 6 (Muslim 1164), Sha'ban (Bukhari 1969, Muslim 1156), Muharram
  (Muslim 1163), har doosre din Dawud عليه السلام ka roza (Bukhari
  1979, Muslim 1159; optional toggle). Eidain aur Ayyam-e-Tashreeq
  (11–13 Dhul-Hijjah) mein roza mana hai — un dinon par koi reminder
  nahi lagta (Muslim 1141; Bukhari 1990). Agle 90 din ki list
  Gregorian + Hijri tareekh aur us din ke Sehri/Iftar waqt ke sath;
  Hijri tareekh hisabi hai, chand dekhne se ek din ka farq ho sakta
  hai. **FREE:** list, fazail aur hawale sab ke liye. **PREMIUM:**
  nafli roza tracker (history, streak; Ramadan tracker se alag data),
  achievements/badges (Shawwal 6, Ayyam-e-Beed mahina, Peer–Jumerat
  4 haftay streak, Ashura+Arafah, kul 10/25/50/100), har qisam ke
  rozay ke liye alag on/off reminders (ek raat pehle Maghrib par +
  us din Sehri alarm user ke sehri lead time se), aur poore Hijri
  saal ka nafli calendar. Premium screen par test qeemat (PKR
  299/mahina Pakistan, US$3.99/mahina bahir) aur saaf likha hai ke
  Premium Play Store launch ke sath aa raha hai — **asal Play Billing
  abhi live nahi hai, koi jhooti khareedari nahi dikhayi jati.**
  **AHEM:** premium screen par "Test ke liye premium unlock karo
  (sirf test version)" button sirf Ali ke test ke liye hai (Settings
  se band bhi ho sakta hai); **Play Store release se pehle ye button
  hatana lazmi hai** aur premium ko asal Play Billing se jorna hoga
  (code mein `store.dart`/`nafl_page.dart` mein TODO comment hai).

## Offline Quran bundle

Quran Pak **baghair internet ke chalta hai, pehli dafa bhi** — neeche
wali cheezein app ke andar bundle hain (`assets/quran/`, gzipped compact
JSON, kul **1.33 MiB**):

| File | Kya hai | Size |
| --- | --- | --- |
| `assets/quran/arabic.json.gz` | Poora Arabic Uthmani text, 114 surahs / 6236 ayaat, har ayah ka page + juz | 273 KiB |
| `assets/quran/urdu.json.gz` | Poora Urdu tarjuma (`ur.jalandhry`), 6236 ayaat | 326 KiB |
| `assets/quran/english.json.gz` | Poora English tarjuma (`en.sahih`), 6236 ayaat | 258 KiB |
| `assets/quran/mushaf_pages.json.gz` | Saaray 604 Madani mushaf pages, asal line breaks ke sath | 506 KiB |

- Bundle **lazy load** hota hai: app khulne par kuch parse nahi hota,
  pehli dafa Quran kholne par file khulti hai aur phir memory mein
  rehti hai, is liye startup slow nahi hota.
- **Pehli dafa download sirf ye hota hai:** Urdu/English ke ilawa kisi
  aur zuban ka tarjuma chunain to woh surah/page pehli dafa internet se
  aata hai, phir cache se offline chalta hai. Tarjumon ki list bhi
  cache/fallback se offline mil jati hai.
- Bundle dobara banana ho to: `python3 tool/build_quran_bundle.py`
  (APIs se download + completeness check khud karta hai; raw responses
  `/tmp` cache mein rehtay hain taake adhoora run resume ho sake).
  Completeness test: `test/quran_offline_test.dart`.
- Sources: Arabic text + tarjumay **AlQuran Cloud** (alquran.cloud,
  Islamic Network) editions `quran-uthmani`, `ur.jalandhry`,
  `en.sahih`; mushaf pages/line breaks **Quran.com API v4**
  (api.quran.com).

## Limitations (saaf baat)

- Azan alarm ki awaz phone par munhasir hai: kuch phone notification
  sound ko poori 2:34 recording se pehle kaat dete hain. Notification
  par tap karke app kholain aur Settings se "Azan band karo" dabayein,
  ya bell/switch se woh namaz band kar dein.
- **Debug APK ban chuka hai** (GitHub Actions se, repo
  hasnainabbasi2614-debug/hilalwake). v1.0.1+2 mein location-button bug fix
  hai: loading spinner, asal GPS request, aur location na mile to wazeh
  dialog jiss se sheher manually chun sakte hain. Ali ka phone test baqi hai.
  Ye debug file hai (~159 MB); Play Store ke liye release AAB baad mein
  signing key ke sath banegi. Play Store tayyari: `PLAY_STORE_PREP.md`.
- Hijri tareekh hisabi (tabular) hai; asal chand dekhne se ek din ka farq
  ho sakta hai. Isi liye Ramadan mode manual bhi rakha hai.
- Quran Pak **baghair internet ke chalta hai, pehli dafa bhi**: poora
  Arabic text, Urdu + English tarjumay aur saaray 604 mushaf pages app
  mein bundle hain (neeche "Offline Quran bundle"). Sirf Urdu/English ke
  ilawa kisi aur zuban ka tarjuma pehli dafa internet se download hota
  hai, phir cache se offline chalta hai. Mushaf page ka font
  phone ka default Arabic font hai (khaas mushaf font abhi bundle nahi),
  is liye harf ki shakal asal chhapi hui mushaf se thodi mukhtalif ho
  sakti hai, lekin ayaat aur line breaks wohi hain.
- v1.2.0 (Quran Mushaf upgrade + Azan/widget changing) GitHub Actions se
  build hokar usi release link par update hota hai; asal phone par
  Azan/widget ka test Ali ke phone par baqi hai.
- App icon aur onboarding/home par asal HilalWake logo laga diya gaya hai
  (`assets/logo.png`).
- Location pehle last-known, phir asal GPS/network request se li jati hai;
  phir bhi na mile (ya location band ho) to sheher manually chunna parega.

## Attribution

Mushaf pages (604-page Madani layout, line breaks): Quran.com API v4
(api.quran.com) — offline bundle mein shamil. Quran text aur tarjumay:
AlQuran Cloud (alquran.cloud) editions `quran-uthmani` (Arabic),
`ur.jalandhry` (Urdu, Fateh Muhammad Jalandhry) aur `en.sahih`
(English, Saheeh International) — ye teenon bhi offline bundle mein
shamil hain; baqi zubanon ke tarjumay bhi AlQuran Cloud se aatay hain.
Azan recording: "Beautiful adhan" by Adam-synagda, CC0 1.0 public domain
(https://commons.wikimedia.org/wiki/File:Beautiful_adhan.ogg).
Namaz ke waqt phone par hi `adhan` package se calculate hote hain, koi
server nahi.

## Aglay steps

1. Ali ka asal phone par test (v1.2.0): location/manual city, times,
   Mushaf Quran, Azan alarms (har namaz on/off), Sehri alarm waqt,
   home-screen widget.
3. Release AAB + signing key, phir Play Store: `PLAY_STORE_PREP.md` mein
   listing, privacy policy draft, Data safety jawab aur checklist tayyar hai;
   Ali se contact email, developer display name, Play Console account ($25)
   aur 12 testers chahiye honge.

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
- **Azan reminder:** har namaz par notification/alarm (7 din pehle se
  schedule, exact alarm ki ijazat mile to exact, warna inexact fallback;
  phone restart ke baad bhi alarms wapas lag jate hain).
- **Ramadan mode:** Iftar ke waqt Azan alarm, aur **Sehri khatam honay se
  1 ghanta pehle uthne ka alarm**. Ramadan khud Hijri calendar se pehchana
  jata hai (Auto), lekin Settings mein hamesha On/Off bhi kar sakte hain —
  chand dekhne se ek din ka farq ho to manual On kar dein.
- **Pura Quran Pak:** 114 surah ki list + search, Arabic Uthmani text,
  **Urdu tarjuma / English tarjuma / Dono / Sirf Arabic** ka option.
  Text AlQuran Cloud API se aata hai; jo surah ek dafa khul jaye woh cache
  ho jati hai aur phir offline bhi chalti hai.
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
- **Zuban:** English + Roman Urdu toggle.

## Limitations (saaf baat)

- **Asal Azan ki awaz abhi nahi hai.** License-safe Azan recording abhi add
  nahi hui, is liye alarm phone ki default notification sound + vibration
  se bajta hai. Recording milte hi add ho jayegi.
- **APK abhi installable nahi bana.** Code mukammal hai, `flutter analyze`
  clean hai aur 9/9 unit tests pass hain, lekin is computer par Gradle
  download network ki wajah se ruk gaya (wahi purana blocker). APK banane
  ke liye GitHub Actions workflow `.github/workflows/build-apk.yml` add kar
  diya gaya hai — code GitHub par dalte hi cloud mein debug APK ban jayega.
- Hijri tareekh hisabi (tabular) hai; asal chand dekhne se ek din ka farq
  ho sakta hai. Isi liye Ramadan mode manual bhi rakha hai.
- Quran ka text pehli dafa kholne ke liye internet chahiye; us ke baad
  cache se offline chalta hai.
- App icon aur onboarding/home par asal HilalWake logo laga diya gaya hai
  (`assets/logo.png`).
- Location "last known" li jati hai; agar phone mein location bilkul band
  ho to sheher manually chunna parega.

## Attribution

Quran text aur tarjumay: AlQuran Cloud (alquran.cloud) — Arabic Uthmani,
Urdu (Jalandhry), English (Saheeh International). Namaz ke waqt phone par
hi `adhan` package se calculate hote hain, koi server nahi.

## Aglay steps

1. Asal logo lagana (placeholder icon ki jagah).
2. GitHub par code dal kar cloud se APK banana, phir asal phone par test:
   location permission, Azan alarm, Ramadan alarms.
3. License-safe Azan audio add karna.
4. Play Store ke liye: privacy policy, Data safety form (location sirf
   phone par hai — ye wazeh likhna hoga), exact-alarm justification,
   12 testers / 14 din closed test.

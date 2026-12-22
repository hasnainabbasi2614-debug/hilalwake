/// Authentic hadith collection for the daily hadith.
///
/// Every entry is a well-known hadith from Sahih al-Bukhari and/or
/// Sahih Muslim, with its reference number and narrator. The Arabic is
/// the short, famous wording (or the key part of a longer hadith);
/// translations are English + Roman Urdu only, so other UI languages
/// show English with a note (handled by the UI).
///
/// Two pools:
///  * [yearRoundHadith] — 60 ahadith for the whole year.
///  * [ramadanHadith] — 30 Ramadan/fasting ahadith (isRamadan: true),
///    shown first during Ramadan, one for each day of the month.
/// [ramadanAyat] is a Quranic verse, clearly flagged isQuranVerse so
/// it is never presented as a hadith.
class HadithEntry {
  const HadithEntry({
    required this.id,
    required this.titleEn,
    required this.titleUr,
    required this.arabic,
    required this.en,
    required this.ur,
    required this.reference,
    required this.narratorEn,
    required this.narratorUr,
    this.isRamadan = false,
    this.isQuranVerse = false,
  });

  /// Stable id, e.g. 'intentions' / 'ramadan_faith'.
  final String id;
  final String titleEn;
  final String titleUr;

  /// Short Arabic wording (the famous part of the hadith).
  final String arabic;
  final String en;
  final String ur;

  /// e.g. 'Sahih al-Bukhari 1 • Sahih Muslim 1907'.
  final String reference;
  final String narratorEn;
  final String narratorUr;

  /// Ramadan/fasting pool member (shown first in Ramadan).
  final bool isRamadan;

  /// True only for [ramadanAyat]: a Quranic verse, not a hadith.
  final bool isQuranVerse;
}

/// Whole days since the Unix epoch for a calendar [date] (its
/// year/month/day components, i.e. the city-local date).
int hadithEpochDay(DateTime date) => DateTime.utc(
  date.year,
  date.month,
  date.day,
).difference(DateTime.utc(1970, 1, 1)).inDays;

/// The pool the daily hadith rotates through: Ramadan ahadith first
/// during Ramadan, the year-round collection otherwise.
List<HadithEntry> hadithPool({bool isRamadan = false}) =>
    isRamadan ? ramadanHadith : yearRoundHadith;

/// Index into [hadithPool] for [date]: epoch days modulo pool size,
/// so the hadith is deterministic for a date and never repeats until
/// the whole pool has been shown.
int hadithIndexForDate(DateTime date, {bool isRamadan = false}) =>
    hadithEpochDay(date) % hadithPool(isRamadan: isRamadan).length;

/// The hadith of the day for a city-local calendar [date]. Pass
/// [isRamadan] true during Ramadan so the Ramadan ahadith come first.
HadithEntry hadithOfTheDay(DateTime date, {bool isRamadan = false}) =>
    hadithPool(isRamadan: isRamadan)[hadithIndexForDate(
      date,
      isRamadan: isRamadan,
    )];

/// All ahadith (year-round + Ramadan), excluding the Quranic verse.
List<HadithEntry> get allHadith => [...yearRoundHadith, ...ramadanHadith];

/// 60 authentic ahadith for the whole year — Sahih al-Bukhari /
/// Sahih Muslim only, famous short wordings with references.
const yearRoundHadith = <HadithEntry>[
  HadithEntry(
    id: 'intentions',
    titleEn: 'Actions are by intentions',
    titleUr: 'Aamaal ka daromadar niyyaton par hai',
    arabic: 'إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ، وَإِنَّمَا لِكُلِّ امْرِئٍ مَا نَوَى',
    en:
        'Actions are only by intentions, and every person shall have '
        'only that which he intended.',
    ur:
        'Aamaal ka daromadar niyyaton par hai, aur har shakhs ko wohi '
        'milega jis ki us ne niyyat ki.',
    reference: 'Sahih al-Bukhari 1 • Sahih Muslim 1907',
    narratorEn: 'Narrated by Umar ibn al-Khattab (RA)',
    narratorUr: 'Ravi: Hazrat Umar bin Khattab (RA)',
  ),
  HadithEntry(
    id: 'islam_five',
    titleEn: 'Islam is built on five',
    titleUr: 'Islam ki bunyad paanch cheezon par hai',
    arabic:
        'بُنِيَ الإِسْلاَمُ عَلَى خَمْسٍ: شَهَادَةِ أَنْ لَا إِلَهَ إِلَّا اللَّهُ '
        'وَأَنَّ مُحَمَّدًا رَسُولُ اللَّهِ، وَإِقَامِ الصَّلَاةِ، وَإِيتَاءِ '
        'الزَّكَاةِ، وَالْحَجِّ، وَصَوْمِ رَمَضَانَ',
    en:
        'Islam is built on five: testifying that none is worthy of '
        'worship but Allah and Muhammad is the Messenger of Allah, '
        'establishing prayer, giving zakat, Hajj, and fasting Ramadan.',
    ur:
        'Islam ki bunyad paanch cheezon par hai: is baat ki gawahi ke '
        'Allah ke siwa koi mabood nahi aur Muhammad ﷺ Allah ke Rasool '
        'hain, namaz qaim karna, zakat dena, Hajj, aur Ramadan ke roze.',
    reference: 'Sahih al-Bukhari 8 • Sahih Muslim 16',
    narratorEn: 'Narrated by Abdullah ibn Umar (RA)',
    narratorUr: 'Ravi: Hazrat Abdullah bin Umar (RA)',
  ),
  HadithEntry(
    id: 'learn_quran',
    titleEn: 'Best is who learns and teaches the Quran',
    titleUr: 'Behtareen woh jo Quran seekhe aur sikhaye',
    arabic: 'خَيْرُكُمْ مَنْ تَعَلَّمَ الْقُرْآنَ وَعَلَّمَهُ',
    en: 'The best of you are those who learn the Quran and teach it.',
    ur: 'Tum mein behtareen woh hai jo Quran seekhe aur sikhaye.',
    reference: 'Sahih al-Bukhari 5027',
    narratorEn: 'Narrated by Uthman ibn Affan (RA)',
    narratorUr: 'Ravi: Hazrat Usman bin Affan (RA)',
  ),
  HadithEntry(
    id: 'make_easy',
    titleEn: 'Make things easy',
    titleUr: 'Aasani paida karo, tangi nahi',
    arabic: 'يَسِّرُوا وَلَا تُعَسِّرُوا، وَبَشِّرُوا وَلَا تُنَفِّرُوا',
    en:
        'Make things easy and do not make them difficult; give glad '
        'tidings and do not repel people.',
    ur:
        'Aasani paida karo, tangi paida na karo; khushkhabri sunao, '
        'nafrat na dilao.',
    reference: 'Sahih al-Bukhari 69 • Sahih Muslim 1734',
    narratorEn: 'Narrated by Anas ibn Malik (RA)',
    narratorUr: 'Ravi: Hazrat Anas bin Malik (RA)',
  ),
  HadithEntry(
    id: 'religion_advice',
    titleEn: 'Religion is sincere advice',
    titleUr: 'Deen khair-khwahi ka naam hai',
    arabic: 'الدِّينُ النَّصِيحَةُ',
    en:
        '"Religion is sincere advice." We asked: "To whom?" He ﷺ said: '
        '"To Allah, His Book, His Messenger, the leaders of the '
        'Muslims and their common people."',
    ur:
        '"Deen khair-khwahi ka naam hai." Poocha gaya: "Kis ke liye?" '
        'Farmaya: "Allah ke liye, us ki Kitaab ke liye, us ke Rasool '
        'ke liye, Musalmanon ke hukmaranon aur aam Musalmanon ke liye."',
    reference: 'Sahih Muslim 55',
    narratorEn: 'Narrated by Tamim ad-Dari (RA)',
    narratorUr: 'Ravi: Hazrat Tamim Dari (RA)',
  ),
  HadithEntry(
    id: 'love_for_brother',
    titleEn: 'Love for your brother what you love for yourself',
    titleUr: 'Bhai ke liye wohi pasand karo jo apne liye',
    arabic: 'لَا يُؤْمِنُ أَحَدُكُمْ حَتَّى يُحِبَّ لِأَخِيهِ مَا يُحِبُّ لِنَفْسِهِ',
    en:
        'None of you truly believes until he loves for his brother '
        'what he loves for himself.',
    ur:
        'Tum mein se koi us waqt tak (kamil) momin nahi ho sakta jab '
        'tak apne bhai ke liye wohi pasand na kare jo apne liye '
        'pasand karta hai.',
    reference: 'Sahih al-Bukhari 13 • Sahih Muslim 45',
    narratorEn: 'Narrated by Anas ibn Malik (RA)',
    narratorUr: 'Ravi: Hazrat Anas bin Malik (RA)',
  ),
  HadithEntry(
    id: 'muslim_safe',
    titleEn: 'A Muslim keeps others safe',
    titleUr: 'Musalman woh jis se doosre mehfooz hon',
    arabic: 'الْمُسْلِمُ مَنْ سَلِمَ الْمُسْلِمُونَ مِنْ لِسَانِهِ وَيَدِهِ',
    en:
        'The Muslim is the one from whose tongue and hand the '
        'Muslims are safe.',
    ur: 'Musalman woh hai jis ki zuban aur haath se Musalman mehfooz rahen.',
    reference: 'Sahih al-Bukhari 10 • Sahih Muslim 40',
    narratorEn: 'Narrated by Abdullah ibn Amr (RA)',
    narratorUr: 'Ravi: Hazrat Abdullah bin Amr (RA)',
  ),
  HadithEntry(
    id: 'purity_half_faith',
    titleEn: 'Purity is half of faith',
    titleUr: 'Paakizgi aadha iman hai',
    arabic: 'الطُّهُورُ شَطْرُ الْإِيمَانِ، وَالْحَمْدُ لِلَّهِ تَمْلَأُ الْمِيزَانَ',
    en:
        'Purity is half of faith, and "Alhamdulillah" (all praise is '
        'for Allah) fills the scale.',
    ur:
        'Paakizgi aadha iman hai, aur "Alhamdulillah" kehna tarazu ko '
        'bhar deta hai.',
    reference: 'Sahih Muslim 223',
    narratorEn: 'Narrated by Abu Malik al-Ashari (RA)',
    narratorUr: 'Ravi: Hazrat Abu Malik Ashari (RA)',
  ),
  HadithEntry(
    id: 'upper_hand',
    titleEn: 'The upper hand is better',
    titleUr: 'Upar wala haath behtar hai',
    arabic: 'الْيَدُ الْعُلْيَا خَيْرٌ مِنَ الْيَدِ السُّفْلَى',
    en:
        'The upper hand (that gives) is better than the lower hand '
        '(that takes).',
    ur: 'Upar wala (dene wala) haath neeche wale (lene wale) haath se behtar hai.',
    reference: 'Sahih al-Bukhari 1429 • Sahih Muslim 1033',
    narratorEn: 'Narrated by Abdullah ibn Umar (RA)',
    narratorUr: 'Ravi: Hazrat Abdullah bin Umar (RA)',
  ),
  HadithEntry(
    id: 'speak_good',
    titleEn: 'Speak good or remain silent',
    titleUr: 'Achi baat kaho ya khamosh raho',
    arabic:
        'مَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الْآخِرِ فَلْيَقُلْ خَيْرًا '
        'أَوْ لِيَصْمُتْ',
    en:
        'Whoever believes in Allah and the Last Day, let him speak '
        'good or remain silent.',
    ur:
        'Jo Allah aur Aakhirat ke din par iman rakhta hai, woh achi '
        'baat kahe ya khamosh rahe.',
    reference: 'Sahih al-Bukhari 6018 • Sahih Muslim 47',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'two_words',
    titleEn: 'Two words heavy in the scale',
    titleUr: 'Tarazu mein bhaari do kalme',
    arabic:
        'كَلِمَتَانِ خَفِيفَتَانِ عَلَى اللِّسَانِ، ثَقِيلَتَانِ فِي الْمِيزَانِ، '
        'حَبِيبَتَانِ إِلَى الرَّحْمَنِ: سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، '
        'سُبْحَانَ اللَّهِ الْعَظِيمِ',
    en:
        'Two words light on the tongue, heavy in the scale and '
        'beloved to the Most Merciful: "SubhanAllahi wa bihamdihi, '
        'SubhanAllahil-Azeem" (Glory and praise be to Allah; glory '
        'be to Allah the Magnificent).',
    ur:
        'Do kalme zuban par halke, tarazu mein bhaari aur Rahman ko '
        'bohat pasand hain: "SubhanAllahi wa bihamdihi, '
        'SubhanAllahil-Azeem".',
    reference: 'Sahih al-Bukhari 6406 • Sahih Muslim 2694',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'four_words',
    titleEn: 'Four words most beloved to Allah',
    titleUr: 'Allah ko sab se pasandeeda chaar kalme',
    arabic:
        'أَحَبُّ الْكَلَامِ إِلَى اللَّهِ أَرْبَعٌ: سُبْحَانَ اللَّهِ، '
        'وَالْحَمْدُ لِلَّهِ، وَلَا إِلَهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ',
    en:
        'The most beloved words to Allah are four: SubhanAllah, '
        'Alhamdulillah, La ilaha illallah, and Allahu Akbar.',
    ur:
        'Allah ko sab se zyada pasandeeda kalme chaar hain: '
        'SubhanAllah, Alhamdulillah, La ilaha illallah, Allahu Akbar.',
    reference: 'Sahih Muslim 2137',
    narratorEn: 'Narrated by Samura ibn Jundub (RA)',
    narratorUr: 'Ravi: Hazrat Samura bin Jundub (RA)',
  ),
  HadithEntry(
    id: 'allah_pure',
    titleEn: 'Allah is Pure and accepts only the pure',
    titleUr: 'Allah paak hai aur paak hi qabool karta hai',
    arabic: 'إِنَّ اللَّهَ طَيِّبٌ لَا يَقْبَلُ إِلَّا طَيِّبًا',
    en: 'Allah is Pure and accepts only that which is pure.',
    ur: 'Allah paak hai aur sirf paak (halal) cheez hi qabool farmata hai.',
    reference: 'Sahih Muslim 1015',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'best_character',
    titleEn: 'Best in character',
    titleUr: 'Behtareen akhlaq wale',
    arabic: 'إِنَّ مِنْ خِيَارِكُمْ أَحْسَنَكُمْ أَخْلَاقًا',
    en: 'The best of you are those with the best character.',
    ur: 'Tum mein behtareen log woh hain jin ke akhlaq sab se ache hain.',
    reference: 'Sahih al-Bukhari 3559 • Sahih Muslim 2321',
    narratorEn: 'Narrated by Abdullah ibn Amr (RA)',
    narratorUr: 'Ravi: Hazrat Abdullah bin Amr (RA)',
  ),
  HadithEntry(
    id: 'gentleness',
    titleEn: 'Allah loves gentleness',
    titleUr: 'Allah narmi ko pasand farmata hai',
    arabic: 'إِنَّ اللَّهَ رَفِيقٌ يُحِبُّ الرِّفْقَ فِي الأَمْرِ كُلِّهِ',
    en: 'Allah is Gentle and loves gentleness in all things.',
    ur: 'Allah narm hai aur har kaam mein narmi ko pasand farmata hai.',
    reference: 'Sahih al-Bukhari 6927 • Sahih Muslim 2165',
    narratorEn: 'Narrated by Aisha (RA)',
    narratorUr: 'Ravi: Hazrat Aisha (RA)',
  ),
  HadithEntry(
    id: 'strong_anger',
    titleEn: 'The strong controls his anger',
    titleUr: 'Taaqatwar woh jo ghusse par qaabu paye',
    arabic:
        'لَيْسَ الشَّدِيدُ بِالصُّرَعَةِ، إِنَّمَا الشَّدِيدُ الَّذِي يَمْلِكُ '
        'نَفْسَهُ عِنْدَ الْغَضَبِ',
    en:
        'The strong is not the one who wrestles others down; the '
        'strong is the one who controls himself when angry.',
    ur:
        'Taaqatwar woh nahi jo doosron ko pachhaad de; taaqatwar woh '
        'hai jo ghusse ke waqt apne aap par qaabu rakhe.',
    reference: 'Sahih al-Bukhari 6114 • Sahih Muslim 2609',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'do_not_anger',
    titleEn: 'Do not get angry',
    titleUr: 'Ghussa na karo',
    arabic: 'لَا تَغْضَبْ',
    en:
        'A man said: "Advise me." The Prophet ﷺ said: "Do not get '
        'angry." He repeated it several times, and each time he ﷺ '
        'said: "Do not get angry."',
    ur:
        'Ek shakhs ne kaha: "Mujhe naseehat kijiye." Nabi ﷺ ne '
        'farmaya: "Ghussa na karo." Us ne baar baar poocha, har baar '
        'farmaya: "Ghussa na karo."',
    reference: 'Sahih al-Bukhari 6116',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'allah_helps',
    titleEn: 'Allah helps the one who helps his brother',
    titleUr: 'Allah us ki madad karta hai jo bhai ki madad kare',
    arabic:
        'وَاللَّهُ فِي عَوْنِ الْعَبْدِ مَا كَانَ الْعَبْدُ فِي عَوْنِ أَخِيهِ',
    en:
        'Allah is in the aid of His servant as long as the servant '
        'is in the aid of his brother.',
    ur:
        'Allah bande ki madad mein rehta hai jab tak banda apne bhai '
        'ki madad mein rehta hai.',
    reference: 'Sahih Muslim 2699',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'consistent_deeds',
    titleEn: 'Most beloved deeds are the most consistent',
    titleUr: 'Sab se pasandeeda amal jo hamesha ho',
    arabic: 'أَحَبُّ الأَعْمَالِ إِلَى اللَّهِ أَدْوَمُهَا وَإِنْ قَلَّ',
    en:
        'The most beloved deeds to Allah are the most consistent, '
        'even if small.',
    ur:
        'Allah ko sab se zyada pasandeeda amal woh hai jo hamesha '
        'kiya jaye, chahe thoda hi ho.',
    reference: 'Sahih al-Bukhari 6464 • Sahih Muslim 783',
    narratorEn: 'Narrated by Aisha (RA)',
    narratorUr: 'Ravi: Hazrat Aisha (RA)',
  ),
  HadithEntry(
    id: 'seven_shaded',
    titleEn: 'Seven shaded by Allah',
    titleUr: 'Saat log Allah ke saaye mein',
    arabic: 'سَبْعَةٌ يُظِلُّهُمُ اللَّهُ فِي ظِلِّهِ يَوْمَ لَا ظِلَّ إِلَّا ظِلُّهُ',
    en:
        'Seven will Allah shade in His shade on the Day when there '
        'is no shade but His: a just ruler; a youth who grew up '
        'worshipping Allah; a man whose heart is attached to the '
        'mosques; two who love each other for Allah; a man who '
        'refused a beautiful woman of position saying "I fear '
        'Allah"; one who gives charity so secretly his left hand '
        'does not know what his right gives; and one who remembers '
        'Allah alone until his eyes overflow.',
    ur:
        'Saat logon ko Allah apne saaye mein jagah dega jis din us '
        'ke saaye ke siwa koi saaya nahi hoga: insaaf karne wala '
        'hukmaran; woh naujawan jo Allah ki ibadat mein pala-badha; '
        'woh shakhs jis ka dil masjidon se laga raha; woh do jo '
        'Allah ke liye mohabbat karte hain; woh shakhs jis ne '
        'khoobsurat aur rutbe wali aurat ki dawat par kaha "main '
        'Allah se darta hoon"; woh jo itna chhupa kar sadqa de ke '
        'baayein haath ko khabar na ho daayein ne kya diya; aur woh '
        'jo tanhai mein Allah ko yaad kare aur us ki aankhein beh '
        'padein.',
    reference: 'Sahih al-Bukhari 660 • Sahih Muslim 1031',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'mosque_morning_evening',
    titleEn: 'Going to the mosque morning and evening',
    titleUr: 'Subah shaam masjid jana',
    arabic:
        'مَنْ غَدَا إِلَى الْمَسْجِدِ أَوْ رَاحَ، أَعَدَّ اللَّهُ لَهُ فِي '
        'الْجَنَّةِ نُزُلًا كُلَّمَا غَدَا أَوْ رَاحَ',
    en:
        'Whoever goes to the mosque in the morning or evening, '
        'Allah prepares for him a place in Paradise every time he '
        'goes.',
    ur:
        'Jo shakhs subah ya shaam masjid jata hai, Allah har baar us '
        'ke liye Jannat mein mehmaan-nawazi ka samaan tayyar karta hai.',
    reference: 'Sahih al-Bukhari 662 • Sahih Muslim 669',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'congregation_27',
    titleEn: 'Congregational prayer: 27 times',
    titleUr: 'Jamaat ki namaz 27 guna',
    arabic:
        'صَلَاةُ الْجَمَاعَةِ تَفْضُلُ صَلَاةَ الْفَذِّ بِسَبْعٍ وَعِشْرِينَ '
        'دَرَجَةً',
    en:
        'Prayer in congregation is twenty-seven times better than '
        'prayer alone.',
    ur: 'Jamaat ke saath namaz akele ki namaz se sattais (27) darje behtar hai.',
    reference: 'Sahih al-Bukhari 645 • Sahih Muslim 650',
    narratorEn: 'Narrated by Abdullah ibn Umar (RA)',
    narratorUr: 'Ravi: Hazrat Abdullah bin Umar (RA)',
  ),
  HadithEntry(
    id: 'five_prayers_river',
    titleEn: 'Five prayers wash away sins',
    titleUr: 'Paanch namazein gunah dho deti hain',
    arabic:
        'أَرَأَيْتُمْ لَوْ أَنَّ نَهْرًا بِبَابِ أَحَدِكُمْ يَغْتَسِلُ مِنْهُ '
        'كُلَّ يَوْمٍ خَمْسًا، مَا تَقُولُ ذَلِكَ يُبْقِي مِنْ دَرَنِهِ؟ '
        'قَالُوا: لَا يُبْقِي مِنْ دَرَنِهِ شَيْئًا، قَالَ: فَذَلِكَ مَثَلُ '
        'الصَّلَوَاتِ الْخَمْسِ، يَمْحُو اللَّهُ بِهِ الْخَطَايَا',
    en:
        '"If there were a river at the door of one of you and he '
        'bathed in it five times a day, would any dirt remain?" '
        'They said: "No dirt would remain." He ﷺ said: "That is '
        'the likeness of the five prayers; Allah wipes away sins '
        'by them."',
    ur:
        '"Agar tum mein se kisi ke darwaze par nehar ho aur woh roz '
        'paanch baar us mein nahaye, to kya mail baqi rahega?" '
        'Sahaba ne kaha: "Kuch baqi nahi rahega." Farmaya: "Yahi '
        'misaal paanch namazon ki hai; Allah in ke zariye gunah '
        'mita deta hai."',
    reference: 'Sahih al-Bukhari 528 • Sahih Muslim 667',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'two_cool_prayers',
    titleEn: 'Fajr and Asr: the two cool prayers',
    titleUr: 'Fajr aur Asr: do thandi namazein',
    arabic: 'مَنْ صَلَّى الْبَرْدَيْنِ دَخَلَ الْجَنَّةَ',
    en:
        'Whoever prays the two cool prayers (Fajr and Asr) will '
        'enter Paradise.',
    ur: 'Jo do thandi namazein (Fajr aur Asr) padhega, Jannat mein dakhil hoga.',
    reference: 'Sahih al-Bukhari 574 • Sahih Muslim 635',
    narratorEn: 'Narrated by Abu Musa al-Ashari (RA)',
    narratorUr: 'Ravi: Hazrat Abu Musa Ashari (RA)',
  ),
  HadithEntry(
    id: 'closest_in_sujood',
    titleEn: 'Closest to Allah in prostration',
    titleUr: 'Sajde mein Allah se sab se qareeb',
    arabic:
        'أَقْرَبُ مَا يَكُونُ الْعَبْدُ مِنْ رَبِّهِ وَهُوَ سَاجِدٌ '
        'فَأَكْثِرُوا الدُّعَاءَ',
    en:
        'The closest a servant is to his Lord is while he is '
        'prostrating, so make much supplication.',
    ur:
        'Banda apne Rab se sab se zyada qareeb sajde ki halat mein '
        'hota hai, is liye (sajde mein) kasrat se dua karo.',
    reference: 'Sahih Muslim 482',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'last_third_night',
    titleEn: 'The last third of the night',
    titleUr: 'Raat ka aakhri teesra hissa',
    arabic:
        'يَنْزِلُ رَبُّنَا تَبَارَكَ وَتَعَالَى كُلَّ لَيْلَةٍ إِلَى السَّمَاءِ '
        'الدُّنْيَا حِينَ يَبْقَى ثُلُثُ اللَّيْلِ الْآخِرُ، يَقُولُ: مَنْ '
        'يَدْعُونِي فَأَسْتَجِيبَ لَهُ؟ مَنْ يَسْأَلُنِي فَأُعْطِيَهُ؟ مَنْ '
        'يَسْتَغْفِرُنِي فَأَغْفِرَ لَهُ؟',
    en:
        'Our Lord descends every night to the lowest heaven when '
        'the last third of the night remains and says: "Who calls '
        'upon Me, that I may answer him? Who asks of Me, that I '
        'may give him? Who seeks My forgiveness, that I may '
        'forgive him?"',
    ur:
        'Hamara Rab har raat, jab raat ka aakhri teesra hissa reh '
        'jata hai, aasmaan-e-dunya par nuzool farmata hai aur kehta '
        'hai: "Kaun mujhe pukarta hai ke main us ki dua qabool '
        'karoon? Kaun mujh se maangta hai ke main use doon? Kaun '
        'mujh se maghfirat chahta hai ke main use bakhsh doon?"',
    reference: 'Sahih al-Bukhari 1145 • Sahih Muslim 758',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'subhanallah_100',
    titleEn: 'SubhanAllahi wa bihamdihi, 100 times',
    titleUr: 'SubhanAllahi wa bihamdihi sau baar',
    arabic:
        'مَنْ قَالَ: سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، فِي يَوْمٍ مِائَةَ '
        'مَرَّةٍ، حُطَّتْ خَطَايَاهُ وَإِنْ كَانَتْ مِثْلَ زَبَدِ الْبَحْرِ',
    en:
        'Whoever says "SubhanAllahi wa bihamdihi" one hundred '
        'times in a day, his sins will be wiped away even if they '
        'were like the foam of the sea.',
    ur:
        'Jo shakhs roz sau (100) baar "SubhanAllahi wa bihamdihi" '
        'kahe, us ke gunah mita diye jate hain chahe samandar ki '
        'jhaag ke barabar hon.',
    reference: 'Sahih al-Bukhari 6405 • Sahih Muslim 2691',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'quran_intercedes',
    titleEn: 'The Quran will intercede',
    titleUr: 'Quran shafaat karega',
    arabic:
        'اقْرَءُوا الْقُرْآنَ فَإِنَّهُ يَأْتِي يَوْمَ الْقِيَامَةِ شَفِيعًا '
        'لِأَصْحَابِهِ',
    en:
        'Recite the Quran, for it will come on the Day of '
        'Resurrection as an intercessor for its companions.',
    ur:
        'Quran padha karo, kyunke woh Qayamat ke din apne padhne '
        'walon ke liye shafaat karne wala ban kar aayega.',
    reference: 'Sahih Muslim 804',
    narratorEn: 'Narrated by Abu Umamah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Umamah (RA)',
  ),
  HadithEntry(
    id: 'baqarah_two_verses',
    titleEn: 'Last two verses of Al-Baqarah at night',
    titleUr: 'Raat ko Surah Baqarah ki aakhri do aayatein',
    arabic:
        'مَنْ قَرَأَ بِالْآيَتَيْنِ مِنْ آخِرِ سُورَةِ الْبَقَرَةِ فِي '
        'لَيْلَةٍ كَفَتَاهُ',
    en:
        'Whoever recites the last two verses of Surah Al-Baqarah '
        'at night, they will suffice him.',
    ur:
        'Jo shakhs raat ko Surah Baqarah ki aakhri do aayatein padh '
        'le, woh us ke liye kaafi ho jayengi.',
    reference: 'Sahih al-Bukhari 5009 • Sahih Muslim 807',
    narratorEn: 'Narrated by Abu Masud (RA)',
    narratorUr: 'Ravi: Hazrat Abu Masood (RA)',
  ),
  HadithEntry(
    id: 'best_day_friday',
    titleEn: 'Friday, the best day',
    titleUr: 'Jumma sab se behtar din',
    arabic: 'خَيْرُ يَوْمٍ طَلَعَتْ عَلَيْهِ الشَّمْسُ يَوْمُ الْجُمُعَةِ',
    en:
        'The best day on which the sun has risen is Friday: on it '
        'Adam was created, on it he entered Paradise and on it he '
        'was expelled from it.',
    ur:
        'Sab se behtar din jis par sooraj nikla Jumma ka din hai: '
        'isi din Hazrat Adam (AS) paida kiye gaye, isi din Jannat '
        'mein dakhil hue aur isi din wahan se nikale gaye.',
    reference: 'Sahih Muslim 854',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'hajj_newborn',
    titleEn: 'Hajj returns a person like a newborn',
    titleUr: 'Hajj ke baad nau-maulood ki tarah',
    arabic:
        'مَنْ حَجَّ لِلَّهِ فَلَمْ يَرْفُثْ وَلَمْ يَفْسُقْ رَجَعَ كَيَوْمِ '
        'وَلَدَتْهُ أُمُّهُ',
    en:
        'Whoever performs Hajj for Allah and does not commit '
        'obscenity or disobedience returns as on the day his '
        'mother bore him.',
    ur:
        'Jo Allah ke liye Hajj kare aur behayai aur gunah se bache, '
        'woh is tarah wapas aata hai jaise us din tha jab us ki '
        'maan ne use jana tha.',
    reference: 'Sahih al-Bukhari 1521 • Sahih Muslim 1350',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'umrah_expiation',
    titleEn: 'Umrah to Umrah is an expiation',
    titleUr: 'Umrah se Umrah tak kaffara hai',
    arabic: 'الْعُمْرَةُ إِلَى الْعُمْرَةِ كَفَّارَةٌ لِمَا بَيْنَهُمَا',
    en:
        'Umrah to the next Umrah is an expiation for what is '
        'between them, and the accepted Hajj has no reward but '
        'Paradise.',
    ur:
        'Ek Umrah se doosre Umrah tak darmiyan ke gunahon ka '
        'kaffara hai, aur Hajj-e-Mabroor ka badla Jannat hi hai.',
    reference: 'Sahih al-Bukhari 1773 • Sahih Muslim 1349',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'charity_not_decrease',
    titleEn: 'Charity does not decrease wealth',
    titleUr: 'Sadqa maal kam nahi karta',
    arabic:
        'مَا نَقَصَتْ صَدَقَةٌ مِنْ مَالٍ، وَمَا زَادَ اللَّهُ عَبْدًا '
        'بِعَفْوٍ إِلَّا عِزًّا، وَمَا تَوَاضَعَ أَحَدٌ لِلَّهِ إِلَّا '
        'رَفَعَهُ اللَّهُ',
    en:
        'Charity does not decrease wealth; Allah increases a '
        'servant in honour for forgiving; and no one humbles '
        'himself for Allah except that Allah raises him.',
    ur:
        'Sadqa maal ko kam nahi karta; Allah maaf karne par bande '
        'ki izzat badha deta hai; aur jo Allah ke liye aajizi '
        'ikhtiyar karta hai, Allah use buland kar deta hai.',
    reference: 'Sahih Muslim 2588',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'duha_two_rakahs',
    titleEn: 'Two rakahs of Duha suffice',
    titleUr: 'Chaasht ki do rakatein kaafi hain',
    arabic:
        'يُصْبِحُ عَلَى كُلِّ سُلَامَى مِنْ أَحَدِكُمْ صَدَقَةٌ... '
        'وَيُجْزِئُ مِنْ ذَلِكَ رَكْعَتَانِ يَرْكَعُهُمَا مِنَ الضُّحَى',
    en:
        'Every joint of yours owes charity each morning... and '
        'two rakahs prayed at Duha (forenoon) suffice for all '
        'that.',
    ur:
        'Tum mein se har shakhs ke har jod par har subah sadqa '
        'wajib hota hai... aur Chaasht (Duha) ki do rakatein in '
        'sab ki taraf se kaafi ho jati hain.',
    reference: 'Sahih Muslim 720',
    narratorEn: 'Narrated by Abu Dharr (RA)',
    narratorUr: 'Ravi: Hazrat Abu Zar (RA)',
  ),
  HadithEntry(
    id: 'half_date',
    titleEn: 'Guard against the Fire, even with half a date',
    titleUr: 'Aag se bacho, aadhi khajoor se hi sahi',
    arabic: 'اتَّقُوا النَّارَ وَلَوْ بِشِقِّ تَمْرَةٍ',
    en: 'Guard yourselves against the Fire, even with half a date.',
    ur: 'Aag (Jahannam) se bacho, chahe aadhi khajoor sadqa karke hi sahi.',
    reference: 'Sahih al-Bukhari 1417 • Sahih Muslim 1016',
    narratorEn: 'Narrated by Adi ibn Hatim (RA)',
    narratorUr: 'Ravi: Hazrat Adi bin Hatim (RA)',
  ),
  HadithEntry(
    id: 'build_mosque',
    titleEn: 'Whoever builds a mosque',
    titleUr: 'Jo masjid banaye',
    arabic:
        'مَنْ بَنَى مَسْجِدًا يَبْتَغِي بِهِ وَجْهَ اللَّهِ بَنَى اللَّهُ '
        'لَهُ مِثْلَهُ فِي الْجَنَّةِ',
    en:
        'Whoever builds a mosque seeking thereby the Face of '
        'Allah, Allah will build for him the like of it in '
        'Paradise.',
    ur:
        'Jo shakhs Allah ki raza ke liye masjid banata hai, Allah '
        'us ke liye Jannat mein usi jaisa ghar banata hai.',
    reference: 'Sahih al-Bukhari 450 • Sahih Muslim 533',
    narratorEn: 'Narrated by Uthman ibn Affan (RA)',
    narratorUr: 'Ravi: Hazrat Usman bin Affan (RA)',
  ),
  HadithEntry(
    id: 'hearts_and_deeds',
    titleEn: 'Allah looks at hearts and deeds',
    titleUr: 'Allah dilon aur aamaal ko dekhta hai',
    arabic:
        'إِنَّ اللَّهَ لَا يَنْظُرُ إِلَى صُوَرِكُمْ وَأَمْوَالِكُمْ '
        'وَلَكِنْ يَنْظُرُ إِلَى قُلُوبِكُمْ وَأَعْمَالِكُمْ',
    en:
        'Allah does not look at your forms or your wealth, but He '
        'looks at your hearts and your deeds.',
    ur:
        'Allah tumhari sooraton aur maalon ko nahi dekhta, balke '
        'tumhare dilon aur aamaal ko dekhta hai.',
    reference: 'Sahih Muslim 2564',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'no_envy',
    titleEn: 'Do not envy or hate one another',
    titleUr: 'Hasad aur bughz na rakho',
    arabic:
        'لَا تَحَاسَدُوا وَلَا تَبَاغَضُوا وَلَا تَدَابَرُوا، وَكُونُوا '
        'عِبَادَ اللَّهِ إِخْوَانًا',
    en:
        'Do not envy one another, do not hate one another and do '
        'not turn away from one another; be, O servants of Allah, '
        'brothers.',
    ur:
        'Aapas mein hasad na karo, bughz na rakho aur ek doosre se '
        'munh na modo; Allah ke bando, bhai bhai ban kar raho.',
    reference: 'Sahih al-Bukhari 6065 • Sahih Muslim 2559',
    narratorEn: 'Narrated by Anas ibn Malik (RA)',
    narratorUr: 'Ravi: Hazrat Anas bin Malik (RA)',
  ),
  HadithEntry(
    id: 'neighbour_rights',
    titleEn: 'The rights of the neighbour',
    titleUr: 'Padosi ke huqooq',
    arabic:
        'مَا زَالَ جِبْرِيلُ يُوصِينِي بِالْجَارِ حَتَّى ظَنَنْتُ أَنَّهُ '
        'سَيُوَرِّثُهُ',
    en:
        'Jibreel kept advising me about the neighbour until I '
        'thought he would make him an heir.',
    ur:
        'Hazrat Jibreel (AS) mujhe padosi ke baare mein musalsal '
        'wasiyyat karte rahe, yahan tak ke mujhe khayal hua ke woh '
        'use waris bana dein ge.',
    reference: 'Sahih al-Bukhari 6014',
    narratorEn: 'Narrated by Aisha (RA)',
    narratorUr: 'Ravi: Hazrat Aisha (RA)',
  ),
  HadithEntry(
    id: 'mother_thrice',
    titleEn: 'Your mother, then your mother, then your mother',
    titleUr: 'Tumhari maan, phir maan, phir maan',
    arabic: 'أُمَّكَ، ثُمَّ أُمَّكَ، ثُمَّ أُمَّكَ، ثُمَّ أَبَاكَ',
    en:
        'A man asked: "Who is most deserving of my good '
        'companionship?" He ﷺ said: "Your mother." He asked: '
        '"Then who?" He said: "Your mother." "Then who?" "Your '
        'mother." "Then who?" "Then your father."',
    ur:
        'Ek shakhs ne poocha: "Mere ache bartao ka sab se zyada '
        'haqdaar kaun hai?" Farmaya: "Tumhari maan." Poocha: "Phir '
        'kaun?" Farmaya: "Tumhari maan." "Phir kaun?" "Tumhari '
        'maan." "Phir kaun?" "Phir tumhara baap."',
    reference: 'Sahih al-Bukhari 5971 • Sahih Muslim 2548',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'guide_to_good',
    titleEn: 'Whoever guides to good',
    titleUr: 'Jo bhalai ki rehnumai kare',
    arabic: 'مَنْ دَلَّ عَلَى خَيْرٍ فَلَهُ مِثْلُ أَجْرِ فَاعِلِهِ',
    en:
        'Whoever guides someone to good will have a reward like '
        'the one who does it.',
    ur:
        'Jo shakhs kisi bhalai ki taraf rehnumai kare, use amal '
        'karne wale ke barabar sawab milta hai.',
    reference: 'Sahih Muslim 1893',
    narratorEn: 'Narrated by Abu Masud al-Ansari (RA)',
    narratorUr: 'Ravi: Hazrat Abu Masood Ansari (RA)',
  ),
  HadithEntry(
    id: 'truthfulness',
    titleEn: 'Truthfulness leads to righteousness',
    titleUr: 'Sach neki ki taraf le jata hai',
    arabic:
        'إِنَّ الصِّدْقَ يَهْدِي إِلَى الْبِرِّ، وَإِنَّ الْبِرَّ يَهْدِي '
        'إِلَى الْجَنَّةِ، وَإِنَّ الْكَذِبَ يَهْدِي إِلَى الْفُجُورِ، '
        'وَإِنَّ الْفُجُورَ يَهْدِي إِلَى النَّارِ',
    en:
        'Truthfulness leads to righteousness and righteousness '
        'leads to Paradise; lying leads to wickedness and '
        'wickedness leads to the Fire.',
    ur:
        'Sach neki ki taraf rehnumai karta hai aur neki Jannat ki '
        'taraf; jhoot gunah ki taraf le jata hai aur gunah Jahannam '
        'ki taraf.',
    reference: 'Sahih al-Bukhari 6094 • Sahih Muslim 2607',
    narratorEn: 'Narrated by Abdullah ibn Masud (RA)',
    narratorUr: 'Ravi: Hazrat Abdullah bin Masood (RA)',
  ),
  HadithEntry(
    id: 'modesty_faith',
    titleEn: 'Modesty is part of faith',
    titleUr: 'Haya iman ka hissa hai',
    arabic: 'الْحَيَاءُ مِنَ الْإِيمَانِ',
    en: 'Modesty (haya) is part of faith.',
    ur: 'Haya iman ka hissa hai.',
    reference: 'Sahih al-Bukhari 24 • Sahih Muslim 36',
    narratorEn: 'Narrated by Abdullah ibn Umar (RA)',
    narratorUr: 'Ravi: Hazrat Abdullah bin Umar (RA)',
  ),
  HadithEntry(
    id: 'dua_for_brother',
    titleEn: 'Dua for a brother in his absence',
    titleUr: 'Bhai ke liye peeth peeche dua',
    arabic:
        'دَعْوَةُ الْمَرْءِ الْمُسْلِمِ لِأَخِيهِ بِظَهْرِ الْغَيْبِ '
        'مُسْتَجَابَةٌ',
    en:
        'The supplication of a Muslim for his brother in his '
        'absence is answered; an angel at his head says: "Ameen, '
        'and for you the same."',
    ur:
        'Musalman ki apne bhai ke liye us ki ghair-maujoodgi mein '
        'dua qabool hoti hai; us ke sar ke paas muqarrar farishta '
        'kehta hai: "Aameen, aur tumhein bhi waisa hi mile."',
    reference: 'Sahih Muslim 2732',
    narratorEn: 'Narrated by Abu ad-Darda (RA)',
    narratorUr: 'Ravi: Hazrat Abu Darda (RA)',
  ),
  HadithEntry(
    id: 'stranger_traveller',
    titleEn: 'Be in this world as a stranger',
    titleUr: 'Dunya mein ajnabi ki tarah raho',
    arabic: 'كُنْ فِي الدُّنْيَا كَأَنَّكَ غَرِيبٌ أَوْ عَابِرُ سَبِيلٍ',
    en:
        'Be in this world as if you were a stranger or a '
        'traveller passing through.',
    ur: 'Dunya mein is tarah raho jaise tum ajnabi ho ya raah chalte musafir.',
    reference: 'Sahih al-Bukhari 6416',
    narratorEn: 'Narrated by Abdullah ibn Umar (RA)',
    narratorUr: 'Ravi: Hazrat Abdullah bin Umar (RA)',
  ),
  HadithEntry(
    id: 'richness_of_soul',
    titleEn: 'Richness is richness of the soul',
    titleUr: 'Asal daulat dil ki daulat hai',
    arabic:
        'لَيْسَ الْغِنَى عَنْ كَثْرَةِ الْعَرَضِ، وَلَكِنَّ الْغِنَى غِنَى '
        'النَّفْسِ',
    en:
        'Richness is not having many possessions; true richness '
        'is richness of the soul.',
    ur:
        'Daulat maal ki kasrat ka naam nahi; asal daulat dil ka '
        'ghani (mutmain) hona hai.',
    reference: 'Sahih al-Bukhari 6446 • Sahih Muslim 1051',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'health_free_time',
    titleEn: 'Health and free time: two blessings',
    titleUr: 'Sehat aur faraghat: do nematein',
    arabic:
        'نِعْمَتَانِ مَغْبُونٌ فِيهِمَا كَثِيرٌ مِنَ النَّاسِ: الصِّحَّةُ '
        'وَالْفَرَاغُ',
    en:
        'Two blessings which many people lose: health and free '
        'time.',
    ur:
        'Do nematein aisi hain jin mein aksar log nuqsan uthate '
        'hain: sehat aur faraghat (khaali waqt).',
    reference: 'Sahih al-Bukhari 6412',
    narratorEn: 'Narrated by Abdullah ibn Abbas (RA)',
    narratorUr: 'Ravi: Hazrat Abdullah bin Abbas (RA)',
  ),
  HadithEntry(
    id: 'fajr_protection',
    titleEn: 'Fajr prayer: Allah\'s protection',
    titleUr: 'Fajr ki namaz: Allah ki hifazat',
    arabic: 'مَنْ صَلَّى الصُّبْحَ فَهُوَ فِي ذِمَّةِ اللَّهِ',
    en: 'Whoever prays Fajr is under the protection of Allah.',
    ur: 'Jo shakhs Fajr ki namaz padhta hai woh Allah ki hifazat mein aa jata hai.',
    reference: 'Sahih Muslim 657',
    narratorEn: 'Narrated by Jundub ibn Abdullah (RA)',
    narratorUr: 'Ravi: Hazrat Jundub bin Abdullah (RA)',
  ),
  HadithEntry(
    id: 'look_below',
    titleEn: 'Look at those below you',
    titleUr: 'Apne se neeche walon ko dekho',
    arabic:
        'انْظُرُوا إِلَى مَنْ هُوَ أَسْفَلَ مِنْكُمْ وَلَا تَنْظُرُوا إِلَى '
        'مَنْ هُوَ فَوْقَكُمْ، فَهُوَ أَجْدَرُ أَنْ لَا تَزْدَرُوا نِعْمَةَ '
        'اللَّهِ عَلَيْكُمْ',
    en:
        'Look at those below you and do not look at those above '
        'you; that is more likely to keep you from belittling '
        'Allah\'s blessing upon you.',
    ur:
        'Apne se neeche walon ko dekho, apne se upar walon ko na '
        'dekho; is se tum Allah ki nemat ko haqeer nahi samjho ge.',
    reference: 'Sahih al-Bukhari 6490 • Sahih Muslim 2963',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'halal_haram_clear',
    titleEn: 'The lawful and unlawful are clear',
    titleUr: 'Halal wazeh hai aur haram bhi wazeh',
    arabic:
        'إِنَّ الْحَلَالَ بَيِّنٌ وَإِنَّ الْحَرَامَ بَيِّنٌ وَبَيْنَهُمَا '
        'مُشْتَبِهَاتٌ لَا يَعْلَمُهُنَّ كَثِيرٌ مِنَ النَّاسِ فَمَنِ اتَّقَى '
        'الشُّبُهَاتِ فَقَدِ اسْتَبْرَأَ لِدِينِهِ وَعِرْضِهِ... أَلَا وَإِنَّ '
        'فِي الْجَسَدِ مُضْغَةً إِذَا صَلَحَتْ صَلَحَ الْجَسَدُ كُلُّهُ '
        'وَإِذَا فَسَدَتْ فَسَدَ الْجَسَدُ كُلُّهُ أَلَا وَهِيَ الْقَلْبُ',
    en:
        'The lawful is clear and the unlawful is clear, and between '
        'them are doubtful matters that many people do not know. '
        'Whoever avoids the doubtful matters has protected his '
        'religion and his honour... Truly, in the body there is a '
        'piece of flesh: if it is sound, the whole body is sound, '
        'and if it is corrupt, the whole body is corrupt. Truly, it '
        'is the heart.',
    ur:
        'Halal wazeh hai aur haram bhi wazeh hai, aur in dono ke '
        'darmiyan kuch mushtabah (shak wali) cheezein hain jinhein '
        'aksar log nahi jante. Jo shak wali cheezon se bacha, us ne '
        'apne deen aur apni izzat ko bacha liya... Khabardar! Jism '
        'mein gosht ka ek tukda hai: agar woh durust ho to saara '
        'jism durust ho jata hai, aur agar woh bigad jaye to saara '
        'jism bigad jata hai. Khabardar! Woh dil hai.',
    reference: 'Sahih al-Bukhari 52 • Sahih Muslim 1599',
    narratorEn: 'Narrated by an-Nu\'man ibn Bashir (RA)',
    narratorUr: 'Ravi: Hazrat Numan bin Bashir (RA)',
  ),
  HadithEntry(
    id: 'no_shame',
    titleEn: 'If you feel no shame, do as you wish',
    titleUr: 'Jab haya na rahe to jo chaho karo',
    arabic:
        'إِنَّ مِمَّا أَدْرَكَ النَّاسُ مِنْ كَلَامِ النُّبُوَّةِ الْأُولَى '
        'إِذَا لَمْ تَسْتَحِي فَاصْنَعْ مَا شِئْتَ',
    en:
        'Among the words of the earliest prophethood that people '
        'have preserved is: "If you feel no shame, then do as you '
        'wish."',
    ur:
        'Pehli nabuwwat ke kalam mein se jo baat logon tak pohanchi '
        'hai, un mein se ek yeh hai: "Jab tumhein haya na rahe to '
        'jo chaho karo."',
    reference: 'Sahih al-Bukhari 6120',
    narratorEn: 'Narrated by Abu Masud (RA)',
    narratorUr: 'Ravi: Hazrat Abu Masood (RA)',
  ),
  HadithEntry(
    id: 'cheerful_face',
    titleEn: 'Do not belittle any good deed',
    titleUr: 'Kisi neki ko haqeer na samjho',
    arabic:
        'لَا تَحْقِرَنَّ مِنَ الْمَعْرُوفِ شَيْئًا وَلَوْ أَنْ تَلْقَى '
        'أَخَاكَ بِوَجْهٍ طَلْقٍ',
    en:
        'Do not belittle any good deed, even meeting your brother '
        'with a cheerful face.',
    ur:
        'Kisi bhi neki ko haqeer na samjho, chahe woh apne bhai se '
        'khule aur muskurate chehre ke saath milna hi kyun na ho.',
    reference: 'Sahih Muslim 2626',
    narratorEn: 'Narrated by Abu Dharr (RA)',
    narratorUr: 'Ravi: Hazrat Abu Zar (RA)',
  ),
  HadithEntry(
    id: 'righteousness_character',
    titleEn: 'Righteousness is good character',
    titleUr: 'Neki ache akhlaq ka naam hai',
    arabic:
        'الْبِرُّ حُسْنُ الْخُلُقِ، وَالْإِثْمُ مَا حَاكَ فِي صَدْرِكَ '
        'وَكَرِهْتَ أَنْ يَطَّلِعَ عَلَيْهِ النَّاسُ',
    en:
        'Righteousness is good character, and sin is what wavers '
        'in your chest and you dislike people finding out about it.',
    ur:
        'Neki ache akhlaq ka naam hai, aur gunah woh hai jo '
        'tumhare seene mein khatke aur tumhein napasand ho ke log '
        'us par muttala hon.',
    reference: 'Sahih Muslim 2553',
    narratorEn: 'Narrated by an-Nawwas ibn Sam\'an (RA)',
    narratorUr: 'Ravi: Hazrat Nawwas bin Saman (RA)',
  ),
  HadithEntry(
    id: 'understanding_religion',
    titleEn: 'Understanding of the religion',
    titleUr: 'Deen ki samajh Allah ki bhalai hai',
    arabic: 'مَنْ يُرِدِ اللَّهُ بِهِ خَيْرًا يُفَقِّهْهُ فِي الدِّينِ',
    en:
        'Whoever Allah wishes good for, He grants him understanding '
        'of the religion.',
    ur:
        'Allah jis ke saath bhalai ka irada farmata hai, use deen '
        'ki samajh ata farma deta hai.',
    reference: 'Sahih al-Bukhari 71 • Sahih Muslim 1037',
    narratorEn: 'Narrated by Muawiya ibn Abi Sufyan (RA)',
    narratorUr: 'Ravi: Hazrat Muawiya bin Abi Sufyan (RA)',
  ),
  HadithEntry(
    id: 'spread_salam',
    titleEn: 'Spread salam among yourselves',
    titleUr: 'Aapas mein salam aam karo',
    arabic:
        'لَا تَدْخُلُونَ الْجَنَّةَ حَتَّى تُؤْمِنُوا، وَلَا تُؤْمِنُوا '
        'حَتَّى تَحَابُّوا، أَوَلَا أَدُلُّكُمْ عَلَى شَيْءٍ إِذَا '
        'فَعَلْتُمُوهُ تَحَابَبْتُمْ؟ أَفْشُوا السَّلَامَ بَيْنَكُمْ',
    en:
        'You will not enter Paradise until you believe, and you '
        'will not (truly) believe until you love one another. Shall '
        'I not tell you of something which, if you do it, you will '
        'love one another? Spread salam among yourselves.',
    ur:
        'Tum Jannat mein dakhil nahi hoge jab tak iman na lao, aur '
        'tum (kamil) momin nahi hoge jab tak aapas mein mohabbat na '
        'karo. Kya main tumhein woh cheez na bataon jis par amal '
        'karne se tum aapas mein mohabbat karne lago ge? Aapas mein '
        'salam aam karo.',
    reference: 'Sahih Muslim 54',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'orphan_sponsor',
    titleEn: 'The one who cares for an orphan',
    titleUr: 'Yateem ki kafalat karne wala',
    arabic: 'أَنَا وَكَافِلُ الْيَتِيمِ فِي الْجَنَّةِ هَكَذَا',
    en:
        '"I and the one who cares for an orphan will be in Paradise '
        'like this," and he ﷺ joined his index and middle fingers '
        'together.',
    ur:
        '"Main aur yateem ki kafalat karne wala Jannat mein is '
        'tarah honge," aur Aap ﷺ ne shahadat wali aur darmiyani '
        'ungli ko mila kar ishara farmaya.',
    reference: 'Sahih al-Bukhari 6005',
    narratorEn: 'Narrated by Sahl ibn Sa\'d (RA)',
    narratorUr: 'Ravi: Hazrat Sahl bin Sa\'d (RA)',
  ),
  HadithEntry(
    id: 'believers_one_body',
    titleEn: 'Believers are like one body',
    titleUr: 'Momin ek jism ki tarah hain',
    arabic:
        'تَرَى الْمُؤْمِنِينَ فِي تَرَاحُمِهِمْ وَتَوَادِّهِمْ '
        'وَتَعَاطُفِهِمْ كَمَثَلِ الْجَسَدِ إِذَا اشْتَكَى عُضْوًا '
        'تَدَاعَى لَهُ سَائِرُ جَسَدِهِ بِالسَّهَرِ وَالْحُمَّى',
    en:
        'You see the believers in their mutual mercy, love and '
        'compassion like one body: when one limb suffers, the '
        'whole body responds with sleeplessness and fever.',
    ur:
        'Tum mominon ko aapas ki rehmat, mohabbat aur hamdardi '
        'mein ek jism ki tarah dekho ge: jab jism ka ek hissa '
        'takleef mein hota hai to saara jism be-khwabi aur bukhar '
        'ke saath us ka saath deta hai.',
    reference: 'Sahih al-Bukhari 6011 • Sahih Muslim 2586',
    narratorEn: 'Narrated by an-Nu\'man ibn Bashir (RA)',
    narratorUr: 'Ravi: Hazrat Numan bin Bashir (RA)',
  ),
  HadithEntry(
    id: 'salawat_ten',
    titleEn: 'One salawat, ten blessings',
    titleUr: 'Ek durood par das rehmatein',
    arabic: 'مَنْ صَلَّى عَلَيَّ وَاحِدَةً صَلَّى اللَّهُ عَلَيْهِ عَشْرًا',
    en:
        'Whoever sends blessings upon me once, Allah sends '
        'blessings upon him ten times.',
    ur:
        'Jo shakhs mujh par ek baar durood bhejta hai, Allah us '
        'par das baar rehmat bhejta hai.',
    reference: 'Sahih Muslim 408',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'sayyid_istighfar',
    titleEn: 'Sayyidul Istighfar, the best seeking of forgiveness',
    titleUr: 'Sayyidul Istighfar: maghfirat ki behtareen dua',
    arabic:
        'سَيِّدُ الِاسْتِغْفَارِ أَنْ تَقُولَ: اللَّهُمَّ أَنْتَ رَبِّي '
        'لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا '
        'عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ '
        'مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ وَأَبُوءُ لَكَ '
        'بِذَنْبِي، فَاغْفِرْ لِي، فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا '
        'أَنْتَ',
    en:
        'The best way of seeking forgiveness is to say: "O Allah, '
        'You are my Lord, there is no god but You. You created me '
        'and I am Your servant, and I keep Your covenant and '
        'promise as much as I can. I seek refuge in You from the '
        'evil of what I have done. I acknowledge Your blessing upon '
        'me and I acknowledge my sin, so forgive me, for none '
        'forgives sins but You." Whoever says it in the day with '
        'certainty and dies before evening is among the people of '
        'Paradise, and likewise whoever says it at night and dies '
        'before morning.',
    ur:
        'Maghfirat maangne ka sab se behtar tareeqa yeh kehna hai: '
        '"Aye Allah! Tu mera Rab hai, tere siwa koi mabood nahi. '
        'Tu ne mujhe paida kiya aur main tera banda hoon, aur main '
        'apni taaqat bhar tere ahd aur waade par qaim hoon. Main '
        'apne kiye hue (gunahon) ke shar se teri panah maangta '
        'hoon. Main mujh par teri nemat ka iqrar karta hoon aur '
        'apne gunah ka bhi iqrar karta hoon, pas mujhe bakhsh de, '
        'kyunke tere siwa koi gunahon ko nahi bakhshta." Jo shakhs '
        'din mein yaqeen ke saath yeh kahe aur shaam se pehle mar '
        'jaye, woh Jannat walon mein se hoga; aur jo raat mein '
        'kahe aur subah se pehle mar jaye, woh bhi Jannat walon '
        'mein se hoga.',
    reference: 'Sahih al-Bukhari 6306',
    narratorEn: 'Narrated by Shaddad ibn Aws (RA)',
    narratorUr: 'Ravi: Hazrat Shaddad bin Aws (RA)',
  ),
  HadithEntry(
    id: 'convey_one_verse',
    titleEn: 'Convey from me, even one verse',
    titleUr: 'Meri taraf se pohanchao, ek ayat hi sahi',
    arabic:
        'بَلِّغُوا عَنِّي وَلَوْ آيَةً، وَحَدِّثُوا عَنْ بَنِي '
        'إِسْرَائِيلَ وَلَا حَرَجَ، وَمَنْ كَذَبَ عَلَيَّ مُتَعَمِّدًا '
        'فَلْيَتَبَوَّأْ مَقْعَدَهُ مِنَ النَّارِ',
    en:
        'Convey from me, even if only one verse; and narrate from '
        'Bani Israel, there is no harm in that. And whoever '
        'deliberately lies about me, let him take his seat in the '
        'Fire.',
    ur:
        'Meri taraf se (deen ki baat) pohanchao, chahe ek ayat hi '
        'ho; aur Bani Israel ki baatein bayan karne mein koi harj '
        'nahi. Aur jo shakhs jaan boojh kar mujh par jhoot bandhe, '
        'woh apna thikana Aag mein bana le.',
    reference: 'Sahih al-Bukhari 3461',
    narratorEn: 'Narrated by Abdullah ibn Amr (RA)',
    narratorUr: 'Ravi: Hazrat Abdullah bin Amr (RA)',
  ),
];

/// 30 Ramadan/fasting ahadith — shown first during Ramadan, one
/// for each day of the month; each is flagged isRamadan.
const ramadanHadith = <HadithEntry>[
  HadithEntry(
    id: 'ramadan_faith',
    isRamadan: true,
    titleEn: 'Fasting Ramadan with faith',
    titleUr: 'Iman aur ihtisab se roze',
    arabic: 'مَنْ صَامَ رَمَضَانَ إِيمَانًا وَاحْتِسَابًا غُفِرَ لَهُ مَا تَقَدَّمَ مِنْ ذَنْبِهِ',
    en:
        'Whoever fasts Ramadan out of sincere faith and hoping for '
        'Allah\'s reward, his previous sins will be forgiven.',
    ur:
        'Jo Ramadan ke roze iman aur ihtisab (sawab ki umeed) se '
        'rakhe, us ke pichhle gunah maaf kar diye jate hain.',
    reference: 'Sahih al-Bukhari 38 • Sahih Muslim 760',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'ramadan_shield',
    isRamadan: true,
    titleEn: 'Fasting is a shield',
    titleUr: 'Roza dhaal hai',
    arabic: 'الصِّيَامُ جُنَّةٌ، فَلَا يَرْفُثْ وَلَا يَجْهَلْ، وَإِنِ امْرُؤٌ قَاتَلَهُ أَوْ شَاتَمَهُ فَلْيَقُلْ إِنِّي صَائِمٌ',
    en:
        'Fasting is a shield. So the fasting person should not speak '
        'obscenely or act foolishly; and if someone fights or insults '
        'him, let him say: "I am fasting."',
    ur:
        'Roza dhaal hai. Roze-daar na behuda baat kare na jahalat; '
        'aur agar koi us se lade ya gaali de to keh de: "Main roze '
        'se hoon."',
    reference: 'Sahih al-Bukhari 1894 • Sahih Muslim 1151',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'ramadan_sehri_blessing',
    isRamadan: true,
    titleEn: 'Blessing in Sehri',
    titleUr: 'Sehri mein barkat',
    arabic: 'تَسَحَّرُوا فَإِنَّ فِي السَّحُورِ بَرَكَةً',
    en:
        'Take Sehri (the pre-dawn meal), for in Sehri there is '
        'blessing.',
    ur: 'Sehri khao, kyunke sehri mein barkat hai.',
    reference: 'Sahih al-Bukhari 1923 • Sahih Muslim 1095',
    narratorEn: 'Narrated by Anas ibn Malik (RA)',
    narratorUr: 'Ravi: Hazrat Anas bin Malik (RA)',
  ),
  HadithEntry(
    id: 'ramadan_hasten_iftar',
    isRamadan: true,
    titleEn: 'Hasten the Iftar',
    titleUr: 'Iftar mein jaldi karo',
    arabic: 'لَا يَزَالُ النَّاسُ بِخَيْرٍ مَا عَجَّلُوا الْفِطْرَ',
    en:
        'People will remain upon goodness as long as they hasten to '
        'break the fast (once the sun has set).',
    ur:
        'Log hamesha bhalai par rahenge jab tak iftar mein jaldi '
        'karte rahenge (sooraj ghuroob hote hi).',
    reference: 'Sahih al-Bukhari 1957 • Sahih Muslim 1098',
    narratorEn: 'Narrated by Sahl ibn Sa\'d (RA)',
    narratorUr: 'Ravi: Hazrat Sahl bin Sa\'d (RA)',
  ),
  HadithEntry(
    id: 'ramadan_gates',
    isRamadan: true,
    titleEn: 'Gates of Paradise opened',
    titleUr: 'Jannat ke darwaze khul jate hain',
    arabic: 'إِذَا جَاءَ رَمَضَانُ فُتِّحَتْ أَبْوَابُ الْجَنَّةِ، وَغُلِّقَتْ أَبْوَابُ النَّارِ، وَصُفِّدَتِ الشَّيَاطِينُ',
    en:
        'When Ramadan comes, the gates of Paradise are opened, the '
        'gates of the Fire are closed, and the devils are chained.',
    ur:
        'Jab Ramadan aata hai to Jannat ke darwaze khol diye jate '
        'hain, Jahannam ke darwaze band kar diye jate hain aur '
        'shayateen jakad diye jate hain.',
    reference: 'Sahih al-Bukhari 1899 • Sahih Muslim 1079',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'ramadan_laylatul_qadr',
    isRamadan: true,
    titleEn: 'Seek Laylatul Qadr',
    titleUr: 'Laylatul Qadr talaash karo',
    arabic: 'تَحَرَّوْا لَيْلَةَ الْقَدْرِ فِي الْوِتْرِ مِنَ الْعَشْرِ الْأَوَاخِرِ مِنْ رَمَضَانَ',
    en:
        'Seek Laylatul Qadr in the odd nights of the last ten nights '
        'of Ramadan.',
    ur:
        'Laylatul Qadr ko Ramadan ke aakhri das dinon ki taaq '
        'raaton mein talaash karo.',
    reference: 'Sahih al-Bukhari 2017',
    narratorEn: 'Narrated by Aisha (RA)',
    narratorUr: 'Ravi: Hazrat Aisha (RA)',
  ),
  HadithEntry(
    id: 'ramadan_umrah',
    isRamadan: true,
    titleEn: 'Umrah in Ramadan',
    titleUr: 'Ramadan mein Umrah',
    arabic: 'فَإِنَّ عُمْرَةً فِيهِ تَعْدِلُ حَجَّةً',
    en:
        '"When Ramadan comes, perform Umrah, for an Umrah in it is '
        'equal to a Hajj" — equal in reward; it does not replace the '
        'obligatory Hajj.',
    ur:
        '"Jab Ramadan aaye to Umrah karo, kyunke Ramadan mein Umrah '
        'Hajj ke barabar hai" — sawab mein barabar; farz Hajj is se '
        'ada nahi hota.',
    reference: 'Sahih al-Bukhari 1782 • Sahih Muslim 1256',
    narratorEn: 'Narrated by Ibn Abbas (RA)',
    narratorUr: 'Ravi: Hazrat Ibn Abbas (RA)',
  ),
  HadithEntry(
    id: 'ramadan_two_joys',
    isRamadan: true,
    titleEn: 'Two joys of the fasting person',
    titleUr: 'Roze-daar ki do khushiyan',
    arabic: 'لِلصَّائِمِ فَرْحَتَانِ يَفْرَحُهُمَا: إِذَا أَفْطَرَ فَرِحَ، وَإِذَا لَقِيَ رَبَّهُ فَرِحَ بِصَوْمِهِ',
    en:
        'The fasting person has two joys: when he breaks his fast he '
        'is happy, and when he meets his Lord he is happy because of '
        'his fast.',
    ur:
        'Roze-daar ke liye do khushiyan hain: jab iftar karta hai '
        'to khush hota hai, aur jab apne Rab se milega to apne roze '
        'ki wajah se khush hoga.',
    reference: 'Sahih al-Bukhari 1904 • Sahih Muslim 1151',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'ramadan_false_speech',
    isRamadan: true,
    titleEn: 'Leave false speech',
    titleUr: 'Jhoot chhodo, warna roza bekaar',
    arabic: 'مَنْ لَمْ يَدَعْ قَوْلَ الزُّورِ وَالْعَمَلَ بِهِ فَلَيْسَ لِلَّهِ حَاجَةٌ فِي أَنْ يَدَعَ طَعَامَهُ وَشَرَابَهُ',
    en:
        'Whoever does not give up false speech and acting upon it, '
        'Allah has no need of him giving up his food and drink.',
    ur:
        'Jo jhoot bolna aur us par amal karna na chhode, Allah ko '
        'us ke khana-peena chhodne ki koi hajat nahi.',
    reference: 'Sahih al-Bukhari 1903',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'ramadan_fasting_for_me',
    isRamadan: true,
    titleEn: '"Fasting is for Me" (Hadith Qudsi)',
    titleUr: '"Roza mere liye hai" (Hadith-e-Qudsi)',
    arabic: 'قَالَ اللَّهُ: كُلُّ عَمَلِ ابْنِ آدَمَ لَهُ إِلَّا الصِّيَامَ، فَإِنَّهُ لِي وَأَنَا أَجْزِي بِهِ',
    en:
        'Allah said: "Every deed of the son of Adam is for him '
        'except fasting; it is for Me, and I Myself will reward it."',
    ur:
        'Allah farmata hai: "Insaan ka har amal us ke liye hai '
        'siwaye roze ke; roza mere liye hai aur main khud is ka '
        'badla dunga."',
    reference: 'Sahih al-Bukhari 1904 (also 7492) • Sahih Muslim 1151',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'ramadan_qiyam',
    isRamadan: true,
    titleEn: 'Standing in prayer in Ramadan nights',
    titleUr: 'Ramadan ki raaton mein qiyam',
    arabic: 'مَنْ قَامَ رَمَضَانَ إِيمَانًا وَاحْتِسَابًا غُفِرَ لَهُ مَا تَقَدَّمَ مِنْ ذَنْبِهِ',
    en:
        'Whoever stands in prayer during the nights of Ramadan out '
        'of faith and hoping for reward, his previous sins will be '
        'forgiven.',
    ur:
        'Jo Ramadan ki raaton mein iman aur ihtisab (sawab ki '
        'umeed) ke saath qiyam kare, us ke pichhle gunah maaf kar '
        'diye jate hain.',
    reference: 'Sahih al-Bukhari 37 • Sahih Muslim 759',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'ramadan_qiyam_laylatul_qadr',
    isRamadan: true,
    titleEn: 'Standing on Laylatul Qadr',
    titleUr: 'Laylatul Qadr mein qiyam',
    arabic: 'مَنْ قَامَ لَيْلَةَ الْقَدْرِ إِيمَانًا وَاحْتِسَابًا غُفِرَ لَهُ مَا تَقَدَّمَ مِنْ ذَنْبِهِ',
    en:
        'Whoever stands in prayer on Laylatul Qadr out of faith '
        'and hoping for reward, his previous sins will be forgiven.',
    ur:
        'Jo Laylatul Qadr mein iman aur ihtisab (sawab ki umeed) '
        'ke saath qiyam kare, us ke pichhle gunah maaf kar diye '
        'jate hain.',
    reference: 'Sahih al-Bukhari 35 • Sahih Muslim 760',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'ramadan_rayyan',
    isRamadan: true,
    titleEn: 'Ar-Rayyan, the gate for those who fast',
    titleUr: 'Rayyan: roze-daaron ka darwaza',
    arabic: 'إِنَّ فِي الْجَنَّةِ بَابًا يُقَالُ لَهُ الرَّيَّانُ يَدْخُلُ مِنْهُ الصَّائِمُونَ يَوْمَ الْقِيَامَةِ لَا يَدْخُلُ مِنْهُ أَحَدٌ غَيْرُهُمْ',
    en:
        'In Paradise there is a gate called Ar-Rayyan, through '
        'which those who fast will enter on the Day of '
        'Resurrection; no one else will enter through it.',
    ur:
        'Jannat mein ek darwaza hai jis ka naam Rayyan hai, Qayamat '
        'ke din us se roze-daar dakhil honge; un ke siwa koi us se '
        'dakhil nahi hoga.',
    reference: 'Sahih al-Bukhari 1896 • Sahih Muslim 1152',
    narratorEn: 'Narrated by Sahl ibn Sa\'d (RA)',
    narratorUr: 'Ravi: Hazrat Sahl bin Sa\'d (RA)',
  ),
  HadithEntry(
    id: 'ramadan_sight_crescent',
    isRamadan: true,
    titleEn: 'Fast on sighting the crescent',
    titleUr: 'Chand dekh kar roza rakho',
    arabic: 'صُومُوا لِرُؤْيَتِهِ وَأَفْطِرُوا لِرُؤْيَتِهِ فَإِنْ غُبِّيَ عَلَيْكُمْ فَأَكْمِلُوا عِدَّةَ شَعْبَانَ ثَلَاثِينَ',
    en:
        'Fast on sighting it (the crescent of Ramadan) and break '
        'the fast on sighting it (the crescent of Shawwal); if it '
        'is obscured from you, complete thirty days of Sha\'ban.',
    ur:
        'Chand dekh kar roza rakho aur chand dekh kar hi iftar '
        '(Eid) karo; agar chand tum par poshida rahe (nazar na '
        'aaye) to Sha\'ban ke tees din poore karo.',
    reference: 'Sahih al-Bukhari 1909 • Sahih Muslim 1081',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'ramadan_do_not_precede',
    isRamadan: true,
    titleEn: 'Do not fast a day or two before Ramadan',
    titleUr: 'Ramadan se ek do din pehle roza na rakho',
    arabic: 'لَا تَقَدَّمُوا رَمَضَانَ بِصَوْمِ يَوْمٍ وَلَا يَوْمَيْنِ إِلَّا رَجُلٌ كَانَ يَصُومُ صَوْمًا فَلْيَصُمْهُ',
    en:
        'Do not precede Ramadan by fasting one or two days before '
        'it, unless a man has a regular fast he keeps; then let '
        'him fast that day.',
    ur:
        'Ramadan se pehle ek ya do din ka roza rakh kar us se aage '
        'na badho, siwaye us shakhs ke jo aam taur par us din roza '
        'rakhta ho; woh us din roza rakh le.',
    reference: 'Sahih al-Bukhari 1914 • Sahih Muslim 1082',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'ramadan_forgetful_eating',
    isRamadan: true,
    titleEn: 'Eating forgetfully while fasting',
    titleUr: 'Bhool kar kha pee lena',
    arabic: 'مَنْ نَسِيَ وَهُوَ صَائِمٌ فَأَكَلَ أَوْ شَرِبَ فَلْيُتِمَّ صَوْمَهُ فَإِنَّمَا أَطْعَمَهُ اللَّهُ وَسَقَاهُ',
    en:
        'Whoever forgets that he is fasting and eats or drinks, '
        'let him complete his fast, for it was Allah who fed him '
        'and gave him drink.',
    ur:
        'Jo bhool jaye ke woh roze se hai aur kha pee le, woh apna '
        'roza poora kare, kyunke use Allah ne khilaya aur pilaya '
        'hai.',
    reference: 'Sahih al-Bukhari 1933 • Sahih Muslim 1155',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'ramadan_sehri_difference',
    isRamadan: true,
    titleEn: 'Sehri distinguishes our fast',
    titleUr: 'Sehri hamare roze ki pehchan hai',
    arabic: 'فَصْلُ مَا بَيْنَ صِيَامِنَا وَصِيَامِ أَهْلِ الْكِتَابِ أَكْلَةُ السَّحَرِ',
    en:
        'The difference between our fasting and the fasting of the '
        'People of the Book is the pre-dawn meal (Sehri).',
    ur:
        'Hamare roze aur Ahl-e-Kitab ke roze ke darmiyan farq '
        'sehri ka khana hai.',
    reference: 'Sahih Muslim 1096',
    narratorEn: 'Narrated by Amr ibn al-As (RA)',
    narratorUr: 'Ravi: Hazrat Amr bin Aas (RA)',
  ),
  HadithEntry(
    id: 'ramadan_iftar_sunset',
    isRamadan: true,
    titleEn: 'Iftar is at sunset',
    titleUr: 'Sooraj ghuroob hote hi iftar ka waqt',
    arabic: 'إِذَا أَقْبَلَ اللَّيْلُ مِنْ هَا هُنَا وَأَدْبَرَ النَّهَارُ مِنْ هَا هُنَا وَغَرَبَتِ الشَّمْسُ فَقَدْ أَفْطَرَ الصَّائِمُ',
    en:
        'When night approaches from this side, day departs from '
        'that side and the sun sets, the fasting person has '
        'reached the time to break his fast.',
    ur:
        'Jab raat is taraf se aa jaye, din us taraf se chala jaye '
        'aur sooraj ghuroob ho jaye, to roze-daar ke iftar ka waqt '
        'aa gaya.',
    reference: 'Sahih al-Bukhari 1954 • Sahih Muslim 1100',
    narratorEn: 'Narrated by Umar ibn al-Khattab (RA)',
    narratorUr: 'Ravi: Hazrat Umar bin Khattab (RA)',
  ),
  HadithEntry(
    id: 'ramadan_bilal_adhan',
    isRamadan: true,
    titleEn: 'The adhan of Bilal and Sehri',
    titleUr: 'Hazrat Bilal ki azan aur sehri',
    arabic: 'لَا يَمْنَعَنَّ أَحَدَكُمْ أَذَانُ بِلَالٍ مِنْ سَحُورِهِ فَإِنَّهُ يُؤَذِّنُ بِلَيْلٍ لِيَرْجِعَ قَائِمَكُمْ وَلِيُنَبِّهَ نَائِمَكُمْ',
    en:
        'Let not the adhan of Bilal stop any of you from his '
        'Sehri, for he calls the adhan at night so that the one '
        'praying may return (to eat) and the one sleeping may wake.',
    ur:
        'Bilal ki azan tum mein se kisi ko sehri se na roke, '
        'kyunke woh raat mein azan dete hain taake namaz padhne '
        'wala (sehri ke liye) wapas aa jaye aur sone wala jaag '
        'jaye.',
    reference: 'Sahih al-Bukhari 621 • Sahih Muslim 1093',
    narratorEn: 'Narrated by Abdullah ibn Masud (RA)',
    narratorUr: 'Ravi: Hazrat Abdullah bin Masood (RA)',
  ),
  HadithEntry(
    id: 'ramadan_itikaf',
    isRamadan: true,
    titleEn: 'Itikaf in the last ten days',
    titleUr: 'Aakhri das dinon mein itikaf',
    arabic: 'كَانَ النَّبِيُّ يَعْتَكِفُ الْعَشْرَ الْأَوَاخِرَ مِنْ رَمَضَانَ حَتَّى تَوَفَّاهُ اللَّهُ ثُمَّ اعْتَكَفَ أَزْوَاجُهُ مِنْ بَعْدِهِ',
    en:
        'The Prophet ﷺ used to observe itikaf in the last ten days '
        'of Ramadan until Allah took him; then his wives observed '
        'itikaf after him.',
    ur:
        'Nabi ﷺ Ramadan ke aakhri das dinon mein itikaf farmate '
        'rahe yahan tak ke Allah ne Aap ko wafat di; phir Aap ki '
        'azwaj-e-mutahharat Aap ke baad itikaf karti raheen.',
    reference: 'Sahih al-Bukhari 2026 • Sahih Muslim 1172',
    narratorEn: 'Narrated by Aisha (RA)',
    narratorUr: 'Ravi: Hazrat Aisha (RA)',
  ),
  HadithEntry(
    id: 'ramadan_last_ten',
    isRamadan: true,
    titleEn: 'The last ten nights',
    titleUr: 'Aakhri das raatein',
    arabic: 'كَانَ النَّبِيُّ إِذَا دَخَلَ الْعَشْرُ شَدَّ مِئْزَرَهُ وَأَحْيَا لَيْلَهُ وَأَيْقَظَ أَهْلَهُ',
    en:
        'When the last ten (nights of Ramadan) began, the Prophet '
        'ﷺ would tighten his waist-wrapper (strive hard in '
        'worship), spend the night in worship and wake his family.',
    ur:
        'Jab (Ramadan ke) aakhri das din shuru hote to Nabi ﷺ '
        'kamar kas lete (ibadat mein khoob mehnat farmate), raat '
        'ibadat mein guzarte aur apne ghar walon ko jagate.',
    reference: 'Sahih al-Bukhari 2024 • Sahih Muslim 1174',
    narratorEn: 'Narrated by Aisha (RA)',
    narratorUr: 'Ravi: Hazrat Aisha (RA)',
  ),
  HadithEntry(
    id: 'ramadan_six_shawwal',
    isRamadan: true,
    titleEn: 'Six fasts of Shawwal',
    titleUr: 'Shawwal ke chhe roze',
    arabic: 'مَنْ صَامَ رَمَضَانَ ثُمَّ أَتْبَعَهُ سِتًّا مِنْ شَوَّالٍ كَانَ كَصِيَامِ الدَّهْرِ',
    en:
        'Whoever fasts Ramadan and then follows it with six days '
        'of Shawwal, it is as if he fasted the whole year.',
    ur:
        'Jo Ramadan ke roze rakhe, phir us ke baad Shawwal ke chhe '
        'roze rakhe, woh aisa hai jaise us ne saara saal roze '
        'rakhe.',
    reference: 'Sahih Muslim 1164',
    narratorEn: 'Narrated by Abu Ayyub al-Ansari (RA)',
    narratorUr: 'Ravi: Hazrat Abu Ayyub Ansari (RA)',
  ),
  HadithEntry(
    id: 'ramadan_to_ramadan',
    isRamadan: true,
    titleEn: 'Ramadan to Ramadan is an expiation',
    titleUr: 'Ramadan se Ramadan tak kaffara hai',
    arabic: 'الصَّلَوَاتُ الْخَمْسُ وَالْجُمُعَةُ إِلَى الْجُمُعَةِ وَرَمَضَانُ إِلَى رَمَضَانَ مُكَفِّرَاتٌ مَا بَيْنَهُنَّ إِذَا اجْتَنَبَ الْكَبَائِرَ',
    en:
        'The five prayers, one Friday to the next Friday, and one '
        'Ramadan to the next Ramadan are expiations for what is '
        'between them, so long as major sins are avoided.',
    ur:
        'Paanch namazein, ek Jumma se doosre Jumma tak aur ek '
        'Ramadan se doosre Ramadan tak, darmiyan ke gunahon ka '
        'kaffara hain, jab kabeera gunahon se bacha jaye.',
    reference: 'Sahih Muslim 233',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
  HadithEntry(
    id: 'ramadan_generosity',
    isRamadan: true,
    titleEn: 'The Prophet\'s generosity in Ramadan',
    titleUr: 'Ramadan mein Nabi ﷺ ki sakhawat',
    arabic: 'كَانَ النَّبِيُّ أَجْوَدَ النَّاسِ بِالْخَيْرِ وَكَانَ أَجْوَدُ مَا يَكُونُ فِي رَمَضَانَ حِينَ يَلْقَاهُ جِبْرِيلُ وَكَانَ جِبْرِيلُ يَلْقَاهُ كُلَّ لَيْلَةٍ فِي رَمَضَانَ حَتَّى يَنْسَلِخَ يَعْرِضُ عَلَيْهِ النَّبِيُّ الْقُرْآنَ فَإِذَا لَقِيَهُ جِبْرِيلُ كَانَ أَجْوَدَ بِالْخَيْرِ مِنَ الرِّيحِ الْمُرْسَلَةِ',
    en:
        'The Prophet ﷺ was the most generous of people in doing '
        'good, and he was most generous in Ramadan when Jibreel '
        'met him. Jibreel met him every night of Ramadan until it '
        'ended, and the Prophet ﷺ recited the Quran to him; when '
        'Jibreel met him, he was more generous in doing good than '
        'the blowing wind.',
    ur:
        'Nabi ﷺ bhalai mein sab logon se zyada sakhi thay, aur '
        'Ramadan mein sab se zyada sakhawat farmate jab Hazrat '
        'Jibreel (AS) Aap se milte. Hazrat Jibreel (AS) Ramadan ki '
        'har raat Aap se milte yahan tak ke Ramadan khatam ho '
        'jata, aur Nabi ﷺ unhein Quran sunate; jab Hazrat Jibreel '
        '(AS) Aap se milte to Aap bhalai mein tez hawa se bhi '
        'zyada sakhi ho jate.',
    reference: 'Sahih al-Bukhari 1902 • Sahih Muslim 2308',
    narratorEn: 'Narrated by Ibn Abbas (RA)',
    narratorUr: 'Ravi: Hazrat Ibn Abbas (RA)',
  ),
  HadithEntry(
    id: 'ramadan_taraweeh_congregation',
    isRamadan: true,
    titleEn: 'Taraweeh in congregation',
    titleUr: 'Jamaat ke saath Taraweeh',
    arabic: 'أَمَّا بَعْدُ فَإِنَّهُ لَمْ يَخْفَ عَلَيَّ مَكَانُكُمْ وَلَكِنِّي خَشِيتُ أَنْ تُفْرَضَ عَلَيْكُمْ فَتَعْجِزُوا عَنْهَا',
    en:
        'In Ramadan the Prophet ﷺ prayed in the mosque at night '
        'and people prayed behind him; on the fourth night he did '
        'not come out, and in the morning he said: "Your presence '
        'was not hidden from me, but I feared that it (this night '
        'prayer) might be made obligatory upon you and you would '
        'be unable to do it."',
    ur:
        'Ramadan mein Nabi ﷺ ne raat ko masjid mein namaz padhi '
        'aur logon ne Aap ke peeche namaz padhi; chauthi raat Aap '
        'bahar na aaye, aur subah farmaya: "Tumhari maujoodgi mujh '
        'se poshida nahi thi, lekin mujhe andesha hua ke yeh '
        '(raat ki namaz) tum par farz kar di jayegi aur tum use '
        'ada na kar sako ge."',
    reference: 'Sahih al-Bukhari 2012 • Sahih Muslim 761',
    narratorEn: 'Narrated by Aisha (RA)',
    narratorUr: 'Ravi: Hazrat Aisha (RA)',
  ),
  HadithEntry(
    id: 'ramadan_two_eid_months',
    isRamadan: true,
    titleEn: 'The two months of Eid do not decrease',
    titleUr: 'Eid ke do mahine kam nahi hote',
    arabic:
        'شَهْرَانِ لَا يَنْقُصَانِ شَهْرَا عِيدٍ رَمَضَانُ وَذُو الْحِجَّةِ',
    en:
        'Two months do not decrease (in reward): the two months '
        'of Eid, Ramadan and Dhul-Hijjah.',
    ur:
        'Do mahine (sawab mein) kam nahi hote: Eid ke do mahine, '
        'Ramadan aur Zul-Hajj.',
    reference: 'Sahih al-Bukhari 1912 • Sahih Muslim 1089',
    narratorEn: 'Narrated by Abu Bakra (RA)',
    narratorUr: 'Ravi: Hazrat Abu Bakra (RA)',
  ),
  HadithEntry(
    id: 'ramadan_deceased_fast',
    isRamadan: true,
    titleEn: 'Fasts owed by one who died',
    titleUr: 'Marne wale ke zimme roze',
    arabic: 'مَنْ مَاتَ وَعَلَيْهِ صِيَامٌ صَامَ عَنْهُ وَلِيُّهُ',
    en:
        'Whoever dies while fasts are still owed by him, his '
        'guardian (heir) should fast on his behalf.',
    ur:
        'Jo shakhs is haal mein mar jaye ke us ke zimme roze hon, '
        'us ka wali (waris) us ki taraf se roze rakhe.',
    reference: 'Sahih al-Bukhari 1952 • Sahih Muslim 1147',
    narratorEn: 'Narrated by Aisha (RA)',
    narratorUr: 'Ravi: Hazrat Aisha (RA)',
  ),
  HadithEntry(
    id: 'ramadan_fast_for_allah',
    isRamadan: true,
    titleEn: 'One day of fasting for Allah',
    titleUr: 'Allah ke liye ek din ka roza',
    arabic: 'مَنْ صَامَ يَوْمًا فِي سَبِيلِ اللَّهِ بَعَّدَ اللَّهُ وَجْهَهُ عَنِ النَّارِ سَبْعِينَ خَرِيفًا',
    en:
        'Whoever fasts one day in the path of Allah, Allah will '
        'distance his face from the Fire by seventy years.',
    ur:
        'Jo shakhs Allah ki raah mein ek din roza rakhe, Allah us '
        'ke chehre ko Aag se sattar saal ki doori par kar dega.',
    reference: 'Sahih al-Bukhari 2840 • Sahih Muslim 1153',
    narratorEn: 'Narrated by Abu Sa\'id al-Khudri (RA)',
    narratorUr: 'Ravi: Hazrat Abu Saeed Khudri (RA)',
  ),
  HadithEntry(
    id: 'ramadan_only_complete_month',
    isRamadan: true,
    titleEn: 'A complete month only in Ramadan; most in Sha\'ban',
    titleUr: 'Poora mahina sirf Ramadan; Sha\'ban mein sab se zyada roze',
    arabic: 'فَمَا رَأَيْتُ رَسُولَ اللَّهِ اسْتَكْمَلَ صِيَامَ شَهْرٍ إِلَّا رَمَضَانَ وَمَا رَأَيْتُهُ أَكْثَرَ صِيَامًا مِنْهُ فِي شَعْبَانَ',
    en:
        'I never saw the Messenger of Allah ﷺ complete the '
        'fasting of a whole month except Ramadan, and I never saw '
        'him fast more in any month than in Sha\'ban.',
    ur:
        'Main ne Rasool Allah ﷺ ko kabhi kisi mahine ke roze '
        'poore karte nahi dekha siwaye Ramadan ke, aur main ne '
        'Aap ko kisi mahine mein Sha\'ban se zyada roze rakhte '
        'nahi dekha.',
    reference: 'Sahih al-Bukhari 1969 • Sahih Muslim 1156',
    narratorEn: 'Narrated by Aisha (RA)',
    narratorUr: 'Ravi: Hazrat Aisha (RA)',
  ),
  HadithEntry(
    id: 'ramadan_best_fast_muharram',
    isRamadan: true,
    titleEn: 'Best fasting after Ramadan: Muharram',
    titleUr: 'Ramadan ke baad behtareen roze Muharram mein',
    arabic: 'أَفْضَلُ الصِّيَامِ بَعْدَ رَمَضَانَ شَهْرُ اللَّهِ الْمُحَرَّمُ وَأَفْضَلُ الصَّلَاةِ بَعْدَ الْفَرِيضَةِ صَلَاةُ اللَّيْلِ',
    en:
        'The best fasting after Ramadan is in Allah\'s month '
        'al-Muharram, and the best prayer after the obligatory '
        'prayer is the night prayer.',
    ur:
        'Ramadan ke baad sab se behtar roze Allah ke mahine '
        'Muharram mein hain, aur farz namaz ke baad sab se behtar '
        'namaz raat ki namaz hai.',
    reference: 'Sahih Muslim 1163',
    narratorEn: 'Narrated by Abu Hurairah (RA)',
    narratorUr: 'Ravi: Hazrat Abu Hurairah (RA)',
  ),
];

/// Quran ki ayat — hadith NAHI, alag label ke sath dikhai jati hai.
const ramadanAyat = HadithEntry(
  id: 'ramadan_ayat_baqarah_185',
  isRamadan: true,
  isQuranVerse: true,
  titleEn: 'The month the Quran was revealed',
  titleUr: 'Quran nazil hone ka mahina',
  arabic: 'شَهْرُ رَمَضَانَ الَّذِي أُنزِلَ فِيهِ الْقُرْآنُ هُدًى لِلنَّاسِ وَبَيِّنَاتٍ مِنَ الْهُدَىٰ وَالْفُرْقَانِ',
  en:
      'The month of Ramadan in which the Quran was revealed, a '
      'guidance for mankind and clear proofs of guidance and the '
      'criterion (between right and wrong).',
  ur:
      'Ramadan woh mahina hai jis mein Quran nazil kiya gaya, jo '
      'logon ke liye hidayat hai aur hidayat aur haq-o-batil mein '
      'farq karne wali wazeh nishaniyan rakhta hai.',
  reference: 'Quran — Surah Al-Baqarah 2:185',
  narratorEn: 'Quranic verse (not a hadith)',
  narratorUr: 'Quran ki ayat hai (hadith nahi)',
);

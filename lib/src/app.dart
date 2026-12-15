import 'dart:async';
import 'dart:ui' as ui;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import 'cities.dart';
import 'design.dart';
import 'device.dart';
import 'notifications.dart';
import 'prayer_logic.dart';
import 'quran_api.dart';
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
        'Quran text & translations: AlQuran Cloud (alquran.cloud) — '
        'Arabic Uthmani, Urdu (Jalandhry), English (Saheeh International). '
        'Prayer times calculated on-device. Hijri date is tabular and may '
        'differ by one day from local moon sighting.',
    'retry': 'Retry',
    'loadError':
        'Could not load. Check internet and retry. Surahs you have opened '
        'before work offline.',
    'ayahs': 'ayahs',
    'useGps': 'Use my GPS location',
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
        'Quran ka text aur tarjumay: AlQuran Cloud (alquran.cloud) — '
        'Arabic Uthmani, Urdu (Jalandhry), English (Saheeh International). '
        'Namaz ke waqt phone par hi calculate hote hain. Hijri tareekh '
        'hisabi hai, chand dekhne se ek din ka farq ho sakta hai.',
    'retry': 'Dobara koshish karein',
    'loadError':
        'Load nahi ho saka. Internet check kar ke dobara koshish karein. '
        'Jo surah pehle khul chuki hai woh offline bhi chalegi.',
    'ayahs': 'ayaat',
    'useGps': 'Meri GPS location use karein',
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
      _strings[store.language]?[key] ?? _strings['en']![key] ?? key;

  Future<void> _refreshAlarms() async {
    await store.save();
    await widget.notifications.scheduleAll(store);
    if (mounted) setState(() {});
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
      home: Builder(
        builder: (context) => store.onboarded ? _shell() : _onboarding(context),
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
                  selected: {store.language},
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
      _HomePage(store: store, t: t),
      _QuranPage(store: store, t: t, onChanged: _refreshAlarms),
      _SettingsPage(
        store: store,
        t: t,
        device: _device,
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
  const _HomePage({required this.store, required this.t});
  final AppStore store;
  final String Function(String) t;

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
          const SizedBox(height: 6),
          Text(
            '${DateFormat.yMMMMEEEEd().format(localNow)}  •  ${hijri.label}',
            style: const TextStyle(color: HW.cream),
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
                  sub: ramadan
                      ? '${t('sehriWake')}: ${fmt(today.sehriWakeAlarm)}'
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

// ---------------- Quran ----------------
class _QuranPage extends StatefulWidget {
  const _QuranPage({
    required this.store,
    required this.t,
    required this.onChanged,
  });
  final AppStore store;
  final String Function(String) t;
  final Future<void> Function() onChanged;

  @override
  State<_QuranPage> createState() => _QuranPageState();
}

class _QuranPageState extends State<_QuranPage> {
  late Future<List<SurahMeta>> _future;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = QuranApi(widget.store).surahList();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: TextField(
              style: const TextStyle(color: HW.cream),
              decoration: InputDecoration(
                hintText: t('searchSurah'),
                hintStyle: const TextStyle(color: HW.gold),
                prefixIcon: const Icon(Icons.search, color: HW.gold),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.08),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(HW.radiusSmall),
                  borderSide: BorderSide(
                    color: HW.gold.withValues(alpha: 0.5),
                    width: 0.8,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(HW.radiusSmall),
                  borderSide: const BorderSide(color: HW.coral),
                ),
              ),
              onChanged: (v) => setState(() => _query = v.toLowerCase()),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<SurahMeta>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            t('loadError'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: HW.cream),
                          ),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: () => setState(() {
                              _future = QuranApi(widget.store).surahList();
                            }),
                            child: Text(t('retry')),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                final all = snap.data!;
                final list = all
                    .where(
                      (s) =>
                          _query.isEmpty ||
                          s.englishName.toLowerCase().contains(_query) ||
                          s.number.toString() == _query,
                    )
                    .toList();
                return ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final s = list[i];
                    return GlassCard(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 5,
                      ),
                      padding: EdgeInsets.zero,
                      radius: HW.radiusSmall,
                      child: ListTile(
                        leading: StarBadge(label: '${s.number}'),
                        title: Text(
                          s.englishName,
                          style: const TextStyle(color: HW.cream),
                        ),
                        subtitle: Text(
                          '${s.ayahCount} ${t('ayahs')} • ${s.revelation}',
                          style: const TextStyle(color: HW.gold),
                        ),
                        trailing: Text(
                          s.arabicName,
                          style: const TextStyle(
                            color: HW.paleGold,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => _SurahPage(
                                store: widget.store,
                                t: t,
                                meta: s,
                                onChanged: widget.onChanged,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SurahPage extends StatefulWidget {
  const _SurahPage({
    required this.store,
    required this.t,
    required this.meta,
    required this.onChanged,
  });
  final AppStore store;
  final String Function(String) t;
  final SurahMeta meta;
  final Future<void> Function() onChanged;

  @override
  State<_SurahPage> createState() => _SurahPageState();
}

class _SurahPageState extends State<_SurahPage> {
  late Future<List<Ayah>> _future;

  @override
  void initState() {
    super.initState();
    _future = QuranApi(widget.store).surah(widget.meta.number);
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final store = widget.store;
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.meta.number}. ${widget.meta.englishName}'),
      ),
      body: SkyBackground(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: MihrabHeader(
                arabicName: widget.meta.arabicName,
                englishName:
                    '${widget.meta.number}. ${widget.meta.englishName}',
                subtitle:
                    '${widget.meta.ayahCount} ${t('ayahs')} • '
                    '${widget.meta.revelation}',
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Text(
                    t('translation'),
                    style: const TextStyle(color: HW.gold),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SegmentedButton<String>(
                      segments: [
                        ButtonSegment(value: 'urdu', label: Text(t('urdu'))),
                        ButtonSegment(
                          value: 'english',
                          label: Text(t('english')),
                        ),
                        ButtonSegment(value: 'both', label: Text(t('both'))),
                        ButtonSegment(value: 'none', label: Text(t('none'))),
                      ],
                      selected: {store.translation},
                      onSelectionChanged: (s) async {
                        store.translation = s.first;
                        await widget.onChanged();
                        if (mounted) setState(() {});
                      },
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Ayah>>(
                future: _future,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snap.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              t('loadError'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: HW.cream),
                            ),
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed: () => setState(() {
                                _future = QuranApi(store)
                                    .surah(widget.meta.number);
                              }),
                              child: Text(t('retry')),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  final ayahs = snap.data!;
                  return Container(
                    margin: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(HW.radius),
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [HW.parchment, HW.parchmentDeep],
                      ),
                      border: Border.all(
                        color: HW.gold.withValues(alpha: 0.7),
                        width: 0.9,
                      ),
                    ),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(14),
                      itemCount: ayahs.length,
                      itemBuilder: (context, i) {
                        final a = ayahs[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: HW.cream.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(HW.radiusSmall),
                            border: Border.all(
                              color: HW.gold.withValues(alpha: 0.55),
                              width: 0.8,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: StarBadge(
                                    label: '${a.numberInSurah}',
                                    size: 34,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  a.arabic,
                                  textAlign: TextAlign.right,
                                  textDirection: ui.TextDirection.rtl,
                                  style: const TextStyle(
                                    color: HW.ink,
                                    fontSize: 29,
                                    fontWeight: FontWeight.w600,
                                    height: 2.0,
                                  ),
                                ),
                                if (store.translation == 'urdu' ||
                                    store.translation == 'both') ...[
                                  const SizedBox(height: 10),
                                  Text(
                                    a.urdu,
                                    textAlign: TextAlign.right,
                                    textDirection: ui.TextDirection.rtl,
                                    style: const TextStyle(
                                      color: HW.urduInk,
                                      fontSize: 19,
                                      height: 1.8,
                                    ),
                                  ),
                                ],
                                if (store.translation == 'english' ||
                                    store.translation == 'both') ...[
                                  const SizedBox(height: 10),
                                  Text(
                                    a.english,
                                    style: const TextStyle(
                                      color: HW.englishInk,
                                      fontSize: 16,
                                      height: 1.55,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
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
class _SettingsPage extends StatelessWidget {
  const _SettingsPage({
    required this.store,
    required this.t,
    required this.device,
    required this.onChanged,
  });
  final AppStore store;
  final String Function(String) t;
  final DeviceService device;
  final Future<void> Function() onChanged;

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
                        style: const TextStyle(
                          color: HW.cream,
                          height: 1.45,
                        ),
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
          _dropdown(
            label: t('translation'),
            value: store.translation,
            items: {
              'urdu': t('urdu'),
              'english': t('english'),
              'both': t('both'),
              'none': t('none'),
            },
            onChanged: (v) async {
              store.translation = v;
              await onChanged();
            },
          ),
          _dropdown(
            label: t('language'),
            value: store.language,
            items: const {'en': 'English', 'ur': 'Roman Urdu'},
            onChanged: (v) async {
              store.language = v;
              await onChanged();
            },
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

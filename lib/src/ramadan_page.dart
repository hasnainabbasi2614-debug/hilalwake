import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import 'design.dart';
import 'device.dart';
import 'languages.dart';
import 'nafl_page.dart';
import 'prayer_logic.dart';
import 'quran_api.dart';
import 'store.dart';

typedef Translate = String Function(String key);

/// Sehri wake-up alarm control: on/off + preset chips + custom slider,
/// always showing the actual clock time the alarm will ring.
/// Used at the top of the Ramadan tab and in Settings (always visible,
/// even when Ramadan mode is off).
class SehriAlarmControl extends StatelessWidget {
  const SehriAlarmControl({
    super.key,
    required this.store,
    required this.t,
    required this.onChanged,
  });
  final AppStore store;
  final Translate t;
  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context) {
    final city = store.city;
    final today = prayersFor(
      city,
      DateTime.now().toUtc(),
      store.method,
      store.madhab,
    );
    final fmt = DateFormat.jm();
    final alarmAt = today.sehriWakeAlarmAt(
      clampSehriWakeMinutes(store.sehriWakeMinutes),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          secondary: const Icon(Icons.alarm, color: HW.primary),
          title: Text(
            t('sehriWakeSetting'),
            style: const TextStyle(color: HW.ink, fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            '${t('sehriWakeSub')}\n'
            '${t('sehriAlarmAt')}: ${fmt.format(alarmAt)} '
            '(${store.sehriWakeMinutes} ${t('minutesBefore')})',
            style: const TextStyle(color: HW.muted),
          ),
          value: store.sehriWakeEnabled,
          activeThumbColor: HW.primary,
          activeTrackColor: HW.surfaceSoft,
          onChanged: (v) async {
            store.sehriWakeEnabled = v;
            await onChanged();
          },
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Wrap(
            spacing: 8,
            children: [
              for (final minutes in sehriWakeMinuteOptions)
                ChoiceChip(
                  label: Text('$minutes min'),
                  selected: store.sehriWakeMinutes == minutes,
                  selectedColor: HW.primary,
                  backgroundColor: HW.surface,
                  side: const BorderSide(color: HW.border),
                  labelStyle: TextStyle(
                    color: store.sehriWakeMinutes == minutes
                        ? Colors.white
                        : HW.ink,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: store.sehriWakeEnabled
                      ? (_) async {
                          store.sehriWakeMinutes = minutes;
                          await onChanged();
                        }
                      : null,
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${t('customMinutes')}: ${store.sehriWakeMinutes} min',
                style: const TextStyle(color: HW.ink),
              ),
              Slider(
                value: clampSehriWakeMinutes(store.sehriWakeMinutes).toDouble(),
                min: sehriWakeMinMinutes.toDouble(),
                max: sehriWakeMaxMinutes.toDouble(),
                divisions: (sehriWakeMaxMinutes - sehriWakeMinMinutes) ~/ 5,
                activeColor: HW.primary,
                inactiveColor: HW.border,
                label: '${store.sehriWakeMinutes} min',
                onChanged: store.sehriWakeEnabled
                    ? (v) async {
                        store.sehriWakeMinutes = clampSehriWakeMinutes(
                          (v / 5).round() * 5,
                        );
                        await onChanged();
                      }
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Unique Ramadan tab: mode, Sehri/Iftar alarms, countdown, 30-day
/// Sehri/Iftar list, roza tracker, Taraweeh + Laylatul Qadr reminders,
/// authentic duas, and a daily Quran goal.
class RamadanPage extends StatefulWidget {
  const RamadanPage({
    super.key,
    required this.store,
    required this.t,
    required this.onChanged,
  });
  final AppStore store;
  final Translate t;
  final Future<void> Function() onChanged;

  @override
  State<RamadanPage> createState() => _RamadanPageState();
}

class _RamadanPageState extends State<RamadanPage> {
  AppStore get store => widget.store;
  Translate get t => widget.t;

  /// Local bilingual helper for new section headers (app.dart strings
  /// untouched): Roman Urdu when Urdu is chosen, English otherwise.
  String _l(String en, String ur) => store.language == 'ur' ? ur : en;

  Future<void> _changed() async {
    await widget.onChanged();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final city = store.city;
    final now = DateTime.now().toUtc();
    final location = tz.getLocation(city.timeZone);
    final localNow = tz.TZDateTime.from(now, location);
    final hijri = hijriFromGregorian(
      localNow.year,
      localNow.month,
      localNow.day,
    );
    final ramadanActive = isRamadanDay(
      store.ramadanMode,
      localNow.year,
      localNow.month,
      localNow.day,
    );
    final today = prayersFor(city, now, store.method, store.madhab);
    final fmt = DateFormat.jm();
    final daysLeft = daysUntilRamadan(hijri);
    final dayNumber = ramadanDayNumber(hijri);
    final trackerYear = trackedRamadanYear(hijri);
    store.ensureQuranGoalDay(
      '${localNow.year}-${localNow.month}-${localNow.day}',
    );

    // 30-day Sehri/Iftar list: from today in Ramadan, otherwise from
    // the estimated 1 Ramadan.
    final listStart = ramadanActive || dayNumber != null
        ? now
        : now.add(Duration(days: daysLeft));

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          FadeSlideIn(
            child: ScreenTitle(
              title: t('ramadanTab'),
              icon: Icons.nightlight_round,
              subtitle: store.language == 'ur' ? hijri.labelUrdu : hijri.label,
            ),
          ),
          const SizedBox(height: 8),
          // 1) Ramadan status / countdown + aaj ki Sehri/Iftar
          SectionHeader(
            _l('Ramadan status', 'Ramadan ki halat'),
            icon: Icons.nightlight_round,
          ),
          // Countdown / current day
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dayNumber != null
                      ? '${t('ramadanDay')} $dayNumber / 30'
                      : '$daysLeft ${t('daysUntilRamadan')}',
                  style: const TextStyle(
                    color: HW.ink,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                GoldProgressBar(
                  value: dayNumber != null
                      ? dayNumber / 30
                      : (1 - daysLeft / 354).clamp(0.0, 1.0),
                ),
                const SizedBox(height: 4),
                Text(
                  t('moonSightingNote'),
                  style: const TextStyle(color: HW.muted, fontSize: 12),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 18,
                  runSpacing: 4,
                  children: [
                    Text(
                      '${t('sehriEnd')}: ${fmt.format(today.sehriEnd)}',
                      style: const TextStyle(
                        color: HW.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${t('iftar')}: ${fmt.format(today.iftar)}',
                      style: const TextStyle(
                        color: HW.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // 2) Sehri Alarm + Iftar Azan settings
          SectionHeader(t('sectionAlarms'), icon: Icons.alarm),
          // Sehri alarm FIRST, big and obvious.
          GlassCard(
            padding: EdgeInsets.zero,
            child: SehriAlarmControl(store: store, t: t, onChanged: _changed),
          ),
          const SizedBox(height: 12),
          GlassCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.wb_twilight, color: HW.accent),
                  title: Text(
                    t('iftarAzan'),
                    style: const TextStyle(color: HW.ink),
                  ),
                  subtitle: Text(
                    '${t('iftar')}: ${fmt.format(today.iftar)}',
                    style: const TextStyle(color: HW.muted),
                  ),
                  value: store.iftarAzanEnabled,
                  activeThumbColor: HW.primary,
                  activeTrackColor: HW.surfaceSoft,
                  onChanged: (v) async {
                    store.iftarAzanEnabled = v;
                    await _changed();
                  },
                ),
                const Divider(
                  color: HW.border,
                  height: 1,
                  indent: 20,
                  endIndent: 20,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_month, color: HW.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${t('ramadanMode')}: '
                          '${ramadanActive ? t('on') : t('off')}',
                          style: const TextStyle(color: HW.ink),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                  child: SegmentedButton<String>(
                    showSelectedIcon: false,
                    style: SegmentedButton.styleFrom(
                      backgroundColor: HW.surface,
                      foregroundColor: HW.ink,
                      selectedBackgroundColor: HW.primary,
                      selectedForegroundColor: Colors.white,
                      side: const BorderSide(color: HW.border),
                      textStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                    ),
                    segments: [
                      ButtonSegment(value: 'auto', label: Text(t('auto'))),
                      ButtonSegment(value: 'on', label: Text(t('on'))),
                      ButtonSegment(value: 'off', label: Text(t('off'))),
                    ],
                    selected: {store.ramadanMode},
                    onSelectionChanged: (s) async {
                      store.ramadanMode = s.first;
                      await _changed();
                    },
                  ),
                ),
              ],
            ),
          ),
          // Taraweeh + Laylatul Qadr reminders (alarms ke sath ek jagah)
          const SizedBox(height: 12),
          GlassCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.mosque, color: HW.primary),
                  title: Text(
                    t('taraweehReminder'),
                    style: const TextStyle(color: HW.ink),
                  ),
                  subtitle: Text(
                    '${store.taraweehDelayMinutes} ${t('minutesAfterIsha')}',
                    style: const TextStyle(color: HW.muted),
                  ),
                  value: store.taraweehEnabled,
                  activeThumbColor: HW.primary,
                  activeTrackColor: HW.surfaceSoft,
                  onChanged: (v) async {
                    store.taraweehEnabled = v;
                    await _changed();
                  },
                ),
                if (store.taraweehEnabled)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: Wrap(
                      spacing: 8,
                      children: [
                        for (final minutes in const [0, 15, 30, 45, 60, 90])
                          ChoiceChip(
                            label: Text('$minutes min'),
                            selected: store.taraweehDelayMinutes == minutes,
                            selectedColor: HW.primary,
                            backgroundColor: HW.surface,
                            side: const BorderSide(color: HW.border),
                            labelStyle: TextStyle(
                              color: store.taraweehDelayMinutes == minutes
                                  ? Colors.white
                                  : HW.ink,
                              fontWeight: FontWeight.w600,
                            ),
                            onSelected: (_) async {
                              store.taraweehDelayMinutes = minutes;
                              await _changed();
                            },
                          ),
                      ],
                    ),
                  ),
                const Divider(
                  color: HW.border,
                  height: 1,
                  indent: 20,
                  endIndent: 20,
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.star, color: HW.accent),
                  title: Text(
                    t('laylatulQadr'),
                    style: const TextStyle(color: HW.ink),
                  ),
                  subtitle: Text(
                    t('laylatulQadrSub'),
                    style: const TextStyle(color: HW.muted, fontSize: 12),
                  ),
                  value: store.laylatulQadrReminder,
                  activeThumbColor: HW.primary,
                  activeTrackColor: HW.surfaceSoft,
                  onChanged: (v) async {
                    store.laylatulQadrReminder = v;
                    await _changed();
                  },
                ),
              ],
            ),
          ),
          // 3) Sehri ki Dua (niyyat)
          SectionHeader(t('sehriDuaTitle'), icon: Icons.wb_twilight),
          _SehriDuaCard(t: t),
          // 4) Iftar ki Dua (har fiqh ki, madhab picker ke sath)
          SectionHeader(
            t('iftarDuaTitle'),
            icon: Icons.volunteer_activism_outlined,
          ),
          _IftarDuasCard(store: store, t: t),
          // 5) Hadith — roz ek + mustanad ahadith ki list
          SectionHeader(
            _l('Hadith of the day', 'Aaj ki hadith'),
            icon: Icons.menu_book_outlined,
          ),
          _HadithSection(store: store, localNow: localNow),
          // 6) Roza tracker
          SectionHeader(t('rozaTracker'), icon: Icons.check_circle_outline),
          // Roza tracker
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${t('rozaTracker')} — '
                  '${store.rozaCount(trackerYear)} / 30',
                  style: const TextStyle(
                    color: HW.ink,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  t('rozaTrackerSub'),
                  style: const TextStyle(color: HW.muted, fontSize: 12),
                ),
                const SizedBox(height: 10),
                GoldProgressBar(value: store.rozaCount(trackerYear) / 30),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var day = 1; day <= 30; day++)
                      FilterChip(
                        label: Text('$day'),
                        selected: store.rozaMarked(trackerYear, day),
                        selectedColor: HW.primary,
                        backgroundColor: HW.surface,
                        checkmarkColor: Colors.white,
                        side: const BorderSide(color: HW.border),
                        labelStyle: TextStyle(
                          color: store.rozaMarked(trackerYear, day)
                              ? Colors.white
                              : HW.ink,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) async {
                          await store.toggleRoza(trackerYear, day);
                          await _changed();
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
          // 7) Nafli Roze (+ Premium)
          SectionHeader(t('naflTitle'), icon: Icons.wb_sunny_outlined),
          // Nafli Roze: free list/virtues, premium tracker etc.
          NaflSection(store: store, t: t, onChanged: _changed),
          // 8) 30 din ki Sehri/Iftar list
          SectionHeader(t('thirtyDays'), icon: Icons.calendar_month),
          // 30-day Sehri/Iftar list
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < 30; i++)
                  _dayRow(listStart.add(Duration(days: i)), fmt, location),
              ],
            ),
          ),
          // 9) Quran daily goal
          SectionHeader(t('quranGoal'), icon: Icons.auto_stories_outlined),
          // Daily Quran goal
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${store.quranPagesReadToday} / '
                  '${store.quranDailyGoalPages} ${t('pagesToday')}',
                  style: const TextStyle(
                    color: HW.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: store.quranDailyGoalPages == 0
                      ? 0
                      : (store.quranPagesReadToday / store.quranDailyGoalPages)
                            .clamp(0.0, 1.0),
                  color: HW.primary,
                  backgroundColor: HW.surfaceSoft,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final pages in const [1, 2, 5, 10, 20])
                      ChoiceChip(
                        label: Text('$pages'),
                        selected: store.quranDailyGoalPages == pages,
                        selectedColor: HW.primary,
                        backgroundColor: HW.surface,
                        side: const BorderSide(color: HW.border),
                        labelStyle: TextStyle(
                          color: store.quranDailyGoalPages == pages
                              ? Colors.white
                              : HW.ink,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) async {
                          store.quranDailyGoalPages = pages;
                          await _changed();
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dayRow(DateTime instant, DateFormat fmt, tz.Location location) {
    final day = prayersFor(store.city, instant, store.method, store.madhab);
    final local = tz.TZDateTime.from(instant.toUtc(), location);
    final hijri = hijriFromGregorian(local.year, local.month, local.day);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              '${DateFormat.MMMd().format(local)} • ${hijri.label}',
              style: const TextStyle(
                color: HW.ink,
                fontSize: 12.5,
                height: 1.35,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${t('sehriEnd')} ${fmt.format(day.sehriEnd)}',
              style: const TextStyle(
                color: HW.primary,
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
                height: 1.35,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${t('iftar')} ${fmt.format(day.iftar)}',
              style: const TextStyle(
                color: HW.accent,
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// App-language picker: every Quran-translation language (live editions
/// list, cached, curated fallback). Selecting one sets both the app
/// language and the Quran translation edition for that language.
class LanguagePickerPage extends StatefulWidget {
  const LanguagePickerPage({
    super.key,
    required this.store,
    required this.t,
    required this.onChanged,
  });
  final AppStore store;
  final Translate t;
  final Future<void> Function() onChanged;

  @override
  State<LanguagePickerPage> createState() => _LanguagePickerPageState();
}

class _LanguagePickerPageState extends State<LanguagePickerPage> {
  late Future<List<TranslationEdition>> _future;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = QuranApi(widget.store).translationEditions();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final store = widget.store;
    return Scaffold(
      appBar: AppBar(title: Text(t('language'))),
      body: SkyBackground(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Text(
                t('languageNote'),
                style: const TextStyle(color: HW.muted, fontSize: 12),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: TextField(
                style: const TextStyle(color: HW.ink),
                cursorColor: HW.primary,
                decoration: InputDecoration(
                  hintText: t('searchTranslation'),
                  hintStyle: const TextStyle(color: HW.muted),
                  prefixIcon: const Icon(Icons.search, color: HW.muted),
                  filled: true,
                  fillColor: HW.surface,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(HW.radiusSmall),
                    borderSide: const BorderSide(color: HW.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(HW.radiusSmall),
                    borderSide: const BorderSide(color: HW.primary, width: 1.4),
                  ),
                ),
                onChanged: (v) => setState(() => _query = v.toLowerCase()),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<TranslationEdition>>(
                future: _future,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return LoadingState(label: t('loading'));
                  }
                  final choices =
                      languageChoicesFromEditions(
                            snap.data ?? fallbackTranslationEditions,
                          )
                          .where(
                            (c) =>
                                _query.isEmpty ||
                                c.name.toLowerCase().contains(_query) ||
                                c.code.contains(_query),
                          )
                          .toList();
                  if (choices.isEmpty) {
                    return EmptyState(
                      icon: Icons.search_off,
                      message: t('noResults'),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.only(bottom: 14),
                    itemCount: choices.length,
                    itemBuilder: (context, i) {
                      final c = choices[i];
                      final selected = store.language == c.code;
                      return GlassCard(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        padding: EdgeInsets.zero,
                        radius: HW.radiusSmall,
                        child: ListTile(
                          leading: Icon(
                            selected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                            color: selected ? HW.primary : HW.muted,
                          ),
                          title: Text(
                            c.name,
                            style: const TextStyle(color: HW.ink),
                          ),
                          subtitle: Text(
                            c.hasCoreUi
                                ? t('coreUiNote')
                                : t('translationOnlyNote'),
                            style: const TextStyle(
                              color: HW.muted,
                              fontSize: 12,
                            ),
                          ),
                          onTap: () async {
                            store.language = c.code;
                            store.translationEdition = c.edition.identifier;
                            store.translationEditionName =
                                c.edition.displayName;
                            store.translationOn = true;
                            await widget.onChanged();
                            if (context.mounted) Navigator.of(context).pop();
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
      ),
    );
  }
}

/// Small home-page card inviting the user to pin the widget.
///
/// Layout note (18 Dec bug): pehle ye ListTile tha jiss ke trailing
/// mein lamba FilledButton ("Add widget to home screen") tha — button
/// ne title/subtitle ko itna squeeze kiya ke text ek tang column
/// mein harf-ba-harf girne laga aur card poori screen jitna lamba
/// ho gaya. Ab saaf Column hai: icon+title+subtitle ek Row mein
/// (text Expanded), button neeche full-width. Chhoti screen (320dp)
/// aur baray font scale par bhi koi squeeze/overflow nahi.
class WidgetInviteCard extends StatelessWidget {
  const WidgetInviteCard({super.key, required this.t, required this.onChanged});
  final Translate t;
  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const IconBadge(Icons.widgets, size: 48),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t('widgetTitle'), style: HW.cardTitle),
                    const SizedBox(height: 3),
                    Text(
                      t('widgetSub'),
                      style: const TextStyle(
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
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: HW.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 14),
            ),
            icon: const Icon(Icons.add_to_home_screen, size: 20),
            label: Text(t('widgetAdd'), textAlign: TextAlign.center),
            onPressed: () async {
              await onChanged();
              final pinned = await DeviceService().requestPinWidget();
              if (!pinned && context.mounted) {
                await showDialog<void>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    backgroundColor: HW.surface,
                    title: Text(
                      t('widgetTitle'),
                      style: const TextStyle(color: HW.ink),
                    ),
                    content: Text(
                      t('widgetSteps'),
                      style: const TextStyle(color: HW.ink, height: 1.45),
                    ),
                    actions: [
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: HW.primary,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        child: Text(t('close')),
                      ),
                    ],
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

/// Ek dua: Arabic + tarjuma (tarjuma app.dart strings se).
class _DuaText {
  const _DuaText(this.arabic, this.meaningKey);
  final String arabic;
  final String meaningKey;
}

/// Ek fiqh ki iftar duayein + hawala/sehat note.
/// Jhooti nisbat nahi: jo mushtarak hai woh mushtarak likha hai,
/// ziyadti walay alfaaz fiqh kitabon ke hawale se hain, hadith keh
/// kar nahi diye gaye (tafseel har note mein hai).
class _MadhabDuas {
  const _MadhabDuas({
    required this.id,
    required this.nameKey,
    required this.duas,
    required this.sourceKey,
  });
  final String id;
  final String nameKey;
  final List<_DuaText> duas;
  final String sourceKey;
}

const _dhahaba = _DuaText(
  'ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ',
  'duaDhahabaMeaning',
);
const _lakaSumtu = _DuaText(
  'اللَّهُمَّ لَكَ صُمْتُ وَعَلَى رِزْقِكَ أَفْطَرْتُ',
  'duaLakaSumtuMeaning',
);

const _madhabDuas = <_MadhabDuas>[
  _MadhabDuas(
    id: 'hanafi',
    nameKey: 'duaHanafi',
    duas: [
      _DuaText(
        'اللَّهُمَّ لَكَ صُمْتُ وَبِكَ آمَنْتُ وَعَلَيْكَ تَوَكَّلْتُ '
            'وَعَلَى رِزْقِكَ أَفْطَرْتُ فَاغْفِرْ لِي مَا قَدَّمْتُ وَمَا أَخَّرْتُ',
        'duaHanafiMeaning',
      ),
      _dhahaba,
    ],
    sourceKey: 'duaHanafiSource',
  ),
  _MadhabDuas(
    id: 'shafi',
    nameKey: 'duaShafi',
    duas: [_lakaSumtu, _dhahaba],
    sourceKey: 'duaShafiSource',
  ),
  _MadhabDuas(
    id: 'maliki',
    nameKey: 'duaMaliki',
    duas: [
      _DuaText(
        'اللَّهُمَّ لَكَ صُمْتُ وَعَلَى رِزْقِكَ أَفْطَرْتُ فَاغْفِرْ لِي '
            'مَا قَدَّمْتُ وَمَا أَخَّرْتُ، ذَهَبَ الظَّمَأُ وَابْتَلَّتِ '
            'الْعُرُوقُ وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ',
        'duaMalikiMeaning',
      ),
    ],
    sourceKey: 'duaMalikiSource',
  ),
  _MadhabDuas(
    id: 'hanbali',
    nameKey: 'duaHanbali',
    duas: [
      _DuaText(
        'اللَّهُمَّ لَكَ صُمْتُ وَعَلَى رِزْقِكَ أَفْطَرْتُ، سُبْحَانَكَ '
            'وَبِحَمْدِكَ، اللَّهُمَّ تَقَبَّلْ مِنَّا إِنَّكَ أَنْتَ '
            'السَّمِيعُ الْعَلِيمُ',
        'duaHanbaliMeaning',
      ),
      _dhahaba,
    ],
    sourceKey: 'duaHanbaliSource',
  ),
  _MadhabDuas(
    id: 'jafari',
    nameKey: 'duaJafari',
    duas: [
      _DuaText(
        'اللَّهُمَّ لَكَ صُمْتُ وَعَلَى رِزْقِكَ أَفْطَرْتُ وَعَلَيْكَ تَوَكَّلْتُ',
        'duaJafari1Meaning',
      ),
      _DuaText(
        'بِسْمِ اللَّهِ، اللَّهُمَّ لَكَ صُمْنَا وَعَلَى رِزْقِكَ '
            'أَفْطَرْنَا فَتَقَبَّلْ مِنَّا إِنَّكَ أَنْتَ السَّمِيعُ الْعَلِيمُ',
        'duaJafari2Meaning',
      ),
      _DuaText(
        'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ، يَا وَاسِعَ الْمَغْفِرَةِ اغْفِرْ لِي',
        'duaJafari3Meaning',
      ),
      _DuaText(
        'اللَّهُمَّ لَكَ صُمْنَا وَعَلَى رِزْقِكَ أَفْطَرْنَا '
            'فَتَقَبَّلْهُ مِنَّا، ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ '
            'وَبَقِيَ الْأَجْرُ',
        'duaJafari4Meaning',
      ),
    ],
    sourceKey: 'duaJafariSource',
  ),
];

/// Ek mustanad hadith (ya ayat, alag label ke sath).
/// Tarjuma sirf English + Roman Urdu mein hai; Arabic matn wohi
/// mukhtasar hissa hai jis par yaqeen hai, hawala number ke sath.
class _HadithText {
  const _HadithText({
    required this.titleEn,
    required this.titleUr,
    required this.arabic,
    required this.en,
    required this.ur,
    required this.reference,
    required this.narratorEn,
    required this.narratorUr,
  });
  final String titleEn;
  final String titleUr;
  final String arabic;
  final String en;
  final String ur;
  final String reference;
  final String narratorEn;
  final String narratorUr;
}

/// Mustanad ahadith — sab Sahih al-Bukhari / Sahih Muslim se,
/// number web par verify kiye gaye (sunnah.com waghera, Dec 2026).
const _ramadanHadith = <_HadithText>[
  _HadithText(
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
  _HadithText(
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
  _HadithText(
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
  _HadithText(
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
  _HadithText(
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
  _HadithText(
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
  _HadithText(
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
  _HadithText(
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
  _HadithText(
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
  _HadithText(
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
];

/// Quran ki ayat — hadith NAHI, alag label ke sath dikhai jati hai.
const _ramadanAyat = _HadithText(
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

/// Hadith section (Ramadan tab section 5): roz ek hadith tareekh ke
/// hisaab se rotate hoti hai, neeche tamam ahadith ki list aur
/// alag label ke sath Quran ki ayat. Tarjuma sirf English/Roman
/// Urdu mein hai — doosri language chuni ho to English dikhta hai
/// aur note saaf likha hota hai.
class _HadithSection extends StatelessWidget {
  const _HadithSection({required this.store, required this.localNow});
  final AppStore store;
  final DateTime localNow;

  bool get _urdu => store.language == 'ur';
  String _l(String en, String ur) => _urdu ? ur : en;

  @override
  Widget build(BuildContext context) {
    // Rozana rotation: sheher ki local tareekh se din number.
    final dayIndex =
        DateTime.utc(
          localNow.year,
          localNow.month,
          localNow.day,
        ).difference(DateTime.utc(2024, 1, 1)).inDays %
        _ramadanHadith.length;
    final daily = _ramadanHadith[dayIndex];
    final otherLanguage = store.language != 'ur' && store.language != 'en';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Aaj ki hadith — sab se wazeh card.
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.auto_stories, color: HW.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _l(
                        'Hadith of the day — ${daily.titleEn}',
                        'Aaj ki hadith — ${daily.titleUr}',
                      ),
                      style: HW.cardTitle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _hadithBody(daily),
            ],
          ),
        ),
        if (otherLanguage) ...[
          const SizedBox(height: 8),
          Text(
            'Hadith translations are available in English and Roman '
            'Urdu only, so English is shown here.',
            style: HW.caption,
          ),
        ],
        const SizedBox(height: 12),
        // Tamam ahadith ki list (expandable).
        GlassCard(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 2),
                child: Text(
                  _l(
                    'Authentic hadith about Ramadan & fasting',
                    'Ramadan aur roze ki mustanad ahadith',
                  ),
                  style: HW.cardTitle,
                ),
              ),
              for (final hadith in _ramadanHadith)
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(bottom: 14),
                  iconColor: HW.primary,
                  collapsedIconColor: HW.muted,
                  title: Text(
                    _l(hadith.titleEn, hadith.titleUr),
                    style: const TextStyle(
                      color: HW.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(hadith.reference, style: HW.caption),
                  children: [_hadithBody(hadith)],
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Ayat alag card, alag label — hadith nahi.
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.menu_book, color: HW.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _l(
                        'From the Quran — ${_ramadanAyat.titleEn}',
                        'Quran se — ${_ramadanAyat.titleUr}',
                      ),
                      style: HW.cardTitle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _hadithBody(_ramadanAyat),
            ],
          ),
        ),
      ],
    );
  }

  Widget _hadithBody(_HadithText h) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(h.arabic, textAlign: TextAlign.right, style: HW.arabicDua),
        const SizedBox(height: 8),
        Text(_l(h.en, h.ur), style: HW.body),
        const SizedBox(height: 6),
        Text(
          '${_l(h.narratorEn, h.narratorUr)} • ${h.reference}',
          style: HW.caption,
        ),
      ],
    );
  }
}

/// Sehri ki niyyat, hawale ke sath (Ramadan tab section 3).
class _SehriDuaCard extends StatelessWidget {
  const _SehriDuaCard({required this.t});
  final Translate t;

  @override
  Widget build(BuildContext context) {
    return DuaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'وَبِصَوْمِ غَدٍ نَّوَيْتُ مِنْ شَهْرِ رَمَضَانَ',
            textAlign: TextAlign.right,
            style: HW.arabicDua,
          ),
          const SizedBox(height: 6),
          Text(t('sehriDuaMeaning'), style: HW.body),
          const SizedBox(height: 4),
          Text(t('sehriDuaSource'), style: HW.caption),
        ],
      ),
    );
  }
}

/// Har fiqh ki iftar duayein, hawalon aur sehat notes ke sath. Chuna hua madhab sab se upar khula, baqi neeche
/// expandable. Picker ki choice save hoti hai (store.cacheString —
/// store.dart ka Asr-madhab sirf Hanafi/Shafi hai, is liye dua ka
/// madhab alag key mein hai; default wahi Asr-madhab).
class _IftarDuasCard extends StatefulWidget {
  const _IftarDuasCard({required this.store, required this.t});
  final AppStore store;
  final Translate t;

  @override
  State<_IftarDuasCard> createState() => _IftarDuasCardState();
}

class _IftarDuasCardState extends State<_IftarDuasCard> {
  static const _prefsKey = 'duaMadhab';
  late String _selected;

  @override
  void initState() {
    super.initState();
    final saved = widget.store.cachedString(_prefsKey);
    _selected = _madhabDuas.any((m) => m.id == saved)
        ? saved!
        : (widget.store.madhab == 'shafi' ? 'shafi' : 'hanafi');
  }

  Future<void> _pick(String id) async {
    setState(() => _selected = id);
    await widget.store.cacheString(_prefsKey, id);
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final chosen = _madhabDuas.firstWhere((m) => m.id == _selected);
    final others = _madhabDuas.where((m) => m.id != _selected).toList();
    return DuaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // --- Iftar duayein fiqh ke hisaab se ---
          Text(t('iftarDuaIntro'), style: HW.bodyMuted),
          const SizedBox(height: 12),
          Text(
            t('duaMadhabPick').toUpperCase(),
            style: const TextStyle(
              color: HW.muted,
              fontSize: 11.5,
              letterSpacing: 1.6,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in _madhabDuas)
                ChoiceChip(
                  label: Text(t(m.nameKey)),
                  selected: m.id == _selected,
                  selectedColor: HW.primary,
                  backgroundColor: HW.surface,
                  side: BorderSide(
                    color: m.id == _selected ? HW.primary : HW.border,
                  ),
                  labelStyle: TextStyle(
                    color: m.id == _selected ? Colors.white : HW.ink,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => _pick(m.id),
                ),
            ],
          ),
          const SizedBox(height: 16),
          // Chuna hua madhab sab se upar, khula hua.
          _madhabBody(chosen, highlighted: true),
          const SizedBox(height: 8),
          // Mushtarak riwayaton ki sehat ek jagah wazeh.
          Text(
            t('duaSharedTitle'),
            style: const TextStyle(
              color: HW.ink,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(t('duaDhahabaSource'), style: HW.caption),
          const SizedBox(height: 4),
          Text(t('duaLakaSumtuSource'), style: HW.caption),
          const Divider(color: HW.border, height: 32),
          // Baqi fiqh neeche expandable.
          for (final m in others)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 14),
              iconColor: HW.primary,
              collapsedIconColor: HW.muted,
              title: Text(
                t(m.nameKey),
                style: const TextStyle(
                  color: HW.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              children: [_madhabBody(m, highlighted: false)],
            ),
        ],
      ),
    );
  }

  Widget _madhabBody(_MadhabDuas m, {required bool highlighted}) {
    final t = widget.t;
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (highlighted) ...[
          Row(
            children: [
              const Icon(Icons.star, color: HW.accent, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  t(m.nameKey),
                  style: const TextStyle(
                    color: HW.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
        for (final dua in m.duas) ...[
          Text(dua.arabic, textAlign: TextAlign.right, style: HW.arabicDua),
          const SizedBox(height: 6),
          Text(t(dua.meaningKey), style: HW.body),
          const SizedBox(height: 14),
        ],
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(HW.radiusSmall),
            color: HW.parchment,
            border: Border.all(color: HW.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.menu_book_outlined, color: HW.primary, size: 17),
              const SizedBox(width: 9),
              Expanded(child: Text(t(m.sourceKey), style: HW.caption)),
            ],
          ),
        ),
      ],
    );
    if (!highlighted) return body;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(HW.radiusSmall),
        color: HW.surfaceSoft,
        border: Border.all(color: HW.border),
      ),
      child: body,
    );
  }
}

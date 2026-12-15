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
          secondary: const Icon(Icons.alarm, color: HW.coral),
          title: Text(
            t('sehriWakeSetting'),
            style: const TextStyle(
              color: HW.cream,
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(
            '${t('sehriWakeSub')}\n'
            '${t('sehriAlarmAt')}: ${fmt.format(alarmAt)} '
            '(${store.sehriWakeMinutes} ${t('minutesBefore')})',
            style: const TextStyle(color: HW.paleGold),
          ),
          value: store.sehriWakeEnabled,
          activeThumbColor: HW.gold,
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
                  selectedColor: HW.gold,
                  backgroundColor: HW.indigo,
                  labelStyle: TextStyle(
                    color: store.sehriWakeMinutes == minutes
                        ? HW.indigo
                        : HW.cream,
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
                style: const TextStyle(color: HW.cream),
              ),
              Slider(
                value: clampSehriWakeMinutes(store.sehriWakeMinutes).toDouble(),
                min: sehriWakeMinMinutes.toDouble(),
                max: sehriWakeMaxMinutes.toDouble(),
                divisions: (sehriWakeMaxMinutes - sehriWakeMinMinutes) ~/ 5,
                activeColor: HW.coral,
                inactiveColor: HW.gold.withValues(alpha: 0.35),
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
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              const Icon(Icons.nightlight_round, color: HW.gold, size: 30),
              const SizedBox(width: 10),
              Text(
                t('ramadanTab'),
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: HW.cream,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            store.language == 'ur' ? hijri.labelUrdu : hijri.label,
            style: const TextStyle(color: HW.paleGold, fontSize: 16),
          ),
          const SizedBox(height: 14),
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
                    color: HW.cream,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  t('moonSightingNote'),
                  style: const TextStyle(color: HW.gold, fontSize: 12),
                ),
                const SizedBox(height: 10),
                Text(
                  '${t('sehriEnd')}: ${fmt.format(today.sehriEnd)}   •   '
                  '${t('iftar')}: ${fmt.format(today.iftar)}',
                  style: const TextStyle(color: HW.paleGold, fontSize: 16),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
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
                  secondary: const Icon(Icons.wb_twilight, color: HW.sunset),
                  title: Text(
                    t('iftarAzan'),
                    style: const TextStyle(color: HW.cream),
                  ),
                  subtitle: Text(
                    '${t('iftar')}: ${fmt.format(today.iftar)}',
                    style: const TextStyle(color: HW.gold),
                  ),
                  value: store.iftarAzanEnabled,
                  activeThumbColor: HW.gold,
                  onChanged: (v) async {
                    store.iftarAzanEnabled = v;
                    await _changed();
                  },
                ),
                const Divider(
                  color: HW.gold,
                  height: 1,
                  indent: 20,
                  endIndent: 20,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_month, color: HW.gold),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${t('ramadanMode')}: '
                          '${ramadanActive ? t('on') : t('off')}',
                          style: const TextStyle(color: HW.cream),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                  child: SegmentedButton<String>(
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
          const SizedBox(height: 12),
          // Roza tracker
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${t('rozaTracker')} — '
                  '${store.rozaCount(trackerYear)} / 30',
                  style: const TextStyle(
                    color: HW.cream,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  t('rozaTrackerSub'),
                  style: const TextStyle(color: HW.gold, fontSize: 12),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var day = 1; day <= 30; day++)
                      FilterChip(
                        label: Text('$day'),
                        selected: store.rozaMarked(trackerYear, day),
                        selectedColor: HW.gold,
                        backgroundColor: HW.indigo,
                        checkmarkColor: HW.indigo,
                        labelStyle: TextStyle(
                          color: store.rozaMarked(trackerYear, day)
                              ? HW.indigo
                              : HW.cream,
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
          const SizedBox(height: 12),
          // Nafli Roze: free list/virtues, premium tracker etc.
          NaflSection(store: store, t: t, onChanged: _changed),
          const SizedBox(height: 12),
          // Taraweeh + Laylatul Qadr
          GlassCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.mosque, color: HW.gold),
                  title: Text(
                    t('taraweehReminder'),
                    style: const TextStyle(color: HW.cream),
                  ),
                  subtitle: Text(
                    '${store.taraweehDelayMinutes} ${t('minutesAfterIsha')}',
                    style: const TextStyle(color: HW.gold),
                  ),
                  value: store.taraweehEnabled,
                  activeThumbColor: HW.gold,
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
                            selectedColor: HW.gold,
                            backgroundColor: HW.indigo,
                            labelStyle: TextStyle(
                              color: store.taraweehDelayMinutes == minutes
                                  ? HW.indigo
                                  : HW.cream,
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
                  color: HW.gold,
                  height: 1,
                  indent: 20,
                  endIndent: 20,
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.star, color: HW.paleGold),
                  title: Text(
                    t('laylatulQadr'),
                    style: const TextStyle(color: HW.cream),
                  ),
                  subtitle: Text(
                    t('laylatulQadrSub'),
                    style: const TextStyle(color: HW.gold, fontSize: 12),
                  ),
                  value: store.laylatulQadrReminder,
                  activeThumbColor: HW.gold,
                  onChanged: (v) async {
                    store.laylatulQadrReminder = v;
                    await _changed();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Duas (authentic, with sources)
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  t('sehriDuaTitle'),
                  style: const TextStyle(
                    color: HW.cream,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'وَبِصَوْمِ غَدٍ نَّوَيْتُ مِنْ شَهْرِ رَمَضَانَ',
                  textAlign: TextAlign.right,
                  style: TextStyle(color: HW.paleGold, fontSize: 22),
                ),
                const SizedBox(height: 6),
                Text(
                  t('sehriDuaMeaning'),
                  style: const TextStyle(color: HW.cream, height: 1.45),
                ),
                Text(
                  t('sehriDuaSource'),
                  style: const TextStyle(color: HW.gold, fontSize: 12),
                ),
                const Divider(color: HW.gold, height: 28),
                Text(
                  t('iftarDuaTitle'),
                  style: const TextStyle(
                    color: HW.cream,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ',
                  textAlign: TextAlign.right,
                  style: TextStyle(color: HW.paleGold, fontSize: 22),
                ),
                const SizedBox(height: 6),
                Text(
                  t('iftarDuaMeaning'),
                  style: const TextStyle(color: HW.cream, height: 1.45),
                ),
                Text(
                  t('iftarDuaSource'),
                  style: const TextStyle(color: HW.gold, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Daily Quran goal
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('quranGoal'),
                  style: const TextStyle(
                    color: HW.cream,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${store.quranPagesReadToday} / '
                  '${store.quranDailyGoalPages} ${t('pagesToday')}',
                  style: const TextStyle(color: HW.paleGold),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: store.quranDailyGoalPages == 0
                      ? 0
                      : (store.quranPagesReadToday / store.quranDailyGoalPages)
                            .clamp(0.0, 1.0),
                  color: HW.coral,
                  backgroundColor: HW.gold.withValues(alpha: 0.25),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final pages in const [1, 2, 5, 10, 20])
                      ChoiceChip(
                        label: Text('$pages'),
                        selected: store.quranDailyGoalPages == pages,
                        selectedColor: HW.gold,
                        backgroundColor: HW.indigo,
                        labelStyle: TextStyle(
                          color: store.quranDailyGoalPages == pages
                              ? HW.indigo
                              : HW.cream,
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
          const SizedBox(height: 12),
          // 30-day Sehri/Iftar list
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('thirtyDays'),
                  style: const TextStyle(
                    color: HW.cream,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < 30; i++)
                  _dayRow(listStart.add(Duration(days: i)), fmt, location),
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
              style: const TextStyle(color: HW.cream, fontSize: 13),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${t('sehriEnd')} ${fmt.format(day.sehriEnd)}',
              style: const TextStyle(color: HW.moonBlue, fontSize: 13),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${t('iftar')} ${fmt.format(day.iftar)}',
              style: const TextStyle(color: HW.sunset, fontSize: 13),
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
                style: const TextStyle(color: HW.gold, fontSize: 12),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: TextField(
                style: const TextStyle(color: HW.cream),
                decoration: InputDecoration(
                  hintText: t('searchTranslation'),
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
              child: FutureBuilder<List<TranslationEdition>>(
                future: _future,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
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
                        borderAlpha: selected ? 0.95 : 0.4,
                        child: ListTile(
                          leading: Icon(
                            selected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                            color: selected ? HW.coral : HW.gold,
                          ),
                          title: Text(
                            c.name,
                            style: const TextStyle(color: HW.cream),
                          ),
                          subtitle: Text(
                            c.hasCoreUi
                                ? t('coreUiNote')
                                : t('translationOnlyNote'),
                            style: const TextStyle(
                              color: HW.gold,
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
class WidgetInviteCard extends StatelessWidget {
  const WidgetInviteCard({super.key, required this.t, required this.onChanged});
  final Translate t;
  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: const Icon(Icons.widgets, color: HW.gold),
        title: Text(t('widgetTitle'), style: const TextStyle(color: HW.cream)),
        subtitle: Text(
          t('widgetSub'),
          style: const TextStyle(color: HW.gold, fontSize: 12),
        ),
        trailing: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: HW.coral,
            foregroundColor: Colors.white,
          ),
          onPressed: () async {
            await onChanged();
            final pinned = await DeviceService().requestPinWidget();
            if (!pinned && context.mounted) {
              await showDialog<void>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  backgroundColor: HW.deepTeal,
                  title: Text(
                    t('widgetTitle'),
                    style: const TextStyle(color: HW.cream),
                  ),
                  content: Text(
                    t('widgetSteps'),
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
            }
          },
          child: Text(t('widgetAdd')),
        ),
      ),
    );
  }
}

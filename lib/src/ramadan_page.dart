import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import 'design.dart';
import 'hadith_data.dart';
import 'ibadat_page.dart';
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
    final today = store.prayersForInstant(DateTime.now().toUtc());
    final fmt = DateFormat.jm();
    final alarmAt = today.sehriWakeAlarmAt(
      clampSehriWakeMinutes(store.sehriWakeMinutes),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          secondary: Icon(Icons.alarm, color: HW.primary),
          title: Text(
            t('sehriWakeSetting'),
            style: TextStyle(color: HW.ink, fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            '${t('sehriWakeSub')}\n'
            '${t('sehriAlarmAt')}: ${fmt.format(alarmAt)} '
            '(${store.sehriWakeMinutes} ${t('minutesBefore')})',
            style: TextStyle(color: HW.muted),
          ),
          value: store.sehriWakeEnabled,
          activeThumbColor: HW.primary,
          activeTrackColor: HW.sehriDeep,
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
                  side: BorderSide(color: HW.border),
                  labelStyle: TextStyle(
                    color: store.sehriWakeMinutes == minutes
                        ? HW.onPrimary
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
                style: TextStyle(color: HW.ink),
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

  // Shortcut chips ke liye section keys (scroll kar ke wahan le jate hain).
  final _alarmKey = GlobalKey();
  final _duasKey = GlobalKey();
  final _hadithKey = GlobalKey();
  final _trackerKey = GlobalKey();

  Future<void> _scrollTo(GlobalKey key) async {
    final context = key.currentContext;
    if (context == null) return;
    await Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
      alignment: 0.02,
    );
  }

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
    final hijri = store.hijriDateFor(
      localNow.year,
      localNow.month,
      localNow.day,
    );
    final ramadanActive = store.isRamadanOn(
      localNow.year,
      localNow.month,
      localNow.day,
    );
    final today = store.prayersForInstant(now);
    final fmt = DateFormat.jm();
    final daysLeft = daysUntilRamadan(hijri);
    final dayNumber = ramadanDayNumber(hijri);
    final trackerYear = trackedRamadanYear(hijri);
    store.ensureQuranGoalDay(
      '${localNow.year}-${localNow.month}-${localNow.day}',
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FadeSlideIn(
              child: ScreenTitle(
                title: t('ramadanTab'),
                icon: Icons.nightlight_round,
                subtitle: store.language == 'ur'
                    ? hijri.labelUrdu
                    : hijri.label,
              ),
            ),
            const SizedBox(height: 14),
            // Shortcut button: bare aur saaf, aik tap mein section/page.
            // Naya user 10 second mein samajh jaye kya kahan hai.
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.22,
              children: [
                _shortcutTile(
                  Icons.alarm,
                  _l('Alarm', 'Alarm'),
                  () => _scrollTo(_alarmKey),
                ),
                _shortcutTile(
                  Icons.volunteer_activism_outlined,
                  _l('Duas', 'Duayein'),
                  () => _scrollTo(_duasKey),
                ),
                _shortcutTile(
                  Icons.menu_book_outlined,
                  _l('Hadith', 'Hadith'),
                  () => _scrollTo(_hadithKey),
                ),
                _shortcutTile(
                  Icons.check_circle_outline,
                  _l('Tracker', 'Tracker'),
                  () => _scrollTo(_trackerKey),
                ),
                _shortcutTile(
                  Icons.wb_sunny_outlined,
                  _l('Nafl fasts', 'Nafli rozay'),
                  () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            NaflPage(store: store, t: t, onChanged: _changed),
                      ),
                    );
                    if (mounted) setState(() {});
                  },
                ),
                _shortcutTile(
                  Icons.workspace_premium_outlined,
                  t('ibadatCoach'),
                  () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => IbadatCoachPage(
                          store: store,
                          t: t,
                          onChanged: widget.onChanged,
                        ),
                      ),
                    );
                    if (mounted) setState(() {});
                  },
                ),
              ],
            ),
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
                    style: TextStyle(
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
                    style: TextStyle(color: HW.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _timeBox(
                          t('sehriEnd'),
                          fmt.format(today.sehriEnd),
                          HW.sehriDeep,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _timeBox(
                          t('iftar'),
                          fmt.format(today.iftar),
                          HW.iftarDeep,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // 2) Sehri Alarm + Iftar Azan settings
            SectionHeader(
              t('sectionAlarms'),
              icon: Icons.alarm,
              key: _alarmKey,
            ),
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
                    secondary: Icon(Icons.wb_twilight, color: HW.accent),
                    title: Text(
                      t('iftarAzan'),
                      style: TextStyle(color: HW.ink),
                    ),
                    subtitle: Text(
                      '${t('iftar')}: ${fmt.format(today.iftar)}',
                      style: TextStyle(color: HW.muted),
                    ),
                    value: store.iftarAzanEnabled,
                    activeThumbColor: HW.primary,
                    activeTrackColor: HW.sehriDeep,
                    onChanged: (v) async {
                      store.iftarAzanEnabled = v;
                      await _changed();
                    },
                  ),
                  Divider(
                    color: HW.border,
                    height: 1,
                    indent: 20,
                    endIndent: 20,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_month, color: HW.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '${t('ramadanMode')}: '
                            '${ramadanActive ? t('on') : t('off')}',
                            style: TextStyle(color: HW.ink),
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
                        selectedForegroundColor: HW.onPrimary,
                        side: BorderSide(color: HW.border),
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
            // 3) Sehri ki Dua (niyyat)
            SectionHeader(
              t('sehriDuaTitle'),
              icon: Icons.wb_twilight,
              key: _duasKey,
            ),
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
              key: _hadithKey,
            ),
            _HadithSection(
              store: store,
              localNow: localNow,
              isRamadan: ramadanActive,
            ),
            // 6) Roza tracker
            SectionHeader(
              t('rozaTracker'),
              icon: Icons.check_circle_outline,
              key: _trackerKey,
            ),
            _rozaTrackerCard(
              trackerYear: trackerYear,
              hijri: hijri,
              localNow: localNow,
              daysLeft: daysLeft,
            ),
            // 7) Nafli Roze: Ramadan page par sirf wazeh card/button,
            // poori tafseel alag page par.
            SectionHeader(t('naflTitle'), icon: Icons.wb_sunny_outlined),
            GlassCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: Icon(Icons.wb_sunny_outlined, color: HW.primary),
                title: Text(
                  t('naflTitle'),
                  style: TextStyle(color: HW.ink, fontWeight: FontWeight.w700),
                ),
                subtitle: Text(t('naflSub'), style: TextStyle(color: HW.muted)),
                trailing: Icon(Icons.chevron_right, color: HW.primary),
                onTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          NaflPage(store: store, t: t, onChanged: _changed),
                    ),
                  );
                  if (mounted) setState(() {});
                },
              ),
            ),
            // Taraweeh + Laylatul Qadr: apna alag header.
            SectionHeader(
              _l('Taraweeh & Laylatul Qadr', 'Taraweeh aur Laylatul Qadr'),
              icon: Icons.mosque_outlined,
            ),
            GlassCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: Icon(Icons.mosque, color: HW.primary),
                    title: Text(
                      t('taraweehReminder'),
                      style: TextStyle(color: HW.ink),
                    ),
                    subtitle: Text(
                      '${store.taraweehDelayMinutes} ${t('minutesAfterIsha')}',
                      style: TextStyle(color: HW.muted),
                    ),
                    value: store.taraweehEnabled,
                    activeThumbColor: HW.primary,
                    activeTrackColor: HW.sehriDeep,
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
                              side: BorderSide(color: HW.border),
                              labelStyle: TextStyle(
                                color: store.taraweehDelayMinutes == minutes
                                    ? HW.onPrimary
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
                  Divider(
                    color: HW.border,
                    height: 1,
                    indent: 20,
                    endIndent: 20,
                  ),
                  SwitchListTile(
                    secondary: Icon(Icons.star, color: HW.accent),
                    title: Text(
                      t('laylatulQadr'),
                      style: TextStyle(color: HW.ink),
                    ),
                    subtitle: Text(
                      t('laylatulQadrSub'),
                      style: TextStyle(color: HW.muted, fontSize: 12),
                    ),
                    value: store.laylatulQadrReminder,
                    activeThumbColor: HW.primary,
                    activeTrackColor: HW.sehriDeep,
                    onChanged: (v) async {
                      store.laylatulQadrReminder = v;
                      await _changed();
                    },
                  ),
                ],
              ),
            ),
            // 8) 30 din ki Sehri/Iftar list: alag page, button se.
            SectionHeader(t('thirtyDays'), icon: Icons.calendar_month),
            GlassCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: Icon(Icons.calendar_month, color: HW.primary),
                title: Text(
                  t('thirtyDays'),
                  style: TextStyle(color: HW.ink, fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  _l(
                    'Sehri and Iftar times for all 30 days',
                    'Poore 30 din ke Sehri aur Iftar ke waqt',
                  ),
                  style: TextStyle(color: HW.muted),
                ),
                trailing: Icon(Icons.chevron_right, color: HW.primary),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ThirtyDaysPage(store: store, t: t),
                  ),
                ),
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
                    style: TextStyle(
                      color: HW.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: store.quranDailyGoalPages == 0
                        ? 0
                        : (store.quranPagesReadToday /
                                  store.quranDailyGoalPages)
                              .clamp(0.0, 1.0),
                    color: HW.primary,
                    backgroundColor: HW.sehriDeep,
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
                          side: BorderSide(color: HW.border),
                          labelStyle: TextStyle(
                            color: store.quranDailyGoalPages == pages
                                ? HW.onPrimary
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
            // ---- 10. Ibadat Coach (premium) ----
            SectionHeader(
              t('ibadatCoach'),
              icon: Icons.workspace_premium_outlined,
            ),
            GlassCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: Icon(
                  Icons.workspace_premium_outlined,
                  color: HW.primary,
                ),
                title: Text(t('ibadatCoach'), style: TextStyle(color: HW.ink)),
                subtitle: Text(t('ibadatCoachSub')),
                trailing: Icon(Icons.chevron_right, color: HW.primary),
                onTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => IbadatCoachPage(
                        store: store,
                        t: t,
                        onChanged: widget.onChanged,
                      ),
                    ),
                  );
                  if (mounted) setState(() {});
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _timeBox(String label, String time, Color tint) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: HW.muted, fontSize: 12.5),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              time,
              style: TextStyle(
                color: HW.ink,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _shortcutTile(IconData icon, String label, VoidCallback onTap) {
    return Material(
      color: HW.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: HW.border),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 24, color: HW.primary),
              const SizedBox(height: 5),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    color: HW.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Roza tracker tareekhon ke sath. Aanay walay din (jo abhi aaye
  /// hi nahi) mark nahi ho sakte — woh halke rang mein band hain.
  Widget _rozaTrackerCard({
    required int trackerYear,
    required HijriDate hijri,
    required DateTime localNow,
    required int daysLeft,
  }) {
    final today = DateTime(localNow.year, localNow.month, localNow.day);
    // 1 Ramadan ki Gregorian tareekh (andaza, chaand par munhasir):
    // Ramadan mein hon to peeche gin kar, warna aagay ke din jod kar.
    final ramadanStart = hijri.month == 9
        ? today.subtract(Duration(days: hijri.day - 1))
        : today.add(Duration(days: daysLeft));
    final dateFmt = DateFormat.MMMd();
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${t('rozaTracker')} — '
            '${store.rozaCount(trackerYear)} / 30',
            style: TextStyle(
              color: HW.ink,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            t('rozaTrackerSub'),
            style: TextStyle(color: HW.muted, fontSize: 12),
          ),
          if (hijri.month != 9) ...[
            const SizedBox(height: 4),
            Text(
              _l(
                'Ramadan has not started yet, so days cannot be '
                    'marked in advance.',
                'Ramadan abhi shuru nahi hua, is liye din pehle se '
                    'mark nahi ho sakte.',
              ),
              style: TextStyle(color: HW.muted, fontSize: 12),
            ),
          ],
          const SizedBox(height: 10),
          GoldProgressBar(value: store.rozaCount(trackerYear) / 30),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var day = 1; day <= 30; day++)
                Builder(
                  builder: (context) {
                    final date = ramadanStart.add(Duration(days: day - 1));
                    final isFuture = date.isAfter(today);
                    final marked = store.rozaMarked(trackerYear, day);
                    return FilterChip(
                      label: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$day',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              height: 1.15,
                            ),
                          ),
                          Text(
                            dateFmt.format(date),
                            style: const TextStyle(
                              fontSize: 10.5,
                              height: 1.15,
                            ),
                          ),
                        ],
                      ),
                      selected: marked,
                      selectedColor: HW.primary,
                      backgroundColor: HW.surface,
                      disabledColor: HW.sehriDeep,
                      checkmarkColor: HW.onPrimary,
                      side: BorderSide(color: HW.border),
                      labelStyle: TextStyle(
                        color: marked
                            ? HW.onPrimary
                            : isFuture
                            ? HW.muted.withValues(alpha: 0.55)
                            : HW.ink,
                        fontWeight: FontWeight.w600,
                      ),
                      // Aanay wala din mark nahi hota.
                      onSelected: isFuture
                          ? null
                          : (_) async {
                              await store.toggleRoza(trackerYear, day);
                              await _changed();
                            },
                    );
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 30 din ki Sehri/Iftar list — alag page (Ramadan page par sirf
/// button hai, taake woh page lamba aur bikhra na lage).
class ThirtyDaysPage extends StatelessWidget {
  const ThirtyDaysPage({super.key, required this.store, required this.t});
  final AppStore store;
  final Translate t;

  @override
  Widget build(BuildContext context) {
    final city = store.city;
    final now = DateTime.now().toUtc();
    final location = tz.getLocation(city.timeZone);
    final localNow = tz.TZDateTime.from(now, location);
    final hijri = store.hijriDateFor(
      localNow.year,
      localNow.month,
      localNow.day,
    );
    final ramadanActive = store.isRamadanOn(
      localNow.year,
      localNow.month,
      localNow.day,
    );
    final daysLeft = daysUntilRamadan(hijri);
    // Ramadan mein aaj se, warna andazan 1 Ramadan se.
    final listStart = ramadanActive || ramadanDayNumber(hijri) != null
        ? now
        : now.add(Duration(days: daysLeft));
    final fmt = DateFormat.jm();
    return Scaffold(
      backgroundColor: HW.background,
      appBar: AppBar(
        backgroundColor: HW.background,
        foregroundColor: HW.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(t('thirtyDays')),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Text(
              '${city.label} • ${t('moonSightingNote')}',
              style: TextStyle(color: HW.muted, fontSize: 12.5),
            ),
            const SizedBox(height: 14),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < 30; i++)
                    _dayRow(listStart.add(Duration(days: i)), fmt, location),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dayRow(DateTime instant, DateFormat fmt, tz.Location location) {
    final day = store.prayersForInstant(instant);
    final local = tz.TZDateTime.from(instant.toUtc(), location);
    final hijri = store.hijriDateFor(local.year, local.month, local.day);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              '${DateFormat.MMMd().format(local)} • ${hijri.label}',
              style: TextStyle(color: HW.ink, fontSize: 12.5, height: 1.35),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${t('sehriEnd')} ${fmt.format(day.sehriEnd)}',
              style: TextStyle(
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
              style: TextStyle(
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

/// Nafli Roze — alag page (Ramadan page se wazeh card/button se
/// khulta hai; bottom nav wahi Home, Quran Pak, Ramadan, Settings).
class NaflPage extends StatelessWidget {
  const NaflPage({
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
    return Scaffold(
      backgroundColor: HW.background,
      appBar: AppBar(
        backgroundColor: HW.background,
        foregroundColor: HW.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(t('naflTitle')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                t('naflSub'),
                style: TextStyle(color: HW.muted, height: 1.45),
              ),
              const SizedBox(height: 16),
              NaflSection(store: store, t: t, onChanged: onChanged),
            ],
          ),
        ),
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
                style: TextStyle(color: HW.muted, fontSize: 12),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: TextField(
                style: TextStyle(color: HW.ink),
                cursorColor: HW.primary,
                decoration: InputDecoration(
                  hintText: t('searchTranslation'),
                  hintStyle: TextStyle(color: HW.muted),
                  prefixIcon: Icon(Icons.search, color: HW.muted),
                  filled: true,
                  fillColor: HW.surface,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(HW.radiusSmall),
                    borderSide: BorderSide(color: HW.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(HW.radiusSmall),
                    borderSide: BorderSide(color: HW.primary, width: 1.4),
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
                          title: Text(c.name, style: TextStyle(color: HW.ink)),
                          subtitle: Text(
                            c.hasCoreUi
                                ? t('coreUiNote')
                                : t('translationOnlyNote'),
                            style: TextStyle(color: HW.muted, fontSize: 12),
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
  const WidgetInviteCard({
    super.key,
    required this.t,
    required this.onChanged,
    this.onDismiss,
  });
  final Translate t;
  final Future<void> Function() onChanged;

  /// Home par X dabane se card hamesha ke liye band (store flag).
  /// Settings mein ye null hai, wahan card band nahi hota.
  final Future<void> Function()? onDismiss;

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
                      style: TextStyle(
                        color: HW.muted,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              if (onDismiss != null)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: t('close'),
                  icon: Icon(Icons.close, size: 20, color: HW.muted),
                  onPressed: () => onDismiss!(),
                ),
            ],
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: HW.primary,
              foregroundColor: HW.onPrimary,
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
                      style: TextStyle(color: HW.ink),
                    ),
                    content: Text(
                      t('widgetSteps'),
                      style: TextStyle(color: HW.ink, height: 1.45),
                    ),
                    actions: [
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: HW.primary,
                          foregroundColor: HW.onPrimary,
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

/// Hadith section (Ramadan tab section 5): roz ek hadith tareekh ke
/// hisaab se rotate hoti hai, neeche tamam ahadith ki list aur
/// alag label ke sath Quran ki ayat. Tarjuma sirf English/Roman
/// Urdu mein hai — doosri language chuni ho to English dikhta hai
/// aur note saaf likha hota hai.
class _HadithSection extends StatelessWidget {
  const _HadithSection({
    required this.store,
    required this.localNow,
    required this.isRamadan,
  });
  final AppStore store;
  final DateTime localNow;

  /// Ramadan ahadith come first during Ramadan; outside it the daily
  /// hadith rotates through the year-round collection.
  final bool isRamadan;

  bool get _urdu => store.language == 'ur';
  String _l(String en, String ur) => _urdu ? ur : en;

  @override
  Widget build(BuildContext context) {
    // Rozana rotation: epoch days mod pool size (hadith_data.dart) —
    // Ramadan mein Ramadan wali ahadith pehle, warna saal-bhar wali.
    final daily = hadithOfTheDay(localNow, isRamadan: isRamadan);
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
                  Icon(Icons.auto_stories, color: HW.primary, size: 20),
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
        // Baqi ahadith alag list page par, taake Ramadan page
        // lamba na ho.
        OutlinedButton.icon(
          icon: const Icon(Icons.menu_book_outlined),
          label: Text(_l('More hadith', 'Aur ahadith')),
          style: OutlinedButton.styleFrom(
            foregroundColor: HW.primary,
            side: BorderSide(color: HW.primary),
            padding: const EdgeInsets.symmetric(vertical: 13),
          ),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => HadithListPage(store: store)),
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
                  Icon(Icons.menu_book, color: HW.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _l(
                        'Ayat from the Quran (not a hadith) — '
                            '${ramadanAyat.titleEn}',
                        'Quran ki ayat (ye hadith nahi hai) — '
                            '${ramadanAyat.titleUr}',
                      ),
                      style: HW.cardTitle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _hadithBody(ramadanAyat),
            ],
          ),
        ),
      ],
    );
  }

  Widget _hadithBody(HadithEntry h) {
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

/// Tamam ahadith ki list — alag page ("Aur ahadith" button se).
/// Ramadan wali pehle, phir saal-bhar wali; aakhir mein Quran ki
/// ayat alag wazeh label ke sath (hadith nahi hai).
class HadithListPage extends StatelessWidget {
  const HadithListPage({super.key, required this.store});
  final AppStore store;

  bool get _urdu => store.language == 'ur';
  String _l(String en, String ur) => _urdu ? ur : en;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HW.background,
      appBar: AppBar(
        backgroundColor: HW.background,
        foregroundColor: HW.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(_l('Authentic hadith', 'Mustanad ahadith')),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            if (store.language != 'ur' && store.language != 'en') ...[
              Text(
                'Hadith translations are available in English and '
                'Roman Urdu only, so English is shown here.',
                style: HW.caption,
              ),
              const SizedBox(height: 12),
            ],
            _group(
              _l('Ramadan & fasting hadith', 'Ramadan aur roze ki ahadith'),
              ramadanHadith,
            ),
            const SizedBox(height: 18),
            _group(
              _l('Hadith for the whole year', 'Saal bhar ki ahadith'),
              yearRoundHadith,
            ),
            const SizedBox(height: 18),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(Icons.menu_book, color: HW.primary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _l(
                            'Ayat from the Quran (not a hadith) — '
                                '${ramadanAyat.titleEn}',
                            'Quran ki ayat (ye hadith nahi hai) — '
                                '${ramadanAyat.titleUr}',
                          ),
                          style: HW.cardTitle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _body(ramadanAyat),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _group(String title, List<HadithEntry> entries) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: HW.cardTitle),
        const SizedBox(height: 10),
        GlassCard(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
          child: Column(
            children: [
              for (final hadith in entries)
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(bottom: 14),
                  iconColor: HW.primary,
                  collapsedIconColor: HW.muted,
                  title: Text(
                    _l(hadith.titleEn, hadith.titleUr),
                    style: TextStyle(
                      color: HW.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(hadith.reference, style: HW.caption),
                  children: [_body(hadith)],
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _body(HadithEntry h) {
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
          Text(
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
    final urdu = widget.store.language == 'ur';
    return DuaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Pehle sirf chuni hui fiqh ki dua. Hawale, sehat notes
          // aur baqi fiqh "Tafseel" dabane par khulte hain.
          Text(
            t('duaMadhabPick').toUpperCase(),
            style: TextStyle(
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
                    color: m.id == _selected ? HW.onPrimary : HW.ink,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => _pick(m.id),
                ),
            ],
          ),
          const SizedBox(height: 16),
          _madhabBody(chosen, highlighted: true, showSource: false),
          const SizedBox(height: 6),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.only(bottom: 8),
            iconColor: HW.primary,
            collapsedIconColor: HW.primary,
            leading: Icon(Icons.menu_book_outlined, color: HW.primary),
            title: Text(
              urdu
                  ? 'Tafseel — hawale aur baqi fiqh'
                  : 'Details — sources & other schools',
              style: TextStyle(color: HW.primary, fontWeight: FontWeight.w700),
            ),
            children: [
              Text(t('iftarDuaIntro'), style: HW.bodyMuted),
              const SizedBox(height: 12),
              // Chuni fiqh ka hawala/sehat note.
              _sourceBox(chosen),
              const SizedBox(height: 16),
              // Mushtarak riwayaton ki sehat ek jagah wazeh.
              Text(
                t('duaSharedTitle'),
                style: TextStyle(
                  color: HW.ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(t('duaDhahabaSource'), style: HW.caption),
              const SizedBox(height: 4),
              Text(t('duaLakaSumtuSource'), style: HW.caption),
              Divider(color: HW.border, height: 32),
              // Baqi fiqh expandable.
              for (final m in others)
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(bottom: 14),
                  iconColor: HW.primary,
                  collapsedIconColor: HW.muted,
                  title: Text(
                    t(m.nameKey),
                    style: TextStyle(
                      color: HW.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  children: [_madhabBody(m, highlighted: false)],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sourceBox(_MadhabDuas m) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(HW.radiusSmall),
        color: HW.parchment,
        border: Border.all(color: HW.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.menu_book_outlined, color: HW.primary, size: 17),
          const SizedBox(width: 9),
          Expanded(child: Text(widget.t(m.sourceKey), style: HW.caption)),
        ],
      ),
    );
  }

  Widget _madhabBody(
    _MadhabDuas m, {
    required bool highlighted,
    bool showSource = true,
  }) {
    final t = widget.t;
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (highlighted) ...[
          Row(
            children: [
              Icon(Icons.star, color: HW.accent, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  t(m.nameKey),
                  style: TextStyle(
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
        if (showSource) _sourceBox(m),
      ],
    );
    if (!highlighted) return body;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(HW.radiusSmall),
        color: HW.sehriDeep,
        border: Border.all(color: HW.border),
      ),
      child: body,
    );
  }
}

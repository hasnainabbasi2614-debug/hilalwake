import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import 'design.dart';
import 'ibadat_logic.dart';
import 'nafl_page.dart' show PremiumPage;
import 'ramadan_page.dart' show Translate;
import 'store.dart';

/// Ibadat Coach (premium): namaz tracker + streak/report, qaza
/// plan, Quran Khatm planner aur Fajr/Sehri "Main uth gaya"
/// repeat alarm. Bunyadi cheezein (Quran, azan, waqt, duayein,
/// hadith, Qibla, tasbih) free rehti hain — premium sirf record,
/// plan, streak aur yaad-dehani hai. Locked haalat mein faide
/// dikhte hain aur button premium screen kholta hai.
class IbadatCoachPage extends StatefulWidget {
  const IbadatCoachPage({
    super.key,
    required this.store,
    required this.t,
    required this.onChanged,
  });
  final AppStore store;
  final Translate t;
  final Future<void> Function() onChanged;

  @override
  State<IbadatCoachPage> createState() => _IbadatCoachPageState();
}

class _IbadatCoachPageState extends State<IbadatCoachPage> {
  AppStore get store => widget.store;
  Translate get t => widget.t;
  bool get premium => store.premiumUnlocked;

  /// Tracker par dikhai dene wala din (aaj se peeche ja sakte hain,
  /// aage nahi).
  DateTime? _selectedDay;

  Future<void> _changed() async {
    await widget.onChanged();
    if (mounted) setState(() {});
  }

  Future<void> _openPremium() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            PremiumPage(store: store, t: t, onChanged: widget.onChanged),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final city = store.city;
    final location = tz.getLocation(city.timeZone);
    final localNow = tz.TZDateTime.from(DateTime.now().toUtc(), location);
    final today = DateTime(localNow.year, localNow.month, localNow.day);
    _selectedDay ??= today;
    if (_selectedDay!.isAfter(today)) _selectedDay = today;

    return Scaffold(
      appBar: AppBar(title: Text(t('ibadatCoach'))),
      body: SkyBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            if (!premium) ..._lockedView() else ..._coachView(today, localNow),
          ],
        ),
      ),
    );
  }

  // ---------------- Locked: faide + premium button ----------------
  List<Widget> _lockedView() {
    return [
      Center(child: IconBadge(Icons.workspace_premium, size: 84)),
      const SizedBox(height: 14),
      GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final benefit in t('premiumBenefits').split('\n'))
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check_circle, color: HW.primary, size: 20),
                    const SizedBox(width: 10),
                    Expanded(child: Text(benefit, style: HW.body)),
                  ],
                ),
              ),
            Divider(color: HW.border, height: 24),
            Text(t('ibadatLockedNote'), style: HW.bodyMuted),
          ],
        ),
      ),
      const SizedBox(height: 14),
      FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: HW.primary,
          foregroundColor: HW.onPrimary,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        icon: const Icon(Icons.lock_outline),
        label: Text(t('premiumTap')),
        onPressed: _openPremium,
      ),
    ];
  }

  // ---------------- Unlocked coach ----------------
  List<Widget> _coachView(DateTime today, tz.TZDateTime localNow) {
    return [
      _streakCard(today),
      SectionHeader(t('ibadatNamazTracker'), icon: Icons.mosque_outlined),
      _trackerCard(today, localNow),
      SectionHeader(t('ibadatQazaPlan'), icon: Icons.assignment_outlined),
      _qazaCard(today),
      SectionHeader(t('ibadatQuranPlan'), icon: Icons.menu_book_outlined),
      _quranCard(today),
      SectionHeader(t('ibadatWake'), icon: Icons.alarm_outlined),
      _wakeCard(today),
    ];
  }

  Widget _streakCard(DateTime today) {
    final streak = namazStreak(store.namazRecord, today);
    final fajrStreak = namazStreak(store.namazRecord, today, fajrOnly: true);
    final week = namazReport(store.namazRecord, today, 7);
    final month = namazReport(store.namazRecord, today, 30);
    Widget stat(String value, String label) => Expanded(
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                color: HW.primary,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(color: HW.muted, fontSize: 12),
          ),
        ],
      ),
    );
    return GlassCard(
      child: Column(
        children: [
          Row(
            children: [
              stat('$streak', t('ibadatStreak')),
              stat('$fajrStreak', t('ibadatFajrStreak')),
              stat(
                '${namazDoneToday(store.namazRecord, today)}/5',
                t('ibadatToday'),
              ),
            ],
          ),
          Divider(color: HW.border, height: 24),
          _reportRow(t('ibadatWeek'), week),
          const SizedBox(height: 6),
          _reportRow(t('ibadatMonth'), month),
        ],
      ),
    );
  }

  Widget _reportRow(String label, NamazReport r) {
    return Row(
      children: [
        Expanded(child: Text(label, style: HW.body)),
        Text(
          '${r.parhi + r.qaza}/${r.marked} • ${r.percent}%',
          style: TextStyle(color: HW.ink, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  Widget _trackerCard(DateTime today, tz.TZDateTime localNow) {
    final day = _selectedDay!;
    final isToday = day == today;
    final dateKey = ibadatDateKey(day);
    // Us din ke namaz waqt (aaj ki aane wali namaz tick na ho).
    final dayPrayers = store.prayersForInstant(
      tz.TZDateTime(
        tz.getLocation(store.city.timeZone),
        day.year,
        day.month,
        day.day,
        12,
      ).toUtc(),
    );
    final fmt = DateFormat.jm();
    final dateFmt = DateFormat.yMMMMEEEEd();
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: '−1',
                icon: Icon(Icons.chevron_left, color: HW.primary),
                onPressed: () => setState(
                  () => _selectedDay = day.subtract(const Duration(days: 1)),
                ),
              ),
              Expanded(
                child: Text(
                  isToday
                      ? '${t('ibadatToday')} • ${dateFmt.format(day)}'
                      : dateFmt.format(day),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: HW.ink, fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                tooltip: '+1',
                icon: Icon(
                  Icons.chevron_right,
                  color: isToday ? HW.muted : HW.primary,
                ),
                onPressed: isToday
                    ? null
                    : () => setState(
                        () => _selectedDay = day.add(const Duration(days: 1)),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          for (final prayer in ibadatPrayers) ...[
            _namazRow(
              prayer: prayer,
              timeLabel: fmt.format(dayPrayers.times[prayer]!),
              mark: store.namazRecord[dateKey]?[prayer],
              canMark: canMarkNamaz(
                date: day,
                today: today,
                prayerAt: dayPrayers.times[prayer]!,
                now: localNow,
              ),
              onMark: (mark) async {
                store.markNamaz(dateKey, prayer, mark);
                await _changed();
              },
            ),
            if (prayer != ibadatPrayers.last)
              Divider(color: HW.border, height: 14),
          ],
          const SizedBox(height: 8),
          Text(t('ibadatMarkNote'), style: HW.caption),
        ],
      ),
    );
  }

  Widget _namazRow({
    required String prayer,
    required String timeLabel,
    required String? mark,
    required bool canMark,
    required Future<void> Function(String?) onMark,
  }) {
    Widget chip(String id, String label, IconData icon) {
      final selected = mark == id;
      return ChoiceChip(
        avatar: Icon(icon, size: 16, color: selected ? HW.onPrimary : HW.muted),
        label: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
        selected: selected,
        showCheckmark: false,
        selectedColor: HW.primary,
        labelStyle: TextStyle(
          color: selected ? HW.onPrimary : HW.ink,
          fontWeight: FontWeight.w600,
        ),
        onSelected: canMark ? (_) => onMark(selected ? null : id) : null,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                prayer,
                style: TextStyle(
                  color: HW.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Flexible(
              child: Text(
                canMark ? timeLabel : t('ibadatNotYet'),
                textAlign: TextAlign.end,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: HW.muted, fontSize: 13),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            chip(namazMarkParhi, t('ibadatMarkParhi'), Icons.check_circle),
            chip(namazMarkQaza, t('ibadatMarkQaza'), Icons.history),
            chip(namazMarkMiss, t('ibadatMarkMiss'), Icons.cancel_outlined),
          ],
        ),
      ],
    );
  }

  // ---------------- Qaza plan ----------------
  Widget _qazaCard(DateTime today) {
    final plan = qazaNamazPlan(
      totalRemaining: store.qazaNamazTotal,
      dailyTarget: store.qazaDailyTarget,
      today: today,
    );
    final rozaPlan = qazaRozaPlan(
      remaining: store.qazaRozay,
      weeklyTarget: store.qazaRozaWeeklyTarget,
      today: today,
    );
    final dateFmt = DateFormat.yMMMMd();
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final prayer in qazaPrayers)
            _countRow(
              label: prayer,
              count: store.qazaNamaz[prayer] ?? 0,
              onChanged: (v) async {
                store.qazaNamaz[prayer] = v;
                await _changed();
              },
            ),
          Divider(color: HW.border, height: 22),
          _countRow(
            label: t('ibadatQazaRozay'),
            count: store.qazaRozay,
            onChanged: (v) async {
              store.qazaRozay = v;
              await _changed();
            },
          ),
          const SizedBox(height: 10),
          _targetChips(
            label: t('ibadatQazaDailyTarget'),
            values: const [1, 2, 3, 5, 10],
            selected: store.qazaDailyTarget,
            onPick: (v) async {
              store.qazaDailyTarget = v;
              await _changed();
            },
          ),
          const SizedBox(height: 8),
          _targetChips(
            label: t('ibadatQazaWeeklyTarget'),
            values: const [1, 2, 3],
            selected: store.qazaRozaWeeklyTarget,
            onPick: (v) async {
              store.qazaRozaWeeklyTarget = v;
              await _changed();
            },
          ),
          const SizedBox(height: 12),
          Text(
            plan.finishDate == null
                ? t('ibadatQazaDone')
                : '${t('ibadatQazaFinish')}: ${dateFmt.format(plan.finishDate!)}',
            style: TextStyle(color: HW.ink, fontWeight: FontWeight.w700),
          ),
          if (rozaPlan.finishDate != null) ...[
            const SizedBox(height: 4),
            Text(
              '${t('ibadatQazaRozay')}: ${dateFmt.format(rozaPlan.finishDate!)}',
              style: HW.bodyMuted,
            ),
          ],
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              t('ibadatQazaReminder'),
              style: TextStyle(color: HW.ink),
            ),
            subtitle: Text(t('ibadatQazaReminderSub')),
            value: store.qazaReminder,
            activeThumbColor: HW.primary,
            onChanged: (v) async {
              store.qazaReminder = v;
              await _changed();
            },
          ),
          Text(t('ibadatQazaNote'), style: HW.caption),
        ],
      ),
    );
  }

  Widget _countRow({
    required String label,
    required int count,
    required Future<void> Function(int) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: HW.body)),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.remove_circle_outline, color: HW.primary),
            onPressed: count <= 0 ? null : () => onChanged(count - 1),
          ),
          InkWell(
            onTap: () => _editCount(label, count, onChanged),
            child: Container(
              constraints: const BoxConstraints(minWidth: 52),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: HW.surfaceSoft,
                borderRadius: BorderRadius.circular(HW.radiusSmall),
                border: Border.all(color: HW.border),
              ),
              child: Text(
                '$count',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: HW.ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.add_circle_outline, color: HW.primary),
            onPressed: () => onChanged(count + 1),
          ),
        ],
      ),
    );
  }

  Future<void> _editCount(
    String label,
    int count,
    Future<void> Function(int) onChanged,
  ) async {
    final controller = TextEditingController(text: '$count');
    final value = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(label),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(t('close')),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext)
                    .pop(int.tryParse(controller.text.trim()) ?? count),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (value != null) await onChanged(value.clamp(0, 100000));
  }

  Widget _targetChips({
    required String label,
    required List<int> values,
    required int selected,
    required Future<void> Function(int) onPick,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: HW.body),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final v in values)
              ChoiceChip(
                label: Text('$v'),
                selected: selected == v,
                showCheckmark: false,
                selectedColor: HW.primary,
                labelStyle: TextStyle(
                  color: selected == v ? HW.onPrimary : HW.ink,
                  fontWeight: FontWeight.w700,
                ),
                onSelected: (_) => onPick(v),
              ),
          ],
        ),
      ],
    );
  }

  // ---------------- Quran Khatm planner ----------------
  Widget _quranCard(DateTime today) {
    final target = parseIbadatDateKey(store.quranPlanTargetDateKey);
    final plan = quranKhatmPlan(
      currentPage: store.lastReadPage,
      hasStarted: store.hasLastRead,
      dailyPages: store.quranDailyGoalPages,
      today: today,
      targetDate: target,
    );
    final dateFmt = DateFormat.yMMMMd();
    final progress = store.hasLastRead
        ? (store.lastReadPage / mushafTotalPages).clamp(0.0, 1.0)
        : 0.0;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${plan.remainingPages} ${t('ibadatQuranRemaining')}',
                  style: TextStyle(
                    color: HW.ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '${store.hasLastRead ? store.lastReadPage : 0}/$mushafTotalPages',
                style: TextStyle(color: HW.muted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: HW.surfaceSoft,
              color: HW.primary,
            ),
          ),
          const SizedBox(height: 14),
          _targetChips(
            label: t('ibadatQuranDaily'),
            values: const [1, 2, 5, 10, 20],
            selected: store.quranDailyGoalPages,
            onPick: (v) async {
              store.quranDailyGoalPages = v;
              await _changed();
            },
          ),
          const SizedBox(height: 10),
          if (plan.finishDate != null)
            Text(
              '${t('ibadatQuranFinish')}: ${dateFmt.format(plan.finishDate!)}',
              style: TextStyle(color: HW.ink, fontWeight: FontWeight.w700),
            ),
          const SizedBox(height: 10),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                target == null
                    ? t('ibadatQuranNoTarget')
                    : '${t('ibadatQuranTargetDate')}: ${dateFmt.format(target)}',
                style: HW.body,
              ),
              TextButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: target ?? today.add(const Duration(days: 90)),
                    firstDate: today.add(const Duration(days: 1)),
                    lastDate: today.add(const Duration(days: 3650)),
                  );
                  if (picked != null) {
                    store.quranPlanTargetDateKey = ibadatDateKey(picked);
                    await _changed();
                  }
                },
                child: Text(t('ibadatQuranTargetDate')),
              ),
              if (target != null)
                IconButton(
                  tooltip: t('close'),
                  icon: Icon(Icons.close, color: HW.muted),
                  onPressed: () async {
                    store.quranPlanTargetDateKey = '';
                    await _changed();
                  },
                ),
            ],
          ),
          if (plan.pagesPerDayForTarget != null)
            Text(
              '${plan.pagesPerDayForTarget} ${t('ibadatQuranNeedPerDay')}',
              style: HW.bodyMuted,
            ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              t('ibadatQuranRevision'),
              style: TextStyle(color: HW.ink),
            ),
            subtitle: Text(t('ibadatQuranRevisionSub')),
            value: store.quranRevisionReminder,
            activeThumbColor: HW.primary,
            onChanged: (v) async {
              store.quranRevisionReminder = v;
              await _changed();
            },
          ),
        ],
      ),
    );
  }

  // ---------------- "Main uth gaya" repeat alarm ----------------
  Widget _wakeCard(DateTime today) {
    final awakeToday = store.ibadatAwakeDateKey == ibadatDateKey(today);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t('ibadatWake'), style: TextStyle(color: HW.ink)),
            subtitle: Text(t('ibadatWakeSub')),
            value: store.ibadatWakeEnabled,
            activeThumbColor: HW.primary,
            onChanged: (v) async {
              store.ibadatWakeEnabled = v;
              await _changed();
            },
          ),
          if (store.ibadatWakeEnabled) ...[
            _targetChips(
              label: t('ibadatWakeEvery'),
              values: const [5, 10, 15],
              selected: store.ibadatWakeRepeatMinutes,
              onPick: (v) async {
                store.ibadatWakeRepeatMinutes = v;
                await _changed();
              },
            ),
            const SizedBox(height: 12),
            if (awakeToday)
              Text(t('ibadatAwakeDone'), style: HW.bodyMuted)
            else
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: HW.primary,
                  foregroundColor: HW.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.wb_sunny_outlined),
                label: Text(t('ibadatAwakeButton')),
                onPressed: () async {
                  store.ibadatAwakeDateKey = ibadatDateKey(today);
                  await _changed();
                },
              ),
          ],
        ],
      ),
    );
  }
}

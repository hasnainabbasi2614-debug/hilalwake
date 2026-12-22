import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import 'design.dart';
import 'nafl_logic.dart';
import 'prayer_logic.dart';
import 'ramadan_page.dart' show Translate;
import 'store.dart';

/// Nafli Roze section inside the Ramadan tab.
///
/// FREE for everyone: upcoming nafl fasts, virtues and sources.
/// PREMIUM: tracker/history/streak, achievements, reminders and the
/// full-year calendar. Locked features open [PremiumPage] on tap.
class NaflSection extends StatefulWidget {
  const NaflSection({
    super.key,
    required this.store,
    required this.t,
    required this.onChanged,
  });
  final AppStore store;
  final Translate t;
  final Future<void> Function() onChanged;

  @override
  State<NaflSection> createState() => _NaflSectionState();
}

class _NaflSectionState extends State<NaflSection> {
  AppStore get store => widget.store;
  Translate get t => widget.t;
  bool get premium => store.premiumUnlocked;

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
    final upcoming = upcomingNaflDays(
      today,
      days: 90,
      dawudAnchor: store.dawudAnchor,
      hijriAdjustmentDays: store.hijriAdjustmentDays,
    );
    final fmt = DateFormat.jm();
    final dateFmt = DateFormat.MMMEd();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section ka title Ramadan tab ke SectionHeader mein hai;
              // yahan sirf Premium badge (agar active ho) dikhta hai.
              if (premium) ...[
                Row(
                  children: [
                    const Icon(Icons.workspace_premium, color: HW.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        t('premiumActive'),
                        style: const TextStyle(
                          color: HW.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
              ],
              Text(
                t('naflSub'),
                style: const TextStyle(color: HW.muted, height: 1.4),
              ),
              const SizedBox(height: 6),
              Text(
                '${t('naflFreeNote')} • ${t('naflPremiumNote')}',
                style: const TextStyle(color: HW.muted, fontSize: 12),
              ),
              const SizedBox(height: 6),
              Text(
                t('naflMoonNote'),
                style: const TextStyle(color: HW.muted, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // ---- FREE: upcoming nafl fasts ----
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t('naflUpcoming'),
                style: const TextStyle(
                  color: HW.ink,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              for (final day in upcoming.take(14))
                _upcomingRow(day, today, dateFmt, fmt, location),
              const SizedBox(height: 8),
              Text(
                t('naflProhibitedNote'),
                style: const TextStyle(
                  color: HW.accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // ---- FREE: virtues & sources ----
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t('naflVirtues'),
                style: const TextStyle(
                  color: HW.ink,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              for (final def in naflDefinitions)
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  iconColor: HW.primary,
                  collapsedIconColor: HW.muted,
                  title: Text(
                    t('nafl_${def.type.id}_name'),
                    style: const TextStyle(color: HW.ink),
                  ),
                  subtitle: Text(
                    def.source,
                    style: const TextStyle(color: HW.muted, fontSize: 12),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          t('nafl_${def.type.id}_virtue'),
                          style: const TextStyle(color: HW.ink, height: 1.45),
                        ),
                      ),
                    ),
                  ],
                ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  t('naflDawudToggle'),
                  style: const TextStyle(color: HW.ink),
                ),
                value: store.dawudAnchor != null,
                activeThumbColor: HW.primary,
                activeTrackColor: HW.surfaceSoft,
                onChanged: (v) async {
                  store.dawudAnchorKey = v ? naflDateKey(today) : '';
                  await _changed();
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (premium) ..._premiumCards(today) else _lockedCard(),
      ],
    );
  }

  Widget _upcomingRow(
    NaflDay day,
    DateTime today,
    DateFormat dateFmt,
    DateFormat fmt,
    tz.Location location,
  ) {
    final prayers = store.prayersForInstant(
      tz.TZDateTime(location, day.date.year, day.date.month, day.date.day, 12),
    );
    final names = day.types.map((type) => t('nafl_${type.id}_name')).join(', ');
    final marked = store.naflMarked(day.date);
    final canMark = premium && !day.date.isAfter(today);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${dateFmt.format(day.date)} • '
                  '${store.language == 'ur' ? day.hijri.labelUrdu : day.hijri.label}',
                  style: const TextStyle(
                    color: HW.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  names,
                  style: const TextStyle(color: HW.muted, fontSize: 13),
                ),
                Text(
                  '${t('sehriEnd')} ${fmt.format(prayers.sehriEnd)} • '
                  '${t('iftar')} ${fmt.format(prayers.iftar)}',
                  style: const TextStyle(color: HW.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          if (premium)
            IconButton(
              tooltip: t('naflTracker'),
              icon: Icon(
                marked ? Icons.check_circle : Icons.circle_outlined,
                color: marked ? HW.primary : HW.muted,
              ),
              onPressed: canMark
                  ? () async {
                      await store.toggleNaflDay(day.date);
                      await _changed();
                    }
                  : null,
            )
          else
            IconButton(
              tooltip: t('premiumLocked'),
              icon: const Icon(Icons.lock_outline, color: HW.muted),
              onPressed: _openPremium,
            ),
        ],
      ),
    );
  }

  Widget _lockedCard() {
    return GlassCard(
      onTap: _openPremium,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconBadge(Icons.workspace_premium, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  t('premium'),
                  style: const TextStyle(
                    color: HW.ink,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Icon(Icons.lock_outline, color: HW.muted),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            t('premiumBenefits'),
            style: const TextStyle(color: HW.muted, height: 1.5),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  t('premiumTap'),
                  style: const TextStyle(
                    color: HW.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(Icons.arrow_forward, color: HW.primary, size: 19),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _premiumCards(DateTime today) {
    final marked = store.naflMarkedDates;
    final achievements = naflAchievements(
      marked,
      hijriAdjustmentDays: store.hijriAdjustmentDays,
    );
    final hijri = store.hijriDateFor(today.year, today.month, today.day);
    final ramadanTotal = store.rozaCount(
      hijri.month <= 9 ? hijri.year : hijri.year + 1,
    );
    return [
      GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t('naflTracker'),
              style: const TextStyle(
                color: HW.ink,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              t('naflTrackerSub'),
              style: const TextStyle(color: HW.muted, fontSize: 12),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 18,
              runSpacing: 4,
              children: [
                Text(
                  '${t('naflTotal')}: ${store.naflTotalCount}',
                  style: const TextStyle(
                    color: HW.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${t('naflStreak')}: ${naflCurrentStreak(marked, today)}',
                  style: const TextStyle(
                    color: HW.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${t('naflAllFasts')}: ${ramadanTotal + store.naflTotalCount}',
              style: const TextStyle(color: HW.muted),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t('naflAchievements'),
              style: const TextStyle(
                color: HW.ink,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                // 320dp par bhi do tile araam se aayein, overflow na ho.
                final tileWidth = ((constraints.maxWidth - 10) / 2).clamp(
                  120.0,
                  170.0,
                );
                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final achievement in achievements)
                      Container(
                        width: tileWidth,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(HW.radiusSmall),
                          color: achievement.unlocked
                              ? HW.surfaceSoft
                              : HW.parchment,
                          border: Border.all(
                            color: achievement.unlocked
                                ? HW.primary
                                : HW.border,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              achievement.unlocked
                                  ? Icons.emoji_events
                                  : Icons.lock_outline,
                              color: achievement.unlocked
                                  ? HW.primary
                                  : HW.muted,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              t('ach_${achievement.id}'),
                              style: TextStyle(
                                color: achievement.unlocked ? HW.ink : HW.muted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${achievement.progress.clamp(0, achievement.target)}'
                              ' / ${achievement.target}',
                              style: const TextStyle(color: HW.muted),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      GlassCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  t('naflReminders'),
                  style: const TextStyle(
                    color: HW.ink,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            SwitchListTile(
              secondary: const Icon(
                Icons.nightlight_outlined,
                color: HW.primary,
              ),
              title: Text(
                t('naflNightBefore'),
                style: const TextStyle(color: HW.ink),
              ),
              subtitle: Text(
                t('naflNightBeforeSub'),
                style: const TextStyle(color: HW.muted, fontSize: 12),
              ),
              value: store.naflNightBeforeReminder,
              activeThumbColor: HW.primary,
              activeTrackColor: HW.surfaceSoft,
              onChanged: (v) async {
                store.naflNightBeforeReminder = v;
                await _changed();
              },
            ),
            SwitchListTile(
              secondary: const Icon(Icons.alarm, color: HW.primary),
              title: Text(
                t('naflSehriAlarm'),
                style: const TextStyle(color: HW.ink),
              ),
              subtitle: Text(
                t('naflSehriAlarmSub'),
                style: const TextStyle(color: HW.muted, fontSize: 12),
              ),
              value: store.naflSehriAlarm,
              activeThumbColor: HW.primary,
              activeTrackColor: HW.surfaceSoft,
              onChanged: (v) async {
                store.naflSehriAlarm = v;
                await _changed();
              },
            ),
            const Divider(
              color: HW.border,
              height: 1,
              indent: 20,
              endIndent: 20,
            ),
            for (final def in naflDefinitions)
              SwitchListTile(
                dense: true,
                contentPadding: const EdgeInsets.only(left: 72, right: 16),
                title: Text(
                  t('nafl_${def.type.id}_name'),
                  style: const TextStyle(color: HW.ink),
                ),
                value: store.naflReminderTypes.contains(def.type.id),
                activeThumbColor: HW.primary,
                activeTrackColor: HW.surfaceSoft,
                onChanged: (v) async {
                  if (v) {
                    store.naflReminderTypes.add(def.type.id);
                  } else {
                    store.naflReminderTypes.remove(def.type.id);
                  }
                  await _changed();
                },
              ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      GlassCard(
        padding: EdgeInsets.zero,
        child: ListTile(
          leading: const Icon(Icons.calendar_month, color: HW.primary),
          title: Text(
            t('naflYearCalendar'),
            style: const TextStyle(color: HW.ink),
          ),
          subtitle: Text(
            t('naflYearCalendarSub'),
            style: const TextStyle(color: HW.muted, fontSize: 12),
          ),
          trailing: const Icon(Icons.chevron_right, color: HW.muted),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) =>
                  NaflYearCalendarPage(store: store, t: t, onChanged: _changed),
            ),
          ),
        ),
      ),
    ];
  }
}

/// Premium screen. Play Billing is NOT live yet: no fake purchase is
/// shown. A clearly-labelled test unlock lets Ali test premium
/// features in this test build only.
class PremiumPage extends StatefulWidget {
  const PremiumPage({
    super.key,
    required this.store,
    required this.t,
    required this.onChanged,
  });
  final AppStore store;
  final Translate t;
  final Future<void> Function() onChanged;

  @override
  State<PremiumPage> createState() => _PremiumPageState();
}

class _PremiumPageState extends State<PremiumPage> {
  AppStore get store => widget.store;
  Translate get t => widget.t;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t('premium'))),
      body: SkyBackground(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Center(child: IconBadge(Icons.workspace_premium, size: 92)),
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
                          const Icon(
                            Icons.check_circle,
                            color: HW.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Text(benefit, style: HW.body)),
                        ],
                      ),
                    ),
                  const Divider(color: HW.border, height: 26),
                  Text(
                    t('premiumPrice'),
                    style: const TextStyle(
                      color: HW.ink,
                      fontWeight: FontWeight.w700,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t('premiumComingSoon'),
                    style: const TextStyle(color: HW.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Test unlock: debug builds only. In release builds neither
            // the unlock button nor the turn-off card exists (and
            // premiumUnlocked itself is kDebugMode-gated in the store).
            if (store.showPremiumTestUnlock && store.premiumUnlocked) ...[
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      t('premiumActive'),
                      style: const TextStyle(
                        color: HW.ink,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: HW.primary,
                        side: const BorderSide(color: HW.primary),
                      ),
                      onPressed: () async {
                        store.premiumTestUnlock = false;
                        await widget.onChanged();
                        if (mounted) setState(() {});
                      },
                      child: Text(t('premiumTurnOff')),
                    ),
                  ],
                ),
              ),
            ] else if (store.showPremiumTestUnlock) ...[
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: HW.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                icon: const Icon(Icons.lock_open),
                label: Text(t('premiumTestUnlock')),
                onPressed: () async {
                  // Debug builds only (see showPremiumTestUnlock);
                  // release premium comes from real Play Billing.
                  store.premiumTestUnlock = true;
                  await widget.onChanged();
                  if (mounted) setState(() {});
                },
              ),
              const SizedBox(height: 8),
              Text(
                t('premiumTestNote'),
                style: const TextStyle(color: HW.muted, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Premium: every nafl fast of the coming Hijri year, grouped by
/// Hijri month, with marking.
class NaflYearCalendarPage extends StatefulWidget {
  const NaflYearCalendarPage({
    super.key,
    required this.store,
    required this.t,
    required this.onChanged,
  });
  final AppStore store;
  final Translate t;
  final Future<void> Function() onChanged;

  @override
  State<NaflYearCalendarPage> createState() => _NaflYearCalendarPageState();
}

class _NaflYearCalendarPageState extends State<NaflYearCalendarPage> {
  AppStore get store => widget.store;
  Translate get t => widget.t;

  @override
  Widget build(BuildContext context) {
    final location = tz.getLocation(store.city.timeZone);
    final localNow = tz.TZDateTime.from(DateTime.now().toUtc(), location);
    final today = DateTime(localNow.year, localNow.month, localNow.day);
    final days = upcomingNaflDays(
      today,
      days: 354,
      dawudAnchor: store.dawudAnchor,
      hijriAdjustmentDays: store.hijriAdjustmentDays,
    );
    final byMonth = <String, List<NaflDay>>{};
    for (final day in days) {
      byMonth
          .putIfAbsent('${day.hijri.year}-${day.hijri.month}', () => [])
          .add(day);
    }
    final dateFmt = DateFormat.MMMEd();
    return Scaffold(
      appBar: AppBar(title: Text(t('naflYearCalendar'))),
      body: SkyBackground(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              t('naflMoonNote'),
              style: const TextStyle(color: HW.muted, fontSize: 12),
            ),
            const SizedBox(height: 10),
            for (final entry in byMonth.entries)
              GlassCard(
                margin: const EdgeInsets.only(bottom: 10),
                padding: EdgeInsets.zero,
                child: ExpansionTile(
                  iconColor: HW.primary,
                  collapsedIconColor: HW.muted,
                  title: Text(
                    '${HijriDate.monthNames[entry.value.first.hijri.month - 1]} '
                    '${entry.value.first.hijri.year} AH '
                    '(${entry.value.length})',
                    style: const TextStyle(color: HW.ink),
                  ),
                  children: [
                    for (final day in entry.value)
                      ListTile(
                        dense: true,
                        title: Text(
                          '${dateFmt.format(day.date)} • ${day.hijri.label}',
                          style: const TextStyle(color: HW.ink),
                        ),
                        subtitle: Text(
                          day.types
                              .map((type) => t('nafl_${type.id}_name'))
                              .join(', '),
                          style: const TextStyle(color: HW.muted),
                        ),
                        trailing: IconButton(
                          icon: Icon(
                            store.naflMarked(day.date)
                                ? Icons.check_circle
                                : Icons.circle_outlined,
                            color: store.naflMarked(day.date)
                                ? HW.primary
                                : HW.muted,
                          ),
                          onPressed: day.date.isAfter(today)
                              ? null
                              : () async {
                                  await store.toggleNaflDay(day.date);
                                  await widget.onChanged();
                                  if (mounted) setState(() {});
                                },
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

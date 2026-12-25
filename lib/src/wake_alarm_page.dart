import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import 'design.dart';
import 'prayer_logic.dart';
import 'ramadan_page.dart' show Translate;
import 'store.dart';

/// Fajr/Sehri "Main uth gaya" repeat alarm — bilkul free feature,
/// koi lock nahi, sab ke liye free (Ali ka faisla 2026-12-25).
/// Alarm Fajr (Ramadan mein Sehri alarm) ke baad dobara bajta hai
/// jab tak user app khol kar "Main uth gaya" na dabaye — zyada se
/// zyada 3 martaba (Android ki had), koi guarantee wala daawa nahi.
///
/// Yehi control Ramadan tab ke alarm section mein bhi hai aur
/// Settings/Home se khulne walay is page par bhi.
class WakeAlarmControl extends StatefulWidget {
  const WakeAlarmControl({
    super.key,
    required this.store,
    required this.t,
    required this.onChanged,
    this.onAwake,
  });
  final AppStore store;
  final Translate t;
  final Future<void> Function() onChanged;

  /// "Main uth gaya" dabanay par (premium 5-minute check ke liye).
  final Future<void> Function()? onAwake;

  @override
  State<WakeAlarmControl> createState() => _WakeAlarmControlState();
}

class _WakeAlarmControlState extends State<WakeAlarmControl> {
  AppStore get store => widget.store;
  Translate get t => widget.t;

  Future<void> _changed() async {
    await widget.onChanged();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final localNow = tz.TZDateTime.from(
      DateTime.now().toUtc(),
      tz.getLocation(store.city.timeZone),
    );
    final today = DateTime(localNow.year, localNow.month, localNow.day);
    final awakeToday = store.awakeDateKey == dateKeyOf(today);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: Icon(Icons.alarm, color: HW.primary),
          title: Text(
            t('wakeAlarm'),
            style: TextStyle(color: HW.ink, fontWeight: FontWeight.w700),
          ),
          subtitle: Text(t('wakeAlarmSub')),
          value: store.wakeAlarmEnabled,
          activeThumbColor: HW.primary,
          activeTrackColor: HW.sehriDeep,
          onChanged: (v) async {
            store.wakeAlarmEnabled = v;
            await _changed();
          },
        ),
        if (store.wakeAlarmEnabled) ...[
          const SizedBox(height: 6),
          Text(
            t('wakeEvery'),
            style: TextStyle(color: HW.ink, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final minutes in const [5, 10, 15])
                ChoiceChip(
                  label: Text('$minutes ${t('wakeMinutes')}'),
                  selected: store.wakeRepeatMinutes == minutes,
                  selectedColor: HW.primary,
                  backgroundColor: HW.surface,
                  side: BorderSide(color: HW.border),
                  labelStyle: TextStyle(
                    color: store.wakeRepeatMinutes == minutes
                        ? HW.onPrimary
                        : HW.ink,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) async {
                    store.wakeRepeatMinutes = minutes;
                    await _changed();
                  },
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (awakeToday)
            Text(t('awakeDone'), style: HW.bodyMuted)
          else
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: HW.primary,
                foregroundColor: HW.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(Icons.wb_sunny_outlined),
              label: Text(t('awakeButton')),
              onPressed: () async {
                store.awakeDateKey = dateKeyOf(today);
                await _changed();
                await widget.onAwake?.call();
                if (mounted) setState(() {});
              },
            ),
        ],
      ],
    );
  }
}

/// Wake alarm ka apna page (Home card aur Settings se khulta hai).
class WakeAlarmPage extends StatelessWidget {
  const WakeAlarmPage({
    super.key,
    required this.store,
    required this.t,
    required this.onChanged,
    this.onAwake,
  });
  final AppStore store;
  final Translate t;
  final Future<void> Function() onChanged;
  final Future<void> Function()? onAwake;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t('wakeAlarm'))),
      body: SkyBackground(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Center(child: IconBadge(Icons.alarm, size: 92)),
            const SizedBox(height: 14),
            GlassCard(
              child: WakeAlarmControl(
                store: store,
                t: t,
                onChanged: onChanged,
                onAwake: onAwake,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

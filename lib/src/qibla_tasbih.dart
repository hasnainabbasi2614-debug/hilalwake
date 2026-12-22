import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import 'design.dart';
import 'device.dart';
import 'store.dart';

/// Qibla compass + Tasbih counter pages (Marhala 3).
///
/// Qibla direction is calculated on-device from the saved city/GPS
/// coordinates (great-circle initial bearing to the Kaaba). The
/// compass needle uses the phone's own sensors through the
/// `hilalwake/compass` platform channel; when the phone has no
/// compass sensor the page still shows the exact degree and a
/// static arrow, with plain instructions.

/// Kaaba coordinates (Masjid al-Haram, Makkah).
const kaabaLatitude = 21.4225;
const kaabaLongitude = 39.8262;

/// Initial great-circle bearing from ([lat], [lng]) to the Kaaba,
/// in degrees clockwise from true north (0..360).
double qiblaBearingDegrees(double lat, double lng) {
  final phi1 = _rad(lat);
  final phi2 = _rad(kaabaLatitude);
  final deltaLambda = _rad(kaabaLongitude - lng);
  final y = math.sin(deltaLambda) * math.cos(phi2);
  final x =
      math.cos(phi1) * math.sin(phi2) -
      math.sin(phi1) * math.cos(phi2) * math.cos(deltaLambda);
  return normalizeDegrees(_deg(math.atan2(y, x)));
}

/// Great-circle distance to the Kaaba in kilometres.
double kaabaDistanceKm(double lat, double lng) {
  const earthKm = 6371.0;
  final dPhi = _rad(kaabaLatitude - lat);
  final dLambda = _rad(kaabaLongitude - lng);
  final a =
      math.sin(dPhi / 2) * math.sin(dPhi / 2) +
      math.cos(_rad(lat)) *
          math.cos(_rad(kaabaLatitude)) *
          math.sin(dLambda / 2) *
          math.sin(dLambda / 2);
  return earthKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

double _rad(double degrees) => degrees * math.pi / 180;
double _deg(double radians) => radians * 180 / math.pi;

/// Wrap any degree value into 0..360.
double normalizeDegrees(double degrees) {
  var d = degrees % 360;
  if (d < 0) d += 360;
  return d;
}

/// Signed smallest angle from the phone's current [heading] to the
/// Qibla [bearing]: positive = turn right (clockwise), negative =
/// turn left. Range -180..180.
double relativeQiblaAngle(double bearing, double heading) {
  var diff = normalizeDegrees(bearing - heading);
  if (diff > 180) diff -= 360;
  return diff;
}

/// True when the phone is pointing at the Qibla within [tolerance]
/// degrees (default 5° — close enough for prayer, honest about
/// phone compass accuracy).
bool isFacingQibla(double bearing, double heading, {double tolerance = 5}) =>
    relativeQiblaAngle(bearing, heading).abs() <= tolerance;

/// 8-wind compass direction name for a bearing, English or Roman Urdu.
String compassDirectionName(double bearing, {required bool urdu}) {
  const en = [
    'North',
    'North-East',
    'East',
    'South-East',
    'South',
    'South-West',
    'West',
    'North-West',
  ];
  const ur = [
    'Shumal (North)',
    'Shumal-Mashriq (North-East)',
    'Mashriq (East)',
    'Junub-Mashriq (South-East)',
    'Junub (South)',
    'Junub-Maghrib (South-West)',
    'Maghrib (West)',
    'Shumal-Maghrib (North-West)',
  ];
  final index = ((normalizeDegrees(bearing) + 22.5) ~/ 45) % 8;
  return urdu ? ur[index] : en[index];
}

String _l(AppStore store, String en, String ur) =>
    store.language == 'ur' ? ur : en;

/// City-local date key (yyyy-MM-dd) for the tasbih daily count.
String cityLocalDateKey(AppStore store) {
  final local = tz.TZDateTime.from(
    DateTime.now().toUtc(),
    tz.getLocation(store.city.timeZone),
  );
  final m = local.month.toString().padLeft(2, '0');
  final d = local.day.toString().padLeft(2, '0');
  return '${local.year}-$m-$d';
}

// ---------------------------------------------------------------- Qibla

class QiblaPage extends StatefulWidget {
  const QiblaPage({super.key, required this.store, this.headingStream});

  final AppStore store;

  /// Injectable for tests; defaults to the platform compass channel.
  final Stream<({double heading, int accuracy})?>? headingStream;

  @override
  State<QiblaPage> createState() => _QiblaPageState();
}

class _QiblaPageState extends State<QiblaPage> {
  StreamSubscription<({double heading, int accuracy})?>? _sub;
  Timer? _sensorTimeout;
  double? _heading;
  int _accuracy = 3;

  /// True once we know there is no usable compass (null event,
  /// error, or nothing arrived within a few seconds).
  bool _noSensor = false;
  bool _gotEvent = false;

  AppStore get store => widget.store;
  bool get _urdu => store.language == 'ur';

  @override
  void initState() {
    super.initState();
    final stream =
        widget.headingStream ?? DeviceService().compassHeadingStream();
    _sub = stream.listen(
      (event) {
        if (!mounted) return;
        setState(() {
          _gotEvent = true;
          if (event == null) {
            _noSensor = true;
            _heading = null;
          } else {
            _noSensor = false;
            _heading = normalizeDegrees(event.heading);
            _accuracy = event.accuracy;
          }
        });
      },
      onError: (Object _) {
        if (mounted) {
          setState(() {
            _gotEvent = true;
            _noSensor = true;
            _heading = null;
          });
        }
      },
    );
    // Rotation-vector/compass sensors report within a second; if
    // nothing arrives, treat the phone as having no compass.
    _sensorTimeout = Timer(const Duration(seconds: 4), () {
      if (mounted && !_gotEvent) {
        setState(() => _noSensor = true);
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _sensorTimeout?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final city = store.city;
    final bearing = qiblaBearingDegrees(city.latitude, city.longitude);
    final distance = kaabaDistanceKm(city.latitude, city.longitude);
    final heading = _heading;
    final facing = heading != null && isFacingQibla(bearing, heading);
    // Needle angle on screen: relative to where the phone points,
    // or the absolute bearing in static (no-sensor) mode.
    final needleDegrees = heading == null
        ? bearing
        : relativeQiblaAngle(bearing, heading);

    return Scaffold(
      backgroundColor: HW.background,
      appBar: AppBar(
        backgroundColor: HW.background,
        foregroundColor: HW.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(_l(store, 'Qibla direction', 'Qibla ki simt')),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Text(
              '${city.label} • '
              '${_l(store, 'Kaaba is', 'Kaaba yahan se')} '
              '${distance.round()} km',
              style: const TextStyle(color: HW.muted, fontSize: 13.5),
            ),
            const SizedBox(height: 18),
            Center(child: _dial(needleDegrees, facing)),
            const SizedBox(height: 18),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${_l(store, 'Qibla', 'Qibla')}: '
                    '${bearing.round()}° — '
                    '${compassDirectionName(bearing, urdu: _urdu)}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: HW.primaryDark,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    facing
                        ? _l(
                            store,
                            'You are facing the Qibla. '
                                'May Allah accept your prayer.',
                            'Aap Qibla ki taraf rukh kiye hue hain. '
                                'Allah aap ki namaz qubool farmaye.',
                          )
                        : heading != null
                        ? _turnHint(relativeQiblaAngle(bearing, heading))
                        : _l(
                            store,
                            'Face ${bearing.round()}° from North '
                                '(${compassDirectionName(bearing, urdu: false)}). '
                                'The arrow above shows that direction '
                                'with North at the top.',
                            'Shumal (North) se ${bearing.round()}° ki '
                                'taraf rukh karein '
                                '(${compassDirectionName(bearing, urdu: true)}). '
                                'Upar wala teer wahi simt dikha raha hai, '
                                'Shumal upar ki taraf hai.',
                          ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: facing ? HW.primary : HW.ink,
                      fontSize: 15,
                      height: 1.45,
                      fontWeight: facing ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (_noSensor)
              GlassCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.explore_off_outlined,
                      color: HW.accent,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _l(
                          store,
                          'This phone has no compass sensor, so the '
                              'needle cannot move with the phone. The '
                              'degree above is still exact for your '
                              'city — use any compass app or the sun '
                              'to find North, then turn to that degree.',
                          'Is phone mein compass sensor nahi hai, is '
                              'liye teer phone ke sath nahi ghoomega. '
                              'Upar diya gaya degree aap ke sheher ke '
                              'liye bilkul durust hai — kisi compass '
                              'se Shumal maloom kar ke utne degree '
                              'ghoom jayein.',
                        ),
                        style: HW.bodyMuted,
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              if (_accuracy <= 1) ...[
                GlassCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.warning_amber_outlined,
                        color: HW.accent,
                        size: 22,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _l(
                            store,
                            'Compass accuracy is low right now. Move '
                                'the phone in a figure-8 a few times, '
                                'away from metal and magnets.',
                            'Compass ki durustgi abhi kam hai. Phone '
                                'ko hawa mein 8 (eight) ki shakl mein '
                                'chand dafa ghumayein, lohay aur '
                                'magnet se door rakh kar.',
                          ),
                          style: HW.bodyMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _l(
                        store,
                        'For an accurate reading',
                        'Durust simt ke liye',
                      ),
                      style: HW.cardTitle,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _l(
                        store,
                        '• Hold the phone flat, screen up.\n'
                            '• Keep it away from metal, magnets, '
                            'speakers and car dashboards.\n'
                            '• If the needle looks wrong, wave the '
                            'phone in a figure-8 to calibrate.\n'
                            '• Turn slowly until the arrow points '
                            'straight up and turns green.',
                        '• Phone ko seedha (flat) pakrein, screen upar.\n'
                            '• Lohay, magnet, speaker aur gaari ke '
                            'dashboard se door rakhein.\n'
                            '• Teer ghalat lage to phone ko 8 ki shakl '
                            'mein ghuma kar calibrate karein.\n'
                            '• Aahista ghoomein jab tak teer seedha '
                            'upar ho kar sabz na ho jaye.',
                      ),
                      style: HW.bodyMuted,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _turnHint(double relative) {
    final degrees = relative.abs().round();
    if (relative > 0) {
      return _l(
        store,
        'Turn right about $degrees°.',
        'Dayein taraf takreeban $degrees° ghoomein.',
      );
    }
    return _l(
      store,
      'Turn left about $degrees°.',
      'Bayein taraf takreeban $degrees° ghoomein.',
    );
  }

  Widget _dial(double needleDegrees, bool facing) {
    const size = 260.0;
    final needleColor = facing ? HW.primary : HW.accent;
    Widget cardinal(String label, Alignment alignment) {
      return Align(
        alignment: alignment,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Text(
            label,
            style: TextStyle(
              color: label == 'N' ? HW.primary : HW.muted,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: HW.surface,
        border: Border.all(color: facing ? HW.primary : HW.border, width: 2),
        boxShadow: [
          BoxShadow(
            color: HW.ink.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          cardinal('N', Alignment.topCenter),
          cardinal('E', Alignment.centerRight),
          cardinal('S', Alignment.bottomCenter),
          cardinal('W', Alignment.centerLeft),
          Center(
            child: Transform.rotate(
              angle: needleDegrees * math.pi / 180,
              child: Icon(Icons.navigation, size: 120, color: needleColor),
            ),
          ),
          Center(
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: HW.primaryDark,
                border: Border.all(color: Colors.white, width: 2.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Tasbih

/// Dhikr labels for [AppStore.tasbihDhikrIds]: (Arabic, Roman).
const tasbihDhikrLabels = <String, (String, String)>{
  'subhanallah': ('سُبْحَانَ ٱللَّٰهِ', 'SubhanAllah'),
  'alhamdulillah': ('ٱلْحَمْدُ لِلَّٰهِ', 'Alhamdulillah'),
  'allahu_akbar': ('ٱللَّٰهُ أَكْبَرُ', 'Allahu Akbar'),
  'astaghfirullah': ('أَسْتَغْفِرُ ٱللَّٰهَ', 'Astaghfirullah'),
  'la_ilaha_illallah': ('لَا إِلَٰهَ إِلَّا ٱللَّٰهُ', 'La ilaha illallah'),
  'durood': (
    'ٱللَّٰهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ',
    'Allahumma salli ala Muhammad',
  ),
};

class TasbihPage extends StatefulWidget {
  const TasbihPage({super.key, required this.store, required this.onSave});

  final AppStore store;

  /// Persist only (no alarm rescheduling needed for a counter).
  final Future<void> Function() onSave;

  @override
  State<TasbihPage> createState() => _TasbihPageState();
}

class _TasbihPageState extends State<TasbihPage> {
  AppStore get store => widget.store;

  @override
  void initState() {
    super.initState();
    store.ensureTasbihDay(cityLocalDateKey(store));
  }

  Future<void> _tap() async {
    final completed = store.incrementTasbih();
    if (mounted) setState(() {});
    try {
      if (completed) {
        // Round complete: strong vibration so it is felt without
        // looking at the screen.
        await HapticFeedback.vibrate();
      } else {
        await HapticFeedback.lightImpact();
      }
    } catch (_) {
      // Vibration na ho to bhi ginti chalti rahe.
    }
    await widget.onSave();
    if (mounted) setState(() {});
  }

  Future<void> _confirmReset() async {
    if (store.tasbihCount == 0 && store.tasbihTodayTotal == 0) return;
    final label = tasbihDhikrLabels[store.tasbihDhikr]?.$2 ?? '';
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_l(store, 'Reset count?', 'Ginti reset karein?')),
        content: Text(
          _l(
            store,
            'Pakka? Today\'s $label count '
                '(${store.tasbihTodayTotal}) will be cleared. '
                'Other dhikr counts stay.',
            'Pakka? Aaj ki $label ginti (${store.tasbihTodayTotal}) '
                'mit jayegi. Baqi zikr ki ginti waisi hi rahegi.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(_l(store, 'No, keep it', 'Nahi, rehne dein')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(_l(store, 'Yes, reset', 'Haan, reset karein')),
          ),
        ],
      ),
    );
    if (sure != true) return;
    store.resetTasbih();
    await widget.onSave();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final progress = store.tasbihTarget == 0
        ? 0.0
        : store.tasbihCount / store.tasbihTarget;
    return Scaffold(
      backgroundColor: HW.background,
      appBar: AppBar(
        backgroundColor: HW.background,
        foregroundColor: HW.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(_l(store, 'Tasbih counter', 'Tasbih counter')),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Text(
              _l(
                store,
                'Tap the circle for each dhikr. The count is saved '
                    'for today and starts fresh tomorrow.',
                'Har zikr par gol dairay ko dabayein. Ginti aaj ke '
                    'liye save rehti hai, kal nayi shuru hogi.',
              ),
              style: const TextStyle(
                color: HW.muted,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final id in AppStore.tasbihDhikrIds)
                  ChoiceChip(
                    label: Text(
                      store.tasbihTotalFor(id) > 0
                          ? '${tasbihDhikrLabels[id]!.$2} '
                                '(${store.tasbihTotalFor(id)})'
                          : tasbihDhikrLabels[id]!.$2,
                    ),
                    selected: store.tasbihDhikr == id,
                    selectedColor: HW.primary,
                    backgroundColor: HW.surface,
                    side: const BorderSide(color: HW.border),
                    labelStyle: TextStyle(
                      color: store.tasbihDhikr == id ? Colors.white : HW.ink,
                      fontWeight: FontWeight.w700,
                    ),
                    onSelected: (_) async {
                      store.tasbihDhikr = id;
                      await widget.onSave();
                      if (mounted) setState(() {});
                    },
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Center(
              child: Text(
                tasbihDhikrLabels[store.tasbihDhikr]!.$1,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  color: HW.primaryDark,
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Center(
              child: Semantics(
                button: true,
                label: _l(store, 'Count one', 'Ek ginti badhayein'),
                child: Material(
                  color: HW.primary,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _tap,
                    child: SizedBox(
                      width: 230,
                      height: 230,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 206,
                            height: 206,
                            child: CircularProgressIndicator(
                              value: progress,
                              strokeWidth: 7,
                              color: Colors.white,
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.25,
                              ),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${store.tasbihCount}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 64,
                                  fontWeight: FontWeight.w800,
                                  height: 1.05,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                              Text(
                                '/ ${store.tasbihTarget}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 22),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${_l(store, 'Today', 'Aaj')} '
                    '${tasbihDhikrLabels[store.tasbihDhikr]!.$2}: '
                    '${store.tasbihTodayTotal}'
                    '  •  '
                    '${_l(store, 'All dhikr', 'Kul zikr')}: '
                    '${store.tasbihTodayGrandTotal}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: HW.ink,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _l(store, 'Round target', 'Ek round ki ginti'),
                    style: const TextStyle(
                      color: HW.muted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final target in const [33, 99])
                        ChoiceChip(
                          label: Text('$target'),
                          selected: store.tasbihTarget == target,
                          selectedColor: HW.primary,
                          backgroundColor: HW.surface,
                          side: const BorderSide(color: HW.border),
                          labelStyle: TextStyle(
                            color: store.tasbihTarget == target
                                ? Colors.white
                                : HW.ink,
                            fontWeight: FontWeight.w700,
                          ),
                          onSelected: (_) async {
                            store.tasbihTarget = target;
                            if (store.tasbihCount >= target) {
                              store.tasbihCount = 0;
                            }
                            await widget.onSave();
                            if (mounted) setState(() {});
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.restart_alt),
                    label: Text(
                      _l(store, 'Reset count', 'Ginti dobara shuru karein'),
                    ),
                    onPressed: _confirmReset,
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

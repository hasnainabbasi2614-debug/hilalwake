import 'package:flutter_test/flutter_test.dart';
import 'package:hilalwake/src/cities.dart';
import 'package:hilalwake/src/prayer_logic.dart';
import 'package:timezone/data/latest.dart' as tzdata;

void main() {
  setUpAll(() => tzdata.initializeTimeZones());

  final karachi = cityById('karachi');
  // A fixed winter date so times are stable.
  final instant = DateTime.utc(2026, 12, 15, 0, 0);

  test('Karachi prayer times are ordered and sane', () {
    final day = prayersFor(karachi, instant, 'karachi', 'hanafi');
    final order = ['Fajr', 'Sunrise', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];
    for (var i = 1; i < order.length; i++) {
      expect(
        day.times[order[i]]!.isAfter(day.times[order[i - 1]]!),
        isTrue,
        reason: '${order[i]} should be after ${order[i - 1]}',
      );
    }
    // Karachi Fajr in mid-December is roughly 05:30-06:15 PKT,
    // Maghrib roughly 17:45-18:15 PKT.
    expect(day.fajr.hour, inInclusiveRange(5, 6));
    expect(day.maghrib.hour, 17);
    expect(day.fajr.timeZoneName, contains('PKT'));
  });

  test('Iftar equals Maghrib and Sehri end equals Fajr', () {
    final day = prayersFor(karachi, instant, 'karachi', 'hanafi');
    expect(day.iftar, day.maghrib);
    expect(day.sehriEnd, day.fajr);
  });

  test('Sehri wake alarm is exactly 1 hour before Sehri ends', () {
    final day = prayersFor(karachi, instant, 'karachi', 'hanafi');
    expect(
      day.sehriEnd.difference(day.sehriWakeAlarm),
      const Duration(hours: 1),
    );
  });

  test('Hanafi Asr is later than Shafi Asr', () {
    final hanafi = prayersFor(karachi, instant, 'karachi', 'hanafi');
    final shafi = prayersFor(karachi, instant, 'karachi', 'shafi');
    expect(hanafi.times['Asr']!.isAfter(shafi.times['Asr']!), isTrue);
  });

  test('London times use London time zone, not Karachi', () {
    final london = cityById('london');
    final day = prayersFor(london, instant, 'muslim_world_league', 'shafi');
    // London Maghrib in mid-December is before 16:30 local.
    expect(day.maghrib.hour, lessThan(17));
    expect(day.maghrib.timeZoneName, isNot(contains('PKT')));
  });

  test('nextPrayer returns a future prayer', () {
    final now = DateTime.utc(2026, 12, 15, 3, 0); // 08:00 PKT
    final next = nextPrayer(karachi, now, 'karachi', 'hanafi');
    expect(next.at.isAfter(now), isTrue);
    expect(next.name, 'Dhuhr');
  });

  test('Hijri conversion: Ramadan 1448 falls in Feb 2027', () {
    // 1 Ramadan 1448 is expected around 8 Feb 2027 (tabular).
    final h = hijriFromGregorian(2027, 2, 10);
    expect(h.month, 9, reason: 'expected Ramadan, got ${h.label}');
    expect(h.year, 1448);
    expect(isRamadanDay('auto', 2027, 2, 10), isTrue);
    expect(isRamadanDay('auto', 2026, 12, 15), isFalse);
  });

  test('Ramadan manual override wins over calendar', () {
    expect(isRamadanDay('on', 2026, 12, 15), isTrue);
    expect(isRamadanDay('off', 2027, 2, 10), isFalse);
  });

  test('countdown formatting', () {
    expect(formatCountdown(const Duration(hours: 2, minutes: 5)), '2h 5m');
    expect(formatCountdown(const Duration(minutes: 3, seconds: 9)), '3m 9s');
    expect(formatCountdown(const Duration(seconds: -5)), '0s');
  });
}

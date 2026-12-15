import 'package:adhan/adhan.dart';
import 'package:timezone/timezone.dart' as tz;

import 'cities.dart';

const methodLabels = <String, String>{
  'karachi': 'Karachi (Univ. of Islamic Sciences)',
  'muslim_world_league': 'Muslim World League',
  'umm_al_qura': 'Umm al-Qura (Makkah)',
  'dubai': 'Dubai / Gulf',
  'moon_sighting_committee': 'Moon Sighting Committee',
  'north_america': 'ISNA (North America)',
  'egyptian': 'Egyptian General Authority',
  'kuwait': 'Kuwait',
  'qatar': 'Qatar',
  'singapore': 'Singapore',
  'turkey': 'Diyanet (Türkiye)',
  'tehran': 'Tehran',
};

CalculationMethod methodFromName(String name) {
  return CalculationMethod.values.firstWhere(
    (m) => m.name == name,
    orElse: () => CalculationMethod.karachi,
  );
}

class DayPrayers {
  DayPrayers(this.city, this.times);
  final City city;
  final Map<String, tz.TZDateTime> times; // Fajr..Isha in city time zone
  tz.TZDateTime get fajr => times['Fajr']!;
  tz.TZDateTime get maghrib => times['Maghrib']!;

  /// Sehri ends at Fajr (true dawn).
  tz.TZDateTime get sehriEnd => fajr;

  /// Iftar is at Maghrib (sunset).
  tz.TZDateTime get iftar => maghrib;

  /// Ramadan wake-up alarm: [minutes] before Sehri ends (user's choice,
  /// default 60).
  tz.TZDateTime sehriWakeAlarmAt(int minutes) =>
      sehriEnd.subtract(Duration(minutes: minutes));

  /// Default Ramadan wake-up alarm: one hour before Sehri ends.
  tz.TZDateTime get sehriWakeAlarm => sehriWakeAlarmAt(60);
}

/// The five prayers that get an azan alarm (Sunrise does not).
const azanPrayers = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];

/// Sehri wake-up offset choices offered in Settings (minutes before
/// Sehri ends).
const sehriWakeMinuteOptions = [30, 45, 60, 90, 120];

/// Should an azan alarm be scheduled for [prayer]? Master switch off
/// silences everything; otherwise each prayer has its own on/off.
bool shouldScheduleAzan({
  required bool masterEnabled,
  required Set<String> disabledPrayers,
  required String prayer,
}) {
  if (!azanPrayers.contains(prayer)) return false;
  return masterEnabled && !disabledPrayers.contains(prayer);
}

/// Calculate prayer times offline for [city] on the calendar date that
/// [instant] falls on in the city's own time zone.
DayPrayers prayersFor(
  City city,
  DateTime instant,
  String method,
  String madhab,
) {
  final location = tz.getLocation(city.timeZone);
  final local = tz.TZDateTime.from(instant.toUtc(), location);
  final params = methodFromName(method).getParameters();
  params.madhab = madhab == 'shafi' ? Madhab.shafi : Madhab.hanafi;
  final pt = PrayerTimes.utc(
    Coordinates(city.latitude, city.longitude),
    DateComponents(local.year, local.month, local.day),
    params,
  );
  tz.TZDateTime conv(DateTime utc) => tz.TZDateTime.from(utc.toUtc(), location);
  return DayPrayers(city, {
    'Fajr': conv(pt.fajr),
    'Sunrise': conv(pt.sunrise),
    'Dhuhr': conv(pt.dhuhr),
    'Asr': conv(pt.asr),
    'Maghrib': conv(pt.maghrib),
    'Isha': conv(pt.isha),
  });
}

class NextPrayer {
  const NextPrayer(this.name, this.at);
  final String name;
  final tz.TZDateTime at;
}

NextPrayer nextPrayer(City city, DateTime now, String method, String madhab) {
  final today = prayersFor(city, now, method, madhab);
  for (final entry in today.times.entries) {
    if (entry.key == 'Sunrise') continue;
    if (entry.value.isAfter(now.toUtc())) {
      return NextPrayer(entry.key, entry.value);
    }
  }
  final tomorrow = prayersFor(
    city,
    now.add(const Duration(days: 1)),
    method,
    madhab,
  );
  return NextPrayer('Fajr', tomorrow.fajr);
}

String formatCountdown(Duration d) {
  if (d.isNegative) d = Duration.zero;
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  final s = d.inSeconds.remainder(60);
  if (h > 0) return '${h}h ${m}m';
  if (m > 0) return '${m}m ${s}s';
  return '${s}s';
}

/// --- Hijri (tabular / Kuwaiti algorithm) ---
/// Pure arithmetic conversion. It can differ by one day from local moon
/// sighting, which is why the app also offers a manual Ramadan override.
class HijriDate {
  const HijriDate(this.year, this.month, this.day);
  final int year;
  final int month;
  final int day;

  static const monthNames = [
    'Muharram',
    'Safar',
    'Rabi al-Awwal',
    'Rabi al-Thani',
    'Jumada al-Awwal',
    'Jumada al-Thani',
    'Rajab',
    "Sha'ban",
    'Ramadan',
    'Shawwal',
    "Dhul-Qa'dah",
    'Dhul-Hijjah',
  ];

  String get label => '$day ${monthNames[month - 1]} $year AH';
  bool get isRamadan => month == 9;
}

HijriDate hijriFromGregorian(int year, int month, int day) {
  // Gregorian -> Julian Day Number
  final a = (14 - month) ~/ 12;
  final y = year + 4800 - a;
  final m = month + 12 * a - 3;
  final jd =
      day +
      ((153 * m + 2) ~/ 5) +
      365 * y +
      y ~/ 4 -
      y ~/ 100 +
      y ~/ 400 -
      32045;
  // Julian Day -> tabular Islamic (Kuwaiti algorithm)
  var l = jd - 1948440 + 10632;
  final n = (l - 1) ~/ 10631;
  l = l - 10631 * n + 354;
  final j =
      ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) +
      (l ~/ 5670) * ((43 * l) ~/ 15238);
  l =
      l -
      ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
      (j ~/ 16) * ((15238 * j) ~/ 43) +
      29;
  final hMonth = (24 * l) ~/ 709;
  final hDay = l - (709 * hMonth) ~/ 24;
  final hYear = 30 * n + j - 30;
  return HijriDate(hYear, hMonth, hDay);
}

/// Ramadan mode setting: 'auto' (Hijri month 9), 'on', or 'off'.
bool isRamadanDay(String setting, int year, int month, int day) {
  if (setting == 'on') return true;
  if (setting == 'off') return false;
  return hijriFromGregorian(year, month, day).isRamadan;
}

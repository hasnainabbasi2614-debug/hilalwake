import 'package:adhan/adhan.dart';
import 'package:timezone/timezone.dart' as tz;

import 'cities.dart';

/// Plain names a normal user recognises (which region each method is
/// for), not institute names.
const methodLabels = <String, String>{
  'karachi': 'Karachi (Pakistan / India)',
  'muslim_world_league': 'Muslim World League (Europe / worldwide)',
  'umm_al_qura': 'Makkah (Saudi Arabia)',
  'dubai': 'Dubai (UAE / Gulf)',
  'moon_sighting_committee': 'Moon Sighting (America)',
  'north_america': 'ISNA (North America)',
  'egyptian': 'Egypt',
  'kuwait': 'Kuwait',
  'qatar': 'Qatar',
  'singapore': 'Singapore',
  'turkey': 'Türkiye (Diyanet)',
  'tehran': 'Tehran (Iran)',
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

/// Every time the user may shift by a few minutes to match their local
/// mosque timetable (Sunrise included: it bounds Fajr/Sehri display).
const prayerAdjustmentKeys = [
  'Fajr',
  'Sunrise',
  'Dhuhr',
  'Asr',
  'Maghrib',
  'Isha',
];

/// Per-prayer minute adjustment range (inclusive). Wide enough for
/// mosque-timetable differences, narrow enough to stay sane.
const prayerAdjustmentMinMinutes = -30;
const prayerAdjustmentMaxMinutes = 30;

int clampPrayerAdjustmentMinutes(int minutes) =>
    minutes.clamp(prayerAdjustmentMinMinutes, prayerAdjustmentMaxMinutes);

/// Clean an arbitrary adjustments map: unknown keys dropped, values
/// clamped, zeroes removed (so "no adjustment" is the empty map).
Map<String, int> normalizePrayerAdjustments(Map<String, int> raw) {
  final result = <String, int>{};
  for (final key in prayerAdjustmentKeys) {
    final value = clampPrayerAdjustmentMinutes(raw[key] ?? 0);
    if (value != 0) result[key] = value;
  }
  return result;
}

/// Sehri wake-up offset choices offered in Settings (minutes before
/// Sehri ends).
const sehriWakeMinuteOptions = [30, 45, 60, 90, 120];

/// Custom Sehri wake-up offset range (minutes before Sehri ends).
const sehriWakeMinMinutes = 5;
const sehriWakeMaxMinutes = 180;

int clampSehriWakeMinutes(int minutes) =>
    minutes.clamp(sehriWakeMinMinutes, sehriWakeMaxMinutes);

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
///
/// [adjustments] shifts individual prayers by whole minutes (user's
/// mosque-timetable correction, see [prayerAdjustmentKeys]); values are
/// clamped to ±30. Because Sehri end = Fajr and Iftar = Maghrib, those
/// move with their prayer automatically.
DayPrayers prayersFor(
  City city,
  DateTime instant,
  String method,
  String madhab, {
  Map<String, int> adjustments = const {},
}) {
  final location = tz.getLocation(city.timeZone);
  final local = tz.TZDateTime.from(instant.toUtc(), location);
  final params = methodFromName(method).getParameters();
  params.madhab = madhab == 'shafi' ? Madhab.shafi : Madhab.hanafi;
  final pt = PrayerTimes.utc(
    Coordinates(city.latitude, city.longitude),
    DateComponents(local.year, local.month, local.day),
    params,
  );
  tz.TZDateTime conv(String prayer, DateTime utc) {
    final minutes = clampPrayerAdjustmentMinutes(adjustments[prayer] ?? 0);
    return tz.TZDateTime.from(
      utc.toUtc(),
      location,
    ).add(Duration(minutes: minutes));
  }

  return DayPrayers(city, {
    'Fajr': conv('Fajr', pt.fajr),
    'Sunrise': conv('Sunrise', pt.sunrise),
    'Dhuhr': conv('Dhuhr', pt.dhuhr),
    'Asr': conv('Asr', pt.asr),
    'Maghrib': conv('Maghrib', pt.maghrib),
    'Isha': conv('Isha', pt.isha),
  });
}

class NextPrayer {
  const NextPrayer(this.name, this.at);
  final String name;
  final tz.TZDateTime at;
}

NextPrayer nextPrayer(
  City city,
  DateTime now,
  String method,
  String madhab, {
  Map<String, int> adjustments = const {},
}) {
  final today = prayersFor(city, now, method, madhab, adjustments: adjustments);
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
    adjustments: adjustments,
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

  static const monthNamesUrdu = [
    'محرم',
    'صفر',
    'ربیع الاول',
    'ربیع الثانی',
    'جمادی الاول',
    'جمادی الثانی',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذوالقعدہ',
    'ذوالحجہ',
  ];

  String get label => '$day ${monthNames[month - 1]} $year AH';
  String get labelUrdu => '$day ${monthNamesUrdu[month - 1]} $year ہجری';
  bool get isRamadan => month == 9;

  @override
  bool operator ==(Object other) =>
      other is HijriDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => label;
}

/// User's Hijri date correction range (days), to match local moon
/// sighting. +1 means the shown Hijri date is one day ahead of the
/// tabular date (local month started a day earlier), -1 one day behind.
const hijriAdjustmentMinDays = -2;
const hijriAdjustmentMaxDays = 2;

int clampHijriAdjustmentDays(int days) =>
    days.clamp(hijriAdjustmentMinDays, hijriAdjustmentMaxDays);

/// Tabular Hijri date for a Gregorian calendar date, shifted by the
/// user's [adjustmentDays] moon-sighting correction (clamped to ±2).
/// Every Hijri display/decision (home, widget, Ramadan, nafl) must go
/// through this with the store's adjustment so they never disagree.
HijriDate hijriFromGregorian(
  int year,
  int month,
  int day, {
  int adjustmentDays = 0,
}) {
  final shift = clampHijriAdjustmentDays(adjustmentDays);
  if (shift != 0) {
    final shifted = DateTime.utc(year, month, day).add(Duration(days: shift));
    year = shifted.year;
    month = shifted.month;
    day = shifted.day;
  }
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
/// [hijriAdjustmentDays] applies the user's moon-sighting correction in
/// 'auto' mode, so Ramadan starts/ends on the locally sighted day.
bool isRamadanDay(
  String setting,
  int year,
  int month,
  int day, {
  int hijriAdjustmentDays = 0,
}) {
  if (setting == 'on') return true;
  if (setting == 'off') return false;
  return hijriFromGregorian(
    year,
    month,
    day,
    adjustmentDays: hijriAdjustmentDays,
  ).isRamadan;
}

/// Tabular Hijri month length (odd months 30, even 29; Dhul-Hijjah 30 in
/// leap years of the 30-year cycle).
int hijriMonthLength(int year, int month) {
  if (month == 12) {
    const leapYears = {2, 5, 7, 10, 13, 16, 18, 21, 24, 26, 29};
    return leapYears.contains(((year - 1) % 30) + 1) ? 30 : 29;
  }
  return month.isOdd ? 30 : 29;
}

/// Days from [hijri] until 1 Ramadan (0 when Ramadan has started).
/// Tabular estimate — actual start depends on moon sighting.
int daysUntilRamadan(HijriDate hijri) {
  if (hijri.month == 9) return 0;
  var days = hijriMonthLength(hijri.year, hijri.month) - hijri.day;
  var month = hijri.month;
  var year = hijri.year;
  while (true) {
    month++;
    if (month > 12) {
      month = 1;
      year++;
    }
    if (month == 9) break;
    days += hijriMonthLength(year, month);
  }
  return days + 1;
}

/// Which Ramadan fast/day it is, or null outside Ramadan.
int? ramadanDayNumber(HijriDate hijri) => hijri.month == 9 ? hijri.day : null;

/// Hijri year of the Ramadan being tracked (this year's if it has not
/// passed, otherwise next year's).
int trackedRamadanYear(HijriDate hijri) =>
    hijri.month <= 9 ? hijri.year : hijri.year + 1;

/// True on the Maghrib that begins an odd night of the last ten
/// (21st, 23rd, 25th, 27th, 29th): the night starts at sunset of the
/// preceding day (20th, 22nd, 24th, 26th, 28th).
bool isLaylatulQadrEve(HijriDate hijri) =>
    hijri.month == 9 && const {20, 22, 24, 26, 28}.contains(hijri.day);

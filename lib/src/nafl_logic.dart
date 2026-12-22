import 'prayer_logic.dart';

/// Nafli (voluntary) fasts — authentic, source-backed definitions and
/// pure calendar/achievement logic.
///
/// Hijri dates here are tabular (see [hijriFromGregorian]) and can
/// differ by one day from local moon sighting; the UI says so clearly.

/// The kinds of nafl fast HilalWake knows about. [id] is stable and is
/// what gets stored in reminder settings.
enum NaflType {
  monThu('monThu'),
  ayyamBeed('ayyamBeed'),
  ashura('ashura'),
  arafah('arafah'),
  shawwalSix('shawwalSix'),
  shaban('shaban'),
  muharram('muharram'),
  dawud('dawud');

  const NaflType(this.id);
  final String id;

  static NaflType? fromId(String id) {
    for (final type in values) {
      if (type.id == id) return type;
    }
    return null;
  }
}

/// One authentic nafl fast: virtue text lives in the UI strings
/// (`nafl_<id>_name` / `nafl_<id>_virtue`), the source citation is
/// language-neutral and kept here so it can never drift from the logic.
class NaflDefinition {
  const NaflDefinition(this.type, this.source);
  final NaflType type;
  final String source;
}

const naflDefinitions = <NaflDefinition>[
  NaflDefinition(
    NaflType.monThu,
    'Sunan al-Tirmidhi 747; Sahih Muslim 1162 (Monday)',
  ),
  NaflDefinition(
    NaflType.ayyamBeed,
    'Sunan al-Tirmidhi 761; Sunan Abi Dawud 2449',
  ),
  NaflDefinition(
    NaflType.ashura,
    'Sahih Muslim 1162 (Ashura), 1134 (9th with 10th)',
  ),
  NaflDefinition(NaflType.arafah, 'Sahih Muslim 1162'),
  NaflDefinition(NaflType.shawwalSix, 'Sahih Muslim 1164'),
  NaflDefinition(NaflType.shaban, 'Sahih al-Bukhari 1969; Sahih Muslim 1156'),
  NaflDefinition(NaflType.muharram, 'Sahih Muslim 1163'),
  NaflDefinition(NaflType.dawud, 'Sahih al-Bukhari 1979; Sahih Muslim 1159'),
];

/// Days on which fasting is prohibited: Eid al-Fitr (1 Shawwal),
/// Eid al-Adha (10 Dhul-Hijjah) and the days of Tashreeq
/// (11–13 Dhul-Hijjah). Source: Sahih Muslim 1141 (Tashreeq),
/// Sahih al-Bukhari 1990 / Sahih Muslim 1137 (the two Eids).
bool isFastingProhibited(HijriDate hijri) {
  if (hijri.month == 10 && hijri.day == 1) return true; // Eid al-Fitr
  if (hijri.month == 12 && hijri.day >= 10 && hijri.day <= 13) {
    return true; // Eid al-Adha + Tashreeq
  }
  return false;
}

/// Date-only key used for tracker storage: "yyyy-MM-dd" (Gregorian,
/// city-local calendar date).
String naflDateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

DateTime? parseNaflDateKey(String key) {
  final parts = key.split('-');
  if (parts.length != 3) return null;
  final y = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  final d = int.tryParse(parts[2]);
  if (y == null || m == null || d == null) return null;
  return DateTime(y, m, d);
}

/// Which nafl fasts fall on a Gregorian calendar [date] (city-local).
///
/// Ramadan days return empty (those fasts are fard, tracked separately)
/// and prohibited days (Eidain/Tashreeq) always return empty.
/// [dawudAnchor] enables the alternate-day fast of Dawud (peace be
/// upon him): the anchor day itself is a fast day, then every second
/// day. Null anchor = that fast is not being followed.
/// [hijriAdjustmentDays] is the user's moon-sighting correction, so
/// Ayyam-e-Beed/Ashura/Arafah etc. land on the locally sighted day.
Set<NaflType> naflTypesOn(
  DateTime date, {
  DateTime? dawudAnchor,
  int hijriAdjustmentDays = 0,
}) {
  final hijri = hijriFromGregorian(
    date.year,
    date.month,
    date.day,
    adjustmentDays: hijriAdjustmentDays,
  );
  if (hijri.isRamadan) return const {};
  if (isFastingProhibited(hijri)) return const {};

  final types = <NaflType>{};
  if (date.weekday == DateTime.monday || date.weekday == DateTime.thursday) {
    types.add(NaflType.monThu);
  }
  if (hijri.day >= 13 && hijri.day <= 15) {
    types.add(NaflType.ayyamBeed);
  }
  if (hijri.month == 1 && (hijri.day == 9 || hijri.day == 10)) {
    types.add(NaflType.ashura);
  }
  if (hijri.month == 12 && hijri.day == 9) {
    types.add(NaflType.arafah);
  }
  // Six of Shawwal: any six days after Eid; the calendar suggests the
  // first six days after Eid (2–7 Shawwal), achievements count any
  // six marked days inside Shawwal.
  if (hijri.month == 10 && hijri.day >= 2 && hijri.day <= 7) {
    types.add(NaflType.shawwalSix);
  }
  // Sha'ban: the Prophet ﷺ fasted most of it. The last day (day of
  // doubt) is left out.
  if (hijri.month == 8 && hijri.day <= 28) {
    types.add(NaflType.shaban);
  }
  // Muharram: best fasts after Ramadan. 9/10 are listed as Ashura.
  if (hijri.month == 1 && hijri.day != 9 && hijri.day != 10) {
    types.add(NaflType.muharram);
  }
  if (dawudAnchor != null) {
    final anchor = DateTime(
      dawudAnchor.year,
      dawudAnchor.month,
      dawudAnchor.day,
    );
    final day = DateTime(date.year, date.month, date.day);
    final diff = day.difference(anchor).inDays;
    if (diff >= 0 && diff.isEven) types.add(NaflType.dawud);
  }
  return types;
}

/// One upcoming nafl-fast day.
class NaflDay {
  const NaflDay(this.date, this.hijri, this.types);
  final DateTime date; // Gregorian calendar date (city-local)
  final HijriDate hijri;
  final Set<NaflType> types;
}

/// Upcoming nafl days from [from] (inclusive) for [days] days ahead.
List<NaflDay> upcomingNaflDays(
  DateTime from, {
  int days = 90,
  DateTime? dawudAnchor,
  int hijriAdjustmentDays = 0,
}) {
  final start = DateTime(from.year, from.month, from.day);
  final result = <NaflDay>[];
  for (var i = 0; i < days; i++) {
    final date = start.add(Duration(days: i));
    final types = naflTypesOn(
      date,
      dawudAnchor: dawudAnchor,
      hijriAdjustmentDays: hijriAdjustmentDays,
    );
    if (types.isEmpty) continue;
    result.add(
      NaflDay(
        date,
        hijriFromGregorian(
          date.year,
          date.month,
          date.day,
          adjustmentDays: hijriAdjustmentDays,
        ),
        types,
      ),
    );
  }
  return result;
}

/// Should a reminder/alarm be scheduled for a nafl day? Premium gate:
/// reminders are a premium feature, so nothing is scheduled without
/// premium, and only for the fast types the user switched on.
bool shouldScheduleNaflReminder({
  required bool premiumUnlocked,
  required Set<String> enabledTypeIds,
  required Set<NaflType> dayTypes,
}) {
  if (!premiumUnlocked) return false;
  return dayTypes.any((type) => enabledTypeIds.contains(type.id));
}

/// --- Achievements (premium) ---

class NaflAchievement {
  const NaflAchievement(this.id, this.progress, this.target);
  final String id;
  final int progress;
  final int target;
  bool get unlocked => progress >= target;
}

/// Longest run of consecutive weeks (Mon–Sun) in which both the Monday
/// and Thursday fasts were marked.
int monThuWeekStreak(Set<DateTime> marked) {
  // Map week-start (Monday) -> which of Mon/Thu were kept.
  final weeks = <DateTime, Set<int>>{};
  for (final date in marked) {
    if (date.weekday != DateTime.monday && date.weekday != DateTime.thursday) {
      continue;
    }
    final monday = DateTime(
      date.year,
      date.month,
      date.day - (date.weekday - DateTime.monday),
    );
    weeks.putIfAbsent(monday, () => {}).add(date.weekday);
  }
  final complete =
      weeks.entries
          .where(
            (e) =>
                e.value.contains(DateTime.monday) &&
                e.value.contains(DateTime.thursday),
          )
          .map((e) => e.key)
          .toList()
        ..sort();
  var best = 0;
  var run = 0;
  DateTime? previous;
  for (final monday in complete) {
    run = (previous != null && monday.difference(previous).inDays == 7)
        ? run + 1
        : 1;
    if (run > best) best = run;
    previous = monday;
  }
  return best;
}

/// Current streak: consecutive marked nafl days ending today or
/// yesterday (a streak is not broken until a full day passes).
int naflCurrentStreak(Set<DateTime> marked, DateTime today) {
  final days = marked.map((d) => DateTime(d.year, d.month, d.day)).toSet();
  var cursor = DateTime(today.year, today.month, today.day);
  if (!days.contains(cursor)) {
    cursor = cursor.subtract(const Duration(days: 1));
    if (!days.contains(cursor)) return 0;
  }
  var streak = 0;
  while (days.contains(cursor)) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  return streak;
}

/// All achievements with progress, computed from marked nafl dates.
/// [hijriAdjustmentDays] must match the adjustment the user marked
/// the days under, so e.g. a marked Ashura still counts as Ashura.
List<NaflAchievement> naflAchievements(
  Set<DateTime> marked, {
  int hijriAdjustmentDays = 0,
}) {
  final hijriOf = <DateTime, HijriDate>{
    for (final d in marked)
      d: hijriFromGregorian(
        d.year,
        d.month,
        d.day,
        adjustmentDays: hijriAdjustmentDays,
      ),
  };

  // Shawwal six: best count inside a single Shawwal.
  final shawwalByYear = <int, int>{};
  // Ayyam-e-Beed: best count of 13/14/15 inside a single Hijri month.
  final beedByMonth = <String, Set<int>>{};
  var ashuraKept = false;
  var arafahKept = false;
  for (final entry in hijriOf.entries) {
    final h = entry.value;
    if (h.month == 10 && h.day >= 2) {
      shawwalByYear[h.year] = (shawwalByYear[h.year] ?? 0) + 1;
    }
    if (h.day >= 13 && h.day <= 15 && !isFastingProhibited(h)) {
      beedByMonth.putIfAbsent('${h.year}-${h.month}', () => {}).add(h.day);
    }
    if (h.month == 1 && h.day == 10) ashuraKept = true;
    if (h.month == 12 && h.day == 9) arafahKept = true;
  }
  int bestOf(Iterable<int> values) =>
      values.isEmpty ? 0 : values.reduce((a, b) => a > b ? a : b);

  final total = marked.length;
  return [
    NaflAchievement('shawwalSix', bestOf(shawwalByYear.values), 6),
    NaflAchievement(
      'ayyamBeedMonth',
      bestOf(beedByMonth.values.map((s) => s.length)),
      3,
    ),
    NaflAchievement('monThuStreak', monThuWeekStreak(marked), 4),
    NaflAchievement(
      'ashuraArafah',
      (ashuraKept ? 1 : 0) + (arafahKept ? 1 : 0),
      2,
    ),
    for (final milestone in const [10, 25, 50, 100])
      NaflAchievement('total$milestone', total, milestone),
  ];
}

/// Ibadat Coach (premium) ka khaalis hisaab: namaz tracker streak/
/// report, qaza plan aur Quran Khatm planner. Koi UI nahi, koi
/// fatwa nahi — sirf record aur ginti, taake har hisaab test ho
/// sake.
///
/// Namaz mark ke maani (UI mein bhi yahi likha hai):
/// - parhi: waqt par parhi
/// - qaza: usi din ki namaz dair se/qaza parh li (din mukammal)
/// - miss: nahi parhi — ye qaza list mein shamil ho jati hai
library;

/// Tracker wali paanch namazein, tartib mein.
const ibadatPrayers = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];

/// Qaza list wali namazein (Witr bhi, kyun ke bohat se log us ki
/// qaza bhi ginte hain — app sirf ginti rakhti hai, hukm nahi deti).
const qazaPrayers = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha', 'Witr'];

const namazMarkParhi = 'parhi';
const namazMarkQaza = 'qaza';
const namazMarkMiss = 'miss';
const namazMarks = [namazMarkParhi, namazMarkQaza, namazMarkMiss];

/// dateKey "yyyy-MM-dd" -> prayer -> mark.
typedef NamazRecord = Map<String, Map<String, String>>;

String ibadatDateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

DateTime? parseIbadatDateKey(String key) {
  final parts = key.split('-');
  if (parts.length != 3) return null;
  final y = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  final d = int.tryParse(parts[2]);
  if (y == null || m == null || d == null) return null;
  final date = DateTime(y, m, d);
  if (date.year != y || date.month != m || date.day != d) return null;
  return date;
}

DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Kya is namaz ko tick kar sakte hain? Aane wale din ki namaz
/// kabhi nahi; aaj ki woh namaz bhi nahi jis ka waqt abhi nahi
/// aaya. Guzre din ki har namaz tick ho sakti hai.
bool canMarkNamaz({
  required DateTime date,
  required DateTime today,
  required DateTime prayerAt,
  required DateTime now,
}) {
  final d = _dayOnly(date);
  final t = _dayOnly(today);
  if (d.isAfter(t)) return false;
  if (d.isBefore(t)) return true;
  return !prayerAt.isAfter(now);
}

/// Mark badalne se qaza ginti mein kitna farq pare: miss tick
/// karne par ek qaza barh jati hai, miss hatane par ek kam.
int qazaDeltaForMarkChange(String? oldMark, String? newMark) {
  var delta = 0;
  if (newMark == namazMarkMiss && oldMark != namazMarkMiss) delta++;
  if (oldMark == namazMarkMiss && newMark != namazMarkMiss) delta--;
  return delta;
}

/// Din mukammal: paanchon namazein parhi ya qaza (miss koi nahi).
bool isNamazDayComplete(NamazRecord rec, DateTime date) {
  final day = rec[ibadatDateKey(date)];
  if (day == null) return false;
  return ibadatPrayers.every(
    (p) => day[p] == namazMarkParhi || day[p] == namazMarkQaza,
  );
}

/// Lagataar mukammal dinon ki streak. Aaj abhi mukammal na ho to
/// streak kal se gini jati hai (din abhi baqi hai, streak tooti
/// nahi). [fajrOnly] par sirf Fajr waqt par parhna gina jata hai.
int namazStreak(NamazRecord rec, DateTime today, {bool fajrOnly = false}) {
  bool ok(DateTime d) {
    if (fajrOnly) {
      return rec[ibadatDateKey(d)]?['Fajr'] == namazMarkParhi;
    }
    return isNamazDayComplete(rec, d);
  }

  var cursor = _dayOnly(today);
  if (!ok(cursor)) cursor = cursor.subtract(const Duration(days: 1));
  var streak = 0;
  while (ok(cursor)) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  return streak;
}

class NamazReport {
  const NamazReport({
    required this.parhi,
    required this.qaza,
    required this.miss,
  });
  final int parhi;
  final int qaza;
  final int miss;
  int get marked => parhi + qaza + miss;

  /// Parhi+qaza ka feesad un namazon mein jo mark hui hain.
  int get percent => marked == 0 ? 0 : ((parhi + qaza) * 100 / marked).round();
}

/// Aakhri [days] dinon (aaj shamil) ki report.
NamazReport namazReport(NamazRecord rec, DateTime today, int days) {
  var parhi = 0, qaza = 0, miss = 0;
  final t = _dayOnly(today);
  for (var i = 0; i < days; i++) {
    final day = rec[ibadatDateKey(t.subtract(Duration(days: i)))];
    if (day == null) continue;
    for (final p in ibadatPrayers) {
      switch (day[p]) {
        case namazMarkParhi:
          parhi++;
        case namazMarkQaza:
          qaza++;
        case namazMarkMiss:
          miss++;
      }
    }
  }
  return NamazReport(parhi: parhi, qaza: qaza, miss: miss);
}

/// Aaj kitni namazein parhi/qaza mark hain (Home card ke liye).
int namazDoneToday(NamazRecord rec, DateTime today) {
  final day = rec[ibadatDateKey(today)];
  if (day == null) return 0;
  return ibadatPrayers
      .where((p) => day[p] == namazMarkParhi || day[p] == namazMarkQaza)
      .length;
}

class QazaPlan {
  const QazaPlan({required this.daysNeeded, required this.finishDate});
  final int daysNeeded;
  final DateTime? finishDate;
}

/// Roz [dailyTarget] qaza namazein parhne par kab mukammal hoga.
/// Ginti zero ho to din zero aur tareekh null (mukammal hai).
QazaPlan qazaNamazPlan({
  required int totalRemaining,
  required int dailyTarget,
  required DateTime today,
}) {
  if (totalRemaining <= 0) {
    return const QazaPlan(daysNeeded: 0, finishDate: null);
  }
  final target = dailyTarget < 1 ? 1 : dailyTarget;
  final days = (totalRemaining + target - 1) ~/ target;
  return QazaPlan(
    daysNeeded: days,
    finishDate: _dayOnly(today).add(Duration(days: days)),
  );
}

/// Haftay mein [weeklyTarget] qaza rozay rakhne par kab mukammal.
QazaPlan qazaRozaPlan({
  required int remaining,
  required int weeklyTarget,
  required DateTime today,
}) {
  if (remaining <= 0) {
    return const QazaPlan(daysNeeded: 0, finishDate: null);
  }
  final target = weeklyTarget < 1 ? 1 : weeklyTarget;
  final weeks = (remaining + target - 1) ~/ target;
  return QazaPlan(
    daysNeeded: weeks * 7,
    finishDate: _dayOnly(today).add(Duration(days: weeks * 7)),
  );
}

class QuranPlan {
  const QuranPlan({
    required this.remainingPages,
    required this.daysNeeded,
    required this.finishDate,
    required this.pagesPerDayForTarget,
  });
  final int remainingPages;
  final int daysNeeded;
  final DateTime? finishDate;

  /// Hadaf tareekh tak khatm karne ke liye roz ke safhay
  /// (target date na ho to null).
  final int? pagesPerDayForTarget;
}

const mushafTotalPages = 604;

/// Khatm planner: maujooda safhay se baqi safhay, roz ke hadaf
/// se mukammal honay ki tareekh, aur hadaf tareekh di ho to roz
/// kitne safhay chahiyein.
QuranPlan quranKhatmPlan({
  required int currentPage,
  required bool hasStarted,
  required int dailyPages,
  required DateTime today,
  DateTime? targetDate,
}) {
  final done = hasStarted ? currentPage.clamp(0, mushafTotalPages) : 0;
  final remaining = mushafTotalPages - done;
  final daily = dailyPages < 1 ? 1 : dailyPages;
  final days = remaining <= 0 ? 0 : (remaining + daily - 1) ~/ daily;
  int? perDay;
  if (targetDate != null && remaining > 0) {
    final until = _dayOnly(targetDate).difference(_dayOnly(today)).inDays;
    perDay = until <= 0 ? remaining : (remaining + until - 1) ~/ until;
  }
  return QuranPlan(
    remainingPages: remaining,
    daysNeeded: days,
    finishDate: days == 0 ? null : _dayOnly(today).add(Duration(days: days)),
    pagesPerDayForTarget: perDay,
  );
}

/// Backup/prefs se aaya hua record saaf karo: sirf sahi tareekh,
/// sahi namaz aur sahi mark rahe, baqi chup chaap gir jaye.
NamazRecord sanitizeNamazRecord(Object? raw) {
  if (raw is! Map) return {};
  final out = <String, Map<String, String>>{};
  for (final entry in raw.entries) {
    final key = entry.key;
    if (key is! String || parseIbadatDateKey(key) == null) continue;
    final day = entry.value;
    if (day is! Map) continue;
    final clean = <String, String>{};
    for (final e in day.entries) {
      if (e.key is String &&
          ibadatPrayers.contains(e.key) &&
          namazMarks.contains(e.value)) {
        clean[e.key as String] = e.value as String;
      }
    }
    if (clean.isNotEmpty) out[key] = clean;
  }
  return out;
}

/// Qaza ginti saaf karo: sirf maloom namazein, ginti 0 se kam nahi.
Map<String, int> sanitizeQazaNamaz(Object? raw) {
  if (raw is! Map) return {};
  return {
    for (final e in raw.entries)
      if (e.key is String && qazaPrayers.contains(e.key) && e.value is num)
        e.key as String: (e.value as num).round().clamp(0, 100000),
  };
}

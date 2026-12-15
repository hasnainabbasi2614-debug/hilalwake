import 'package:flutter_test/flutter_test.dart';
import 'package:hilalwake/src/nafl_logic.dart';
import 'package:hilalwake/src/prayer_logic.dart';
import 'package:hilalwake/src/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Find the Gregorian date for a tabular Hijri date by scanning.
DateTime gregorianFor(int hYear, int hMonth, int hDay) {
  var date = DateTime(2025, 1, 1);
  for (var i = 0; i < 1500; i++) {
    final h = hijriFromGregorian(date.year, date.month, date.day);
    if (h.year == hYear && h.month == hMonth && h.day == hDay) return date;
    date = date.add(const Duration(days: 1));
  }
  throw StateError('not found $hYear-$hMonth-$hDay');
}

void main() {
  group('Nafl date calculation', () {
    test('Monday and Thursday are nafl days', () {
      // 15 Dec 2026 is a Tuesday, so 14th is Monday, 17th Thursday.
      expect(DateTime(2026, 12, 14).weekday, DateTime.monday);
      expect(naflTypesOn(DateTime(2026, 12, 14)), contains(NaflType.monThu));
      expect(naflTypesOn(DateTime(2026, 12, 17)), contains(NaflType.monThu));
      expect(
        naflTypesOn(DateTime(2026, 12, 15)),
        isNot(contains(NaflType.monThu)),
      );
    });

    test('Ayyam-e-Beed are 13, 14, 15 of each Hijri month', () {
      for (final day in [13, 14, 15]) {
        expect(
          naflTypesOn(gregorianFor(1447, 7, day)),
          contains(NaflType.ayyamBeed),
          reason: 'Rajab $day',
        );
      }
      expect(
        naflTypesOn(gregorianFor(1447, 7, 12)),
        isNot(contains(NaflType.ayyamBeed)),
      );
      expect(
        naflTypesOn(gregorianFor(1447, 7, 16)),
        isNot(contains(NaflType.ayyamBeed)),
      );
    });

    test('Ashura is 9 and 10 Muharram, other Muharram days separate', () {
      expect(naflTypesOn(gregorianFor(1448, 1, 9)), contains(NaflType.ashura));
      expect(naflTypesOn(gregorianFor(1448, 1, 10)), contains(NaflType.ashura));
      final other = naflTypesOn(gregorianFor(1448, 1, 5));
      expect(other, contains(NaflType.muharram));
      expect(other, isNot(contains(NaflType.ashura)));
    });

    test('Arafah is 9 Dhul-Hijjah', () {
      expect(naflTypesOn(gregorianFor(1447, 12, 9)), contains(NaflType.arafah));
      expect(
        naflTypesOn(gregorianFor(1447, 12, 8)),
        isNot(contains(NaflType.arafah)),
      );
    });

    test('Shawwal six suggested 2-7 Shawwal, not on Eid', () {
      for (var day = 2; day <= 7; day++) {
        expect(
          naflTypesOn(gregorianFor(1447, 10, day)),
          contains(NaflType.shawwalSix),
          reason: 'Shawwal $day',
        );
      }
      expect(naflTypesOn(gregorianFor(1447, 10, 1)), isEmpty);
    });

    test("Sha'ban fasts, last day left out", () {
      expect(naflTypesOn(gregorianFor(1447, 8, 10)), contains(NaflType.shaban));
      expect(
        naflTypesOn(gregorianFor(1447, 8, 29)),
        isNot(contains(NaflType.shaban)),
      );
    });

    test('Ramadan days have no nafl types (fard, tracked separately)', () {
      expect(naflTypesOn(gregorianFor(1447, 9, 13)), isEmpty);
      expect(naflTypesOn(gregorianFor(1447, 9, 1)), isEmpty);
    });

    test('alternate-day Dawud fast follows the anchor', () {
      final anchor = DateTime(2026, 12, 15);
      expect(
        naflTypesOn(anchor, dawudAnchor: anchor),
        contains(NaflType.dawud),
      );
      expect(
        naflTypesOn(anchor.add(const Duration(days: 1)), dawudAnchor: anchor),
        isNot(contains(NaflType.dawud)),
      );
      expect(
        naflTypesOn(anchor.add(const Duration(days: 2)), dawudAnchor: anchor),
        contains(NaflType.dawud),
      );
      // No anchor = not followed.
      expect(naflTypesOn(anchor), isNot(contains(NaflType.dawud)));
    });

    test('upcoming list covers 90 days with types and hijri dates', () {
      final days = upcomingNaflDays(DateTime(2026, 12, 15), days: 90);
      expect(days, isNotEmpty);
      expect(days.first.date, DateTime(2026, 12, 17)); // Thursday
      for (final day in days) {
        expect(day.types, isNotEmpty);
        expect(isFastingProhibited(day.hijri), isFalse);
        expect(day.hijri.isRamadan, isFalse);
      }
    });
  });

  group('Eid and Tashreeq exclusion', () {
    test('prohibited days are 1 Shawwal and 10-13 Dhul-Hijjah', () {
      expect(isFastingProhibited(const HijriDate(1447, 10, 1)), isTrue);
      for (var day = 10; day <= 13; day++) {
        expect(isFastingProhibited(HijriDate(1447, 12, day)), isTrue);
      }
      expect(isFastingProhibited(const HijriDate(1447, 12, 9)), isFalse);
      expect(isFastingProhibited(const HijriDate(1447, 10, 2)), isFalse);
    });

    test('no nafl types at all on Eid/Tashreeq, even Mon/Thu/Beed', () {
      for (final hijri in [
        [1447, 10, 1],
        [1447, 12, 10],
        [1447, 12, 11],
        [1447, 12, 12],
        [1447, 12, 13], // also Ayyam-e-Beed day, still prohibited
      ]) {
        expect(
          naflTypesOn(gregorianFor(hijri[0], hijri[1], hijri[2])),
          isEmpty,
          reason: '$hijri',
        );
      }
    });
  });

  group('Premium gate', () {
    test('reminders need premium and an enabled type', () {
      expect(
        shouldScheduleNaflReminder(
          premiumUnlocked: false,
          enabledTypeIds: {'monThu'},
          dayTypes: {NaflType.monThu},
        ),
        isFalse,
      );
      expect(
        shouldScheduleNaflReminder(
          premiumUnlocked: true,
          enabledTypeIds: {'ayyamBeed'},
          dayTypes: {NaflType.monThu},
        ),
        isFalse,
      );
      expect(
        shouldScheduleNaflReminder(
          premiumUnlocked: true,
          enabledTypeIds: {'monThu'},
          dayTypes: {NaflType.monThu, NaflType.ayyamBeed},
        ),
        isTrue,
      );
    });

    test('store premium defaults locked, test unlock persists', () async {
      SharedPreferences.setMockInitialValues({});
      final store = AppStore();
      await store.load();
      expect(store.premiumUnlocked, isFalse);
      store.premiumTestUnlock = true;
      await store.save();
      final reloaded = AppStore();
      await reloaded.load();
      expect(reloaded.premiumUnlocked, isTrue);
    });
  });

  group('Nafl tracker store (separate from Ramadan tracker)', () {
    test('toggle, count and reload', () async {
      SharedPreferences.setMockInitialValues({});
      final store = AppStore();
      await store.load();
      await store.toggleNaflDay(DateTime(2026, 12, 14));
      await store.toggleNaflDay(DateTime(2026, 12, 17));
      expect(store.naflTotalCount, 2);
      expect(store.naflMarked(DateTime(2026, 12, 14)), isTrue);
      expect(store.rozaCount(1447), 0); // Ramadan tracker untouched
      await store.toggleNaflDay(DateTime(2026, 12, 14));
      expect(store.naflTotalCount, 1);
      final reloaded = AppStore();
      await reloaded.load();
      expect(reloaded.naflTotalCount, 1);
      expect(reloaded.naflMarkedDates, {DateTime(2026, 12, 17)});
    });
  });

  group('Achievements', () {
    test('Shawwal six unlocks at six marked Shawwal days', () {
      final marked = {
        for (var day = 2; day <= 7; day++) gregorianFor(1447, 10, day),
      };
      final achievements = naflAchievements(marked);
      final shawwal = achievements.firstWhere((a) => a.id == 'shawwalSix');
      expect(shawwal.progress, 6);
      expect(shawwal.unlocked, isTrue);
      final partial = naflAchievements(marked.take(3).toSet());
      expect(partial.firstWhere((a) => a.id == 'shawwalSix').unlocked, isFalse);
    });

    test('Ayyam-e-Beed month needs 13, 14 and 15 of one month', () {
      final marked = {
        gregorianFor(1447, 7, 13),
        gregorianFor(1447, 7, 14),
        gregorianFor(1447, 7, 15),
      };
      final beed = naflAchievements(marked)
          .firstWhere((a) => a.id == 'ayyamBeedMonth');
      expect(beed.unlocked, isTrue);
      // Spread across months does not count.
      final spread = {
        gregorianFor(1447, 7, 13),
        gregorianFor(1447, 8, 14),
        gregorianFor(1447, 11, 15),
      };
      expect(
        naflAchievements(spread)
            .firstWhere((a) => a.id == 'ayyamBeedMonth')
            .unlocked,
        isFalse,
      );
    });

    test('Monday-Thursday four-week streak', () {
      final marked = <DateTime>{};
      var monday = DateTime(2026, 12, 14);
      for (var week = 0; week < 4; week++) {
        marked.add(monday);
        marked.add(monday.add(const Duration(days: 3))); // Thursday
        monday = monday.add(const Duration(days: 7));
      }
      expect(monThuWeekStreak(marked), 4);
      final streak = naflAchievements(marked)
          .firstWhere((a) => a.id == 'monThuStreak');
      expect(streak.unlocked, isTrue);
      // A missed week breaks the run.
      marked.remove(DateTime(2026, 12, 24));
      expect(monThuWeekStreak(marked), lessThan(4));
    });

    test('Ashura + Arafah and total milestones', () {
      final marked = {gregorianFor(1448, 1, 10), gregorianFor(1447, 12, 9)};
      final achievements = naflAchievements(marked);
      expect(
        achievements.firstWhere((a) => a.id == 'ashuraArafah').unlocked,
        isTrue,
      );
      expect(
        achievements.firstWhere((a) => a.id == 'total10').unlocked,
        isFalse,
      );
      final ten = {for (var i = 0; i < 10; i++) DateTime(2026, 1, 1 + i)};
      expect(
        naflAchievements(ten).firstWhere((a) => a.id == 'total10').unlocked,
        isTrue,
      );
      expect(
        naflAchievements(ten).firstWhere((a) => a.id == 'total25').progress,
        10,
      );
    });

    test('current streak ends today or yesterday', () {
      final today = DateTime(2026, 12, 15);
      final marked = {
        DateTime(2026, 12, 13),
        DateTime(2026, 12, 14),
        DateTime(2026, 12, 15),
      };
      expect(naflCurrentStreak(marked, today), 3);
      expect(naflCurrentStreak(marked, DateTime(2026, 12, 16)), 3);
      expect(naflCurrentStreak(marked, DateTime(2026, 12, 17)), 0);
      expect(naflCurrentStreak({}, today), 0);
    });
  });
}

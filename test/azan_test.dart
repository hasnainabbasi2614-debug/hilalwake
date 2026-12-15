import 'package:flutter_test/flutter_test.dart';
import 'package:hilalwake/src/cities.dart';
import 'package:hilalwake/src/prayer_logic.dart';
import 'package:hilalwake/src/store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;

void main() {
  setUpAll(() => tzdata.initializeTimeZones());

  group('per-prayer azan toggles', () {
    test('master on, nothing disabled: all five prayers ring', () {
      for (final prayer in azanPrayers) {
        expect(
          shouldScheduleAzan(
            masterEnabled: true,
            disabledPrayers: const {},
            prayer: prayer,
          ),
          isTrue,
          reason: prayer,
        );
      }
    });

    test('master off silences every prayer', () {
      for (final prayer in azanPrayers) {
        expect(
          shouldScheduleAzan(
            masterEnabled: false,
            disabledPrayers: const {},
            prayer: prayer,
          ),
          isFalse,
          reason: prayer,
        );
      }
    });

    test('a switched-off prayer does not ring, others still do', () {
      const disabled = {'Fajr', 'Isha'};
      expect(
        shouldScheduleAzan(
          masterEnabled: true,
          disabledPrayers: disabled,
          prayer: 'Fajr',
        ),
        isFalse,
      );
      expect(
        shouldScheduleAzan(
          masterEnabled: true,
          disabledPrayers: disabled,
          prayer: 'Maghrib',
        ),
        isTrue,
      );
    });

    test('Sunrise never gets an azan', () {
      expect(
        shouldScheduleAzan(
          masterEnabled: true,
          disabledPrayers: const {},
          prayer: 'Sunrise',
        ),
        isFalse,
      );
    });
  });

  group('Sehri wake-up offset', () {
    DayPrayers day() => prayersFor(
      cityById('karachi'),
      DateTime.utc(2027, 2, 20),
      'karachi',
      'hanafi',
    );

    test('default is 60 minutes before Sehri ends', () {
      expect(
        day().sehriEnd.difference(day().sehriWakeAlarm),
        const Duration(minutes: 60),
      );
    });

    test('user-chosen offsets ring that many minutes early', () {
      for (final minutes in sehriWakeMinuteOptions) {
        expect(
          day().sehriEnd.difference(day().sehriWakeAlarmAt(minutes)),
          Duration(minutes: minutes),
          reason: '$minutes min option',
        );
      }
    });
  });

  group('store azan settings', () {
    test('defaults: azan on, sehri wake on at 60 minutes', () async {
      SharedPreferences.setMockInitialValues({});
      final store = AppStore();
      await store.load();
      expect(store.azanEnabled, isTrue);
      expect(store.azanOffPrayers, isEmpty);
      expect(store.sehriWakeEnabled, isTrue);
      expect(store.sehriWakeMinutes, 60);
      expect(store.azanForPrayer('Fajr'), isTrue);
    });

    test('master migrates from old notifications setting', () async {
      SharedPreferences.setMockInitialValues({'notifications': false});
      final store = AppStore();
      await store.load();
      expect(store.azanEnabled, isFalse);
      expect(store.azanForPrayer('Maghrib'), isFalse);
    });

    test('per-prayer off and sehri offset persist', () async {
      SharedPreferences.setMockInitialValues({});
      final store = AppStore();
      await store.load();
      store.azanOffPrayers = {'Dhuhr'};
      store.sehriWakeMinutes = 90;
      store.sehriWakeEnabled = false;
      await store.save();

      final reloaded = AppStore();
      await reloaded.load();
      expect(reloaded.azanForPrayer('Dhuhr'), isFalse);
      expect(reloaded.azanForPrayer('Asr'), isTrue);
      expect(reloaded.sehriWakeMinutes, 90);
      expect(reloaded.sehriWakeEnabled, isFalse);
    });
  });
}

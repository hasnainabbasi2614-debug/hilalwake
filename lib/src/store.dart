import 'package:shared_preferences/shared_preferences.dart';

import 'cities.dart';

/// App settings + Quran cache, stored locally on the phone only.
class AppStore {
  late SharedPreferences _prefs;

  bool onboarded = false;
  String cityId = 'karachi';
  // GPS location (when user allows location permission)
  double? gpsLat;
  double? gpsLng;
  String? gpsTimeZone;
  bool useGps = false;

  String method = 'karachi';
  String madhab = 'hanafi'; // hanafi | shafi
  String language = 'en'; // en | ur (Roman Urdu)
  String translation = 'urdu'; // urdu | english | both | none
  bool notifications = true;
  String ramadanMode = 'auto'; // auto | on | off

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    onboarded = _prefs.getBool('onboarded') ?? false;
    cityId = _prefs.getString('cityId') ?? 'karachi';
    gpsLat = _prefs.getDouble('gpsLat');
    gpsLng = _prefs.getDouble('gpsLng');
    gpsTimeZone = _prefs.getString('gpsTimeZone');
    useGps = _prefs.getBool('useGps') ?? false;
    method = _prefs.getString('method') ?? city.defaultMethod;
    madhab = _prefs.getString('madhab') ?? 'hanafi';
    language = _prefs.getString('language') ?? 'en';
    translation = _prefs.getString('translation') ?? 'urdu';
    notifications = _prefs.getBool('notifications') ?? true;
    ramadanMode = _prefs.getString('ramadanMode') ?? 'auto';
  }

  City get city {
    if (useGps && gpsLat != null && gpsLng != null && gpsTimeZone != null) {
      return City(
        id: 'gps',
        name: 'My Location',
        country: gpsTimeZone!,
        latitude: gpsLat!,
        longitude: gpsLng!,
        timeZone: gpsTimeZone!,
        defaultMethod: method,
      );
    }
    return cityById(cityId);
  }

  Future<void> save() async {
    await _prefs.setBool('onboarded', onboarded);
    await _prefs.setString('cityId', cityId);
    if (gpsLat != null) await _prefs.setDouble('gpsLat', gpsLat!);
    if (gpsLng != null) await _prefs.setDouble('gpsLng', gpsLng!);
    if (gpsTimeZone != null) {
      await _prefs.setString('gpsTimeZone', gpsTimeZone!);
    }
    await _prefs.setBool('useGps', useGps);
    await _prefs.setString('method', method);
    await _prefs.setString('madhab', madhab);
    await _prefs.setString('language', language);
    await _prefs.setString('translation', translation);
    await _prefs.setBool('notifications', notifications);
    await _prefs.setString('ramadanMode', ramadanMode);
  }

  // --- Quran cache (surah read once works offline) ---
  String? cachedSurahList() => _prefs.getString('quran_surah_list');
  Future<void> cacheSurahList(String body) =>
      _prefs.setString('quran_surah_list', body);
  String? cachedSurah(int n) => _prefs.getString('quran_surah_$n');
  Future<void> cacheSurah(int n, String body) =>
      _prefs.setString('quran_surah_$n', body);
}

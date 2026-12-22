import 'dart:math' as math;

class City {
  const City({
    required this.id,
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.timeZone,
    this.defaultMethod = 'karachi',
  });

  final String id;
  final String name;
  final String country;
  final double latitude;
  final double longitude;
  final String timeZone;
  final String defaultMethod;

  /// "Karachi, Pakistan". GPS location has no country name, so it is
  /// just "My Location" — never a technical time-zone id.
  String get label => country.isEmpty ? name : '$name, $country';
}

/// Major cities only for MVP. Coordinates are city centres; prayer times are
/// calculated on-device from these coordinates. No GPS/location tracking.
const cities = <City>[
  City(
    id: 'karachi',
    name: 'Karachi',
    country: 'Pakistan',
    latitude: 24.8608,
    longitude: 67.0011,
    timeZone: 'Asia/Karachi',
  ),
  City(
    id: 'lahore',
    name: 'Lahore',
    country: 'Pakistan',
    latitude: 31.5204,
    longitude: 74.3587,
    timeZone: 'Asia/Karachi',
  ),
  City(
    id: 'islamabad',
    name: 'Islamabad',
    country: 'Pakistan',
    latitude: 33.7294,
    longitude: 73.0931,
    timeZone: 'Asia/Karachi',
  ),
  City(
    id: 'rawalpindi',
    name: 'Rawalpindi',
    country: 'Pakistan',
    latitude: 33.5651,
    longitude: 73.0169,
    timeZone: 'Asia/Karachi',
  ),
  City(
    id: 'faisalabad',
    name: 'Faisalabad',
    country: 'Pakistan',
    latitude: 31.4504,
    longitude: 73.1350,
    timeZone: 'Asia/Karachi',
  ),
  City(
    id: 'multan',
    name: 'Multan',
    country: 'Pakistan',
    latitude: 30.1575,
    longitude: 71.5249,
    timeZone: 'Asia/Karachi',
  ),
  City(
    id: 'peshawar',
    name: 'Peshawar',
    country: 'Pakistan',
    latitude: 34.0151,
    longitude: 71.5249,
    timeZone: 'Asia/Karachi',
  ),
  City(
    id: 'quetta',
    name: 'Quetta',
    country: 'Pakistan',
    latitude: 30.1798,
    longitude: 66.9750,
    timeZone: 'Asia/Karachi',
  ),
  City(
    id: 'delhi',
    name: 'Delhi',
    country: 'India',
    latitude: 28.6139,
    longitude: 77.2090,
    timeZone: 'Asia/Kolkata',
  ),
  City(
    id: 'mumbai',
    name: 'Mumbai',
    country: 'India',
    latitude: 19.0760,
    longitude: 72.8777,
    timeZone: 'Asia/Kolkata',
  ),
  City(
    id: 'hyderabad-in',
    name: 'Hyderabad',
    country: 'India',
    latitude: 17.3850,
    longitude: 78.4867,
    timeZone: 'Asia/Kolkata',
  ),
  City(
    id: 'dhaka',
    name: 'Dhaka',
    country: 'Bangladesh',
    latitude: 23.8103,
    longitude: 90.4125,
    timeZone: 'Asia/Dhaka',
  ),
  City(
    id: 'chattogram',
    name: 'Chattogram',
    country: 'Bangladesh',
    latitude: 22.3569,
    longitude: 91.7832,
    timeZone: 'Asia/Dhaka',
  ),
  City(
    id: 'kathmandu',
    name: 'Kathmandu',
    country: 'Nepal',
    latitude: 27.7172,
    longitude: 85.3240,
    timeZone: 'Asia/Kathmandu',
  ),
  City(
    id: 'colombo',
    name: 'Colombo',
    country: 'Sri Lanka',
    latitude: 6.9271,
    longitude: 79.8612,
    timeZone: 'Asia/Colombo',
  ),
  City(
    id: 'dubai',
    name: 'Dubai',
    country: 'UAE',
    latitude: 25.2048,
    longitude: 55.2708,
    timeZone: 'Asia/Dubai',
    defaultMethod: 'dubai',
  ),
  City(
    id: 'abu-dhabi',
    name: 'Abu Dhabi',
    country: 'UAE',
    latitude: 24.4539,
    longitude: 54.3773,
    timeZone: 'Asia/Dubai',
    defaultMethod: 'dubai',
  ),
  City(
    id: 'riyadh',
    name: 'Riyadh',
    country: 'Saudi Arabia',
    latitude: 24.7136,
    longitude: 46.6753,
    timeZone: 'Asia/Riyadh',
    defaultMethod: 'umm_al_qura',
  ),
  City(
    id: 'jeddah',
    name: 'Jeddah',
    country: 'Saudi Arabia',
    latitude: 21.4858,
    longitude: 39.1925,
    timeZone: 'Asia/Riyadh',
    defaultMethod: 'umm_al_qura',
  ),
  City(
    id: 'makkah',
    name: 'Makkah',
    country: 'Saudi Arabia',
    latitude: 21.3891,
    longitude: 39.8579,
    timeZone: 'Asia/Riyadh',
    defaultMethod: 'umm_al_qura',
  ),
  City(
    id: 'madinah',
    name: 'Madinah',
    country: 'Saudi Arabia',
    latitude: 24.5247,
    longitude: 39.5692,
    timeZone: 'Asia/Riyadh',
    defaultMethod: 'umm_al_qura',
  ),
  City(
    id: 'doha',
    name: 'Doha',
    country: 'Qatar',
    latitude: 25.2854,
    longitude: 51.5310,
    timeZone: 'Asia/Qatar',
    defaultMethod: 'qatar',
  ),
  City(
    id: 'kuwait-city',
    name: 'Kuwait City',
    country: 'Kuwait',
    latitude: 29.3759,
    longitude: 47.9774,
    timeZone: 'Asia/Kuwait',
    defaultMethod: 'kuwait',
  ),
  City(
    id: 'muscat',
    name: 'Muscat',
    country: 'Oman',
    latitude: 23.5880,
    longitude: 58.3829,
    timeZone: 'Asia/Muscat',
    defaultMethod: 'dubai',
  ),
  City(
    id: 'manama',
    name: 'Manama',
    country: 'Bahrain',
    latitude: 26.2285,
    longitude: 50.5860,
    timeZone: 'Asia/Bahrain',
    defaultMethod: 'dubai',
  ),
  City(
    id: 'london',
    name: 'London',
    country: 'United Kingdom',
    latitude: 51.5074,
    longitude: -0.1278,
    timeZone: 'Europe/London',
    defaultMethod: 'moon_sighting_committee',
  ),
  City(
    id: 'birmingham',
    name: 'Birmingham',
    country: 'United Kingdom',
    latitude: 52.4862,
    longitude: -1.8904,
    timeZone: 'Europe/London',
    defaultMethod: 'moon_sighting_committee',
  ),
  City(
    id: 'manchester',
    name: 'Manchester',
    country: 'United Kingdom',
    latitude: 53.4808,
    longitude: -2.2426,
    timeZone: 'Europe/London',
    defaultMethod: 'moon_sighting_committee',
  ),
  City(
    id: 'bradford',
    name: 'Bradford',
    country: 'United Kingdom',
    latitude: 53.7960,
    longitude: -1.7594,
    timeZone: 'Europe/London',
    defaultMethod: 'moon_sighting_committee',
  ),
  City(
    id: 'dublin',
    name: 'Dublin',
    country: 'Ireland',
    latitude: 53.3498,
    longitude: -6.2603,
    timeZone: 'Europe/Dublin',
    defaultMethod: 'muslim_world_league',
  ),
  City(
    id: 'paris',
    name: 'Paris',
    country: 'France',
    latitude: 48.8566,
    longitude: 2.3522,
    timeZone: 'Europe/Paris',
    defaultMethod: 'muslim_world_league',
  ),
  City(
    id: 'berlin',
    name: 'Berlin',
    country: 'Germany',
    latitude: 52.5200,
    longitude: 13.4050,
    timeZone: 'Europe/Berlin',
    defaultMethod: 'muslim_world_league',
  ),
  City(
    id: 'amsterdam',
    name: 'Amsterdam',
    country: 'Netherlands',
    latitude: 52.3676,
    longitude: 4.9041,
    timeZone: 'Europe/Amsterdam',
    defaultMethod: 'muslim_world_league',
  ),
  City(
    id: 'oslo',
    name: 'Oslo',
    country: 'Norway',
    latitude: 59.9139,
    longitude: 10.7522,
    timeZone: 'Europe/Oslo',
    defaultMethod: 'muslim_world_league',
  ),
  City(
    id: 'stockholm',
    name: 'Stockholm',
    country: 'Sweden',
    latitude: 59.3293,
    longitude: 18.0686,
    timeZone: 'Europe/Stockholm',
    defaultMethod: 'muslim_world_league',
  ),
  City(
    id: 'istanbul',
    name: 'Istanbul',
    country: 'Türkiye',
    latitude: 41.0082,
    longitude: 28.9784,
    timeZone: 'Europe/Istanbul',
    defaultMethod: 'turkey',
  ),
  City(
    id: 'ankara',
    name: 'Ankara',
    country: 'Türkiye',
    latitude: 39.9334,
    longitude: 32.8597,
    timeZone: 'Europe/Istanbul',
    defaultMethod: 'turkey',
  ),
  City(
    id: 'cairo',
    name: 'Cairo',
    country: 'Egypt',
    latitude: 30.0444,
    longitude: 31.2357,
    timeZone: 'Africa/Cairo',
    defaultMethod: 'egyptian',
  ),
  City(
    id: 'lagos',
    name: 'Lagos',
    country: 'Nigeria',
    latitude: 6.5244,
    longitude: 3.3792,
    timeZone: 'Africa/Lagos',
    defaultMethod: 'muslim_world_league',
  ),
  City(
    id: 'johannesburg',
    name: 'Johannesburg',
    country: 'South Africa',
    latitude: -26.2041,
    longitude: 28.0473,
    timeZone: 'Africa/Johannesburg',
    defaultMethod: 'muslim_world_league',
  ),
  City(
    id: 'nairobi',
    name: 'Nairobi',
    country: 'Kenya',
    latitude: -1.2921,
    longitude: 36.8219,
    timeZone: 'Africa/Nairobi',
    defaultMethod: 'muslim_world_league',
  ),
  City(
    id: 'new-york',
    name: 'New York',
    country: 'United States',
    latitude: 40.7128,
    longitude: -74.0060,
    timeZone: 'America/New_York',
    defaultMethod: 'north_america',
  ),
  City(
    id: 'chicago',
    name: 'Chicago',
    country: 'United States',
    latitude: 41.8781,
    longitude: -87.6298,
    timeZone: 'America/Chicago',
    defaultMethod: 'north_america',
  ),
  City(
    id: 'houston',
    name: 'Houston',
    country: 'United States',
    latitude: 29.7604,
    longitude: -95.3698,
    timeZone: 'America/Chicago',
    defaultMethod: 'north_america',
  ),
  City(
    id: 'los-angeles',
    name: 'Los Angeles',
    country: 'United States',
    latitude: 34.0522,
    longitude: -118.2437,
    timeZone: 'America/Los_Angeles',
    defaultMethod: 'north_america',
  ),
  City(
    id: 'seattle',
    name: 'Seattle',
    country: 'United States',
    latitude: 47.6062,
    longitude: -122.3321,
    timeZone: 'America/Los_Angeles',
    defaultMethod: 'north_america',
  ),
  City(
    id: 'toronto',
    name: 'Toronto',
    country: 'Canada',
    latitude: 43.6532,
    longitude: -79.3832,
    timeZone: 'America/Toronto',
    defaultMethod: 'north_america',
  ),
  City(
    id: 'vancouver',
    name: 'Vancouver',
    country: 'Canada',
    latitude: 49.2827,
    longitude: -123.1207,
    timeZone: 'America/Vancouver',
    defaultMethod: 'north_america',
  ),
  City(
    id: 'montreal',
    name: 'Montreal',
    country: 'Canada',
    latitude: 45.5019,
    longitude: -73.5674,
    timeZone: 'America/Toronto',
    defaultMethod: 'north_america',
  ),
  City(
    id: 'kuala-lumpur',
    name: 'Kuala Lumpur',
    country: 'Malaysia',
    latitude: 3.1390,
    longitude: 101.6869,
    timeZone: 'Asia/Kuala_Lumpur',
    defaultMethod: 'singapore',
  ),
  City(
    id: 'singapore',
    name: 'Singapore',
    country: 'Singapore',
    latitude: 1.3521,
    longitude: 103.8198,
    timeZone: 'Asia/Singapore',
    defaultMethod: 'singapore',
  ),
  City(
    id: 'jakarta',
    name: 'Jakarta',
    country: 'Indonesia',
    latitude: -6.2088,
    longitude: 106.8456,
    timeZone: 'Asia/Jakarta',
    defaultMethod: 'singapore',
  ),
  City(
    id: 'sydney',
    name: 'Sydney',
    country: 'Australia',
    latitude: -33.8688,
    longitude: 151.2093,
    timeZone: 'Australia/Sydney',
    defaultMethod: 'muslim_world_league',
  ),
  City(
    id: 'melbourne',
    name: 'Melbourne',
    country: 'Australia',
    latitude: -37.8136,
    longitude: 144.9631,
    timeZone: 'Australia/Melbourne',
    defaultMethod: 'muslim_world_league',
  ),
  City(
    id: 'auckland',
    name: 'Auckland',
    country: 'New Zealand',
    latitude: -36.8485,
    longitude: 174.7633,
    timeZone: 'Pacific/Auckland',
    defaultMethod: 'muslim_world_league',
  ),
];

City cityById(String id) =>
    cities.firstWhere((c) => c.id == id, orElse: () => cities.first);

/// Great-circle distance in kilometres (haversine). Pure/offline.
double distanceKm(double lat1, double lng1, double lat2, double lng2) {
  const earthKm = 6371.0;
  double rad(double deg) => deg * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  // Wrap the longitude gap so points either side of the antimeridian
  // (e.g. Auckland vs. the Pacific) measure the short way round.
  var dLngDeg = (lng2 - lng1) % 360;
  if (dLngDeg > 180) dLngDeg -= 360;
  final dLng = rad(dLngDeg);
  final a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  return 2 * earthKm * math.asin(math.min(1, math.sqrt(a)));
}

/// Nearest city in the built-in list to a GPS fix. This is how the app
/// guesses the user's country from coordinates: entirely on-device,
/// no internet, no geocoding service, coordinates never leave the
/// phone. With 56 major cities the nearest one is normally in the
/// same country; near a border it can occasionally pick a city just
/// across it, which is why the auto-set language is announced in a
/// dialog and can always be changed in Settings.
City nearestCity(double latitude, double longitude) {
  var best = cities.first;
  var bestKm = double.infinity;
  for (final city in cities) {
    final km = distanceKm(latitude, longitude, city.latitude, city.longitude);
    if (km < bestKm) {
      bestKm = km;
      best = city;
    }
  }
  return best;
}

/// Country guessed from GPS coordinates via [nearestCity].
String countryForCoordinates(double latitude, double longitude) =>
    nearestCity(latitude, longitude).country;

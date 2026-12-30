import 'models.dart';

/// Where relatives are living: city + country only.
///
/// Privacy by design: exact addresses / GPS coordinates are never stored.
/// A member appears on the family map only when they opt in
/// ([Member.showOnMap]); the pin sits on the city centre from the small
/// built-in gazetteer below, never on a home.

class CityCoord {
  const CityCoord(this.lat, this.lng);
  final double lat;
  final double lng;
}

String _norm(String s) => s
    .trim()
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z0-9 ]'), '')
    .replaceAll(RegExp(r'\s+'), ' ');

/// City centres for places families commonly live in (Pakistan + diaspora).
/// Keys are normalized "city" and "city|country" where a name is ambiguous.
const Map<String, CityCoord> _cities = {
  // Pakistan
  'lahore': CityCoord(31.55, 74.34),
  'karachi': CityCoord(24.86, 67.00),
  'islamabad': CityCoord(33.72, 73.04),
  'rawalpindi': CityCoord(33.60, 73.04),
  'faisalabad': CityCoord(31.45, 73.13),
  'multan': CityCoord(30.16, 71.52),
  'peshawar': CityCoord(34.01, 71.58),
  'quetta': CityCoord(30.18, 66.99),
  'gujranwala': CityCoord(32.16, 74.19),
  'sialkot': CityCoord(32.49, 74.52),
  'hyderabad|pakistan': CityCoord(25.38, 68.37),
  'bahawalpur': CityCoord(29.40, 71.68),
  'sargodha': CityCoord(32.08, 72.67),
  'sahiwal': CityCoord(30.67, 73.11),
  'okara': CityCoord(30.81, 73.45),
  'sheikhupura': CityCoord(31.71, 73.98),
  'jhang': CityCoord(31.27, 72.32),
  'rahim yar khan': CityCoord(28.42, 70.30),
  'gujrat': CityCoord(32.57, 74.08),
  'kasur': CityCoord(31.12, 74.45),
  'mardan': CityCoord(34.20, 72.05),
  'abbottabad': CityCoord(34.15, 73.21),
  'mirpur': CityCoord(33.15, 73.75),
  'muzaffarabad': CityCoord(34.37, 73.47),
  'gilgit': CityCoord(35.92, 74.31),
  'sukkur': CityCoord(27.71, 68.86),
  'larkana': CityCoord(27.56, 68.21),
  'dera ghazi khan': CityCoord(30.05, 70.63),
  'chiniot': CityCoord(31.72, 72.98),
  'hafizabad': CityCoord(32.07, 73.69),
  'pakpattan': CityCoord(30.34, 73.39),
  'vehari': CityCoord(30.04, 72.35),
  'khanewal': CityCoord(30.30, 71.93),
  'toba tek singh': CityCoord(30.97, 72.48),
  'attock': CityCoord(33.77, 72.36),
  'chakwal': CityCoord(32.93, 72.86),
  'jhelum': CityCoord(32.94, 73.73),
  // Gulf
  'dubai': CityCoord(25.20, 55.27),
  'abu dhabi': CityCoord(24.45, 54.38),
  'sharjah': CityCoord(25.35, 55.42),
  'riyadh': CityCoord(24.71, 46.68),
  'jeddah': CityCoord(21.49, 39.19),
  'makkah': CityCoord(21.42, 39.82),
  'madinah': CityCoord(24.47, 39.61),
  'dammam': CityCoord(26.43, 50.10),
  'doha': CityCoord(25.29, 51.53),
  'kuwait city': CityCoord(29.38, 47.99),
  'muscat': CityCoord(23.59, 58.41),
  'manama': CityCoord(26.23, 50.59),
  // South Asia
  'delhi': CityCoord(28.61, 77.21),
  'mumbai': CityCoord(19.08, 72.88),
  'hyderabad|india': CityCoord(17.39, 78.49),
  'dhaka': CityCoord(23.81, 90.41),
  'kathmandu': CityCoord(27.71, 85.32),
  'colombo': CityCoord(6.93, 79.86),
  'kabul': CityCoord(34.53, 69.17),
  // Europe
  'london': CityCoord(51.51, -0.13),
  'birmingham': CityCoord(52.48, -1.90),
  'manchester': CityCoord(53.48, -2.24),
  'bradford': CityCoord(53.80, -1.76),
  'leeds': CityCoord(53.80, -1.55),
  'glasgow': CityCoord(55.86, -4.25),
  'dublin': CityCoord(53.35, -6.26),
  'berlin': CityCoord(52.52, 13.40),
  'munich': CityCoord(48.14, 11.58),
  'frankfurt': CityCoord(50.11, 8.68),
  'paris': CityCoord(48.86, 2.35),
  'amsterdam': CityCoord(52.37, 4.90),
  'rotterdam': CityCoord(51.92, 4.48),
  'brussels': CityCoord(50.85, 4.35),
  'madrid': CityCoord(40.42, -3.70),
  'barcelona': CityCoord(41.39, 2.17),
  'rome': CityCoord(41.90, 12.50),
  'milan': CityCoord(45.46, 9.19),
  'oslo': CityCoord(59.91, 10.75),
  'stockholm': CityCoord(59.33, 18.07),
  'copenhagen': CityCoord(55.68, 12.57),
  'istanbul': CityCoord(41.01, 28.98),
  // North America
  'new york': CityCoord(40.71, -74.01),
  'chicago': CityCoord(41.88, -87.63),
  'houston': CityCoord(29.76, -95.37),
  'dallas': CityCoord(32.78, -96.80),
  'los angeles': CityCoord(34.05, -118.24),
  'san francisco': CityCoord(37.77, -122.42),
  'seattle': CityCoord(47.61, -122.33),
  'washington': CityCoord(38.91, -77.04),
  'atlanta': CityCoord(33.75, -84.39),
  'toronto': CityCoord(43.65, -79.38),
  'vancouver': CityCoord(49.28, -123.12),
  'calgary': CityCoord(51.04, -114.07),
  'montreal': CityCoord(45.50, -73.57),
  // Oceania / East Asia
  'sydney': CityCoord(-33.87, 151.21),
  'melbourne': CityCoord(-37.81, 144.96),
  'brisbane': CityCoord(-27.47, 153.03),
  'perth': CityCoord(-31.95, 115.86),
  'auckland': CityCoord(-36.85, 174.76),
  'kuala lumpur': CityCoord(3.14, 101.69),
  'singapore': CityCoord(1.35, 103.82),
  'hong kong': CityCoord(22.32, 114.17),
  'tokyo': CityCoord(35.68, 139.69),
  'seoul': CityCoord(37.57, 126.98),
  'beijing': CityCoord(39.90, 116.40),
};

/// City-centre coordinates for [city] (optionally disambiguated by
/// [country]); null when the city is not in the gazetteer yet — the
/// relative still appears in the list, just without a pin.
CityCoord? cityCoord(String city, [String country = '']) {
  final c = _norm(city);
  if (c.isEmpty) return null;
  return _cities['$c|${_norm(country)}'] ?? _cities[c];
}

/// Relatives sharing one living city (a map pin / cluster).
class LocationGroup {
  const LocationGroup({
    required this.city,
    required this.country,
    required this.members,
    this.coord,
  });
  final String city;
  final String country;
  final List<Member> members;
  final CityCoord? coord;

  String get label => country.trim().isEmpty ? city : '$city, $country';
}

/// Living relatives who opted in to the map, grouped by city,
/// biggest cluster first. Members who did not opt in, or who have no
/// living city yet, are not included.
List<LocationGroup> familyLocations(FamilyTree tree) {
  final byKey = <String, List<Member>>{};
  final labels = <String, (String, String)>{};
  for (final m in tree.members) {
    if (!m.isLiving || !m.showOnMap) continue;
    final city = m.livingCity.trim();
    if (city.isEmpty) continue;
    final key = '${_norm(city)}|${_norm(m.livingCountry)}';
    byKey.putIfAbsent(key, () => []).add(m);
    labels.putIfAbsent(key, () => (city, m.livingCountry.trim()));
  }
  final groups = [
    for (final e in byKey.entries)
      LocationGroup(
        city: labels[e.key]!.$1,
        country: labels[e.key]!.$2,
        members: e.value
          ..sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          ),
        coord: cityCoord(labels[e.key]!.$1, labels[e.key]!.$2),
      ),
  ];
  groups.sort((a, b) {
    final byCount = b.members.length.compareTo(a.members.length);
    return byCount != 0
        ? byCount
        : a.city.toLowerCase().compareTo(b.city.toLowerCase());
  });
  return groups;
}

/// Distinct countries among opted-in living relatives.
int locationCountryCount(FamilyTree tree) =>
    familyLocations(tree)
        .map((g) => _norm(g.country))
        .where((c) => c.isNotEmpty)
        .toSet()
        .length;

/// Living relatives not shown on the map (no opt-in or no city yet).
int hiddenFromMapCount(FamilyTree tree) => tree.members
    .where((m) => m.isLiving && (!m.showOnMap || m.livingCity.trim().isEmpty))
    .length;

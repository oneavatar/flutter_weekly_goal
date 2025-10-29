import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _recentCitiesKey = 'recent_cities';

  Future<List<String>> getRecentCities() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_recentCitiesKey) ?? [];
  }

  Future<void> addCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    final cities = prefs.getStringList(_recentCitiesKey) ?? [];
    if (!cities.contains(city)) {
      cities.insert(0, city);
      if (cities.length > 5) cities.removeLast(); // keep last 5 only
      await prefs.setStringList(_recentCitiesKey, cities);
    }
  }

  Future<void> clearRecentCities() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recentCitiesKey);
  }
}

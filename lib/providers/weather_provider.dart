import 'package:flutter/material.dart';
import 'package:flutter_weely_goal/services/storage_service.dart';
import 'package:flutter_weely_goal/services/weather_services.dart';
import '../models/weather_model.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherService _weatherService = WeatherService();
  final StorageService _storageService = StorageService();
  List<String> recentCities = [];

  Weather? _weather;
  bool _isLoading = false;
  String? _error;

  Weather? get weather => _weather;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadRecentCities() async {
    recentCities = await _storageService.getRecentCities();
    notifyListeners();
  }

  Future<void> fetchWeather(String city) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final fetchedWeather = await _weatherService.fetchWeather(city);
      _weather = fetchedWeather;

      await _storageService.addCity(city);
      await loadRecentCities();
    } catch (e) {
      _error = 'Failed to fetch weather data';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> clearHistory() async {
    await _storageService.clearRecentCities();
    await loadRecentCities();
  }
}

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

enum WeatherStatus { initial, loading, success, error }

class WeatherProvider extends ChangeNotifier {
  final WeatherService _service = WeatherService();

  WeatherData? _weatherData;
  WeatherStatus _status = WeatherStatus.initial;
  String _errorMessage = '';
  String _lastCity = 'London';
  bool _isCelsius = true;
  List<String> _recentCities = [];

  WeatherData? get weatherData => _weatherData;
  WeatherStatus get status => _status;
  String get errorMessage => _errorMessage;
  String get lastCity => _lastCity;
  bool get isCelsius => _isCelsius;
  List<String> get recentCities => _recentCities;

  double convertTemp(double celsius) =>
      _isCelsius ? celsius : (celsius * 9 / 5) + 32;

  String get tempUnit => _isCelsius ? '°C' : '°F';

  WeatherProvider() {
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _isCelsius = prefs.getBool('isCelsius') ?? true;
    _lastCity = prefs.getString('lastCity') ?? 'London';
    _recentCities = prefs.getStringList('recentCities') ?? [];
    notifyListeners();
    await fetchWeather(_lastCity);
  }

  Future<void> fetchWeather(String city) async {
    _status = WeatherStatus.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      _weatherData = await _service.getWeatherByCity(city);
      _lastCity = city;
      _status = WeatherStatus.success;
      _addToRecent(city);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('lastCity', city);
    } catch (e) {
      _errorMessage = e.toString();
      _status = WeatherStatus.error;
    }

    notifyListeners();
  }

  void toggleUnit() async {
    _isCelsius = !_isCelsius;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isCelsius', _isCelsius);
    notifyListeners();
  }

  void _addToRecent(String city) async {
    _recentCities.remove(city);
    _recentCities.insert(0, city);
    if (_recentCities.length > 5) _recentCities = _recentCities.sublist(0, 5);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('recentCities', _recentCities);
  }
}

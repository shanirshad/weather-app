import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  // Replace with your OpenWeatherMap API key from https://openweathermap.org/api
  static const String _apiKey = 'YOUR_API_KEY_HERE';
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  /// Fetch current weather + hourly forecast by city name
  Future<WeatherData> getWeatherByCity(String city) async {
    final currentUrl =
        '$_baseUrl/weather?q=$city&appid=$_apiKey&units=metric';
    final forecastUrl =
        '$_baseUrl/forecast?q=$city&appid=$_apiKey&units=metric';

    final responses = await Future.wait([
      http.get(Uri.parse(currentUrl)),
      http.get(Uri.parse(forecastUrl)),
    ]);

    if (responses[0].statusCode != 200) {
      final body = jsonDecode(responses[0].body);
      throw WeatherException(body['message'] ?? 'City not found');
    }

    final currentJson = jsonDecode(responses[0].body) as Map<String, dynamic>;
    final forecastJson = jsonDecode(responses[1].body) as Map<String, dynamic>;

    final List<dynamic> forecastList = forecastJson['list'];

    // Build daily forecast — pick one entry per day (noon if available)
    final Map<String, dynamic> dailyMap = {};
    for (final item in forecastList) {
      final dt = DateTime.fromMillisecondsSinceEpoch((item['dt'] as int) * 1000);
      final key = '${dt.year}-${dt.month}-${dt.day}';
      if (!dailyMap.containsKey(key)) {
        dailyMap[key] = item;
      } else {
        // Prefer entry closest to 12:00
        final existing = DateTime.fromMillisecondsSinceEpoch(
            (dailyMap[key]!['dt'] as int) * 1000);
        if ((dt.hour - 12).abs() < (existing.hour - 12).abs()) {
          dailyMap[key] = item;
        }
      }
    }

    // Reshape daily entries to include min/max
    final Map<String, Map<String, double>> minMaxMap = {};
    for (final item in forecastList) {
      final dt = DateTime.fromMillisecondsSinceEpoch((item['dt'] as int) * 1000);
      final key = '${dt.year}-${dt.month}-${dt.day}';
      final temp = (item['main']['temp'] as num).toDouble();
      if (!minMaxMap.containsKey(key)) {
        minMaxMap[key] = {'min': temp, 'max': temp};
      } else {
        if (temp < minMaxMap[key]!['min']!) minMaxMap[key]!['min'] = temp;
        if (temp > minMaxMap[key]!['max']!) minMaxMap[key]!['max'] = temp;
      }
    }

    final dailyList = dailyMap.entries.map((e) {
      final item = e.value as Map<String, dynamic>;
      final minMax = minMaxMap[e.key]!;
      return {
        'dt': item['dt'],
        'temp': {
          'min': minMax['min'],
          'max': minMax['max'],
        },
        'weather': item['weather'],
        'pop': item['pop'] ?? 0,
      };
    }).toList();

    return WeatherData.fromJson(
      currentJson,
      currentJson['name'] as String,
      currentJson['sys']['country'] as String,
      forecastList,
      dailyList,
    );
  }

  /// Fetch weather by coordinates
  Future<WeatherData> getWeatherByCoords(double lat, double lon) async {
    final currentUrl =
        '$_baseUrl/weather?lat=$lat&lon=$lon&appid=$_apiKey&units=metric';
    final forecastUrl =
        '$_baseUrl/forecast?lat=$lat&lon=$lon&appid=$_apiKey&units=metric';

    final responses = await Future.wait([
      http.get(Uri.parse(currentUrl)),
      http.get(Uri.parse(forecastUrl)),
    ]);

    if (responses[0].statusCode != 200) {
      throw WeatherException('Location not found');
    }

    final currentJson = jsonDecode(responses[0].body) as Map<String, dynamic>;
    final forecastJson = jsonDecode(responses[1].body) as Map<String, dynamic>;
    final List<dynamic> forecastList = forecastJson['list'];

    return WeatherData.fromJson(
      currentJson,
      currentJson['name'] as String,
      currentJson['sys']['country'] as String,
      forecastList,
      [],
    );
  }
}

class WeatherException implements Exception {
  final String message;
  WeatherException(this.message);

  @override
  String toString() => message;
}

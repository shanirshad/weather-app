import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class OpenMeteoService {
  static const String _baseUrl = 'https://api.open-meteo.com/v1/forecast';

  Future<RouteWeather> getWeatherForPoint(LatLng point) async {
    final url = '$_baseUrl?latitude=${point.latitude}&longitude=${point.longitude}&current_weather=true';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final current = data['current_weather'];

      return RouteWeather(
        point: point,
        temperature: (current['temperature'] as num).toDouble(),
        weatherCode: current['weathercode'] as int,
        isDay: current['is_day'] == 1,
      );
    }
    throw Exception('Failed to fetch weather for ${point.latitude}, ${point.longitude}');
  }

  String getWeatherDescription(int code) {
    // Simplified Open-Meteo WMO Weather interpretation codes
    if (code == 0) return 'Clear sky';
    if (code <= 3) return 'Partly cloudy';
    if (code <= 48) return 'Fog';
    if (code <= 55) return 'Drizzle';
    if (code <= 65) return 'Rain';
    if (code <= 77) return 'Snow';
    if (code <= 82) return 'Rain showers';
    if (code <= 86) return 'Snow showers';
    if (code <= 99) return 'Thunderstorm';
    return 'Unknown';
  }
}

class RouteWeather {
  final LatLng point;
  final double temperature;
  final int weatherCode;
  final bool isDay;

  RouteWeather({
    required this.point,
    required this.temperature,
    required this.weatherCode,
    required this.isDay,
  });
}

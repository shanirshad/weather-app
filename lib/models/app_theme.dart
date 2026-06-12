import 'package:flutter/material.dart';

class AppTheme {
  static const _primaryColor = Color(0xFF1B4F8A);

  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _primaryColor,
          brightness: Brightness.light,
        ),
        fontFamily: 'SF Pro Display',
        scaffoldBackgroundColor: Colors.transparent,
      );

  static ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _primaryColor,
          brightness: Brightness.dark,
        ),
        fontFamily: 'SF Pro Display',
        scaffoldBackgroundColor: Colors.transparent,
      );

  /// Gradient based on weather condition
  static List<Color> backgroundGradient(String main) {
    switch (main.toLowerCase()) {
      case 'clear':
        return [const Color(0xFF1E90FF), const Color(0xFF87CEEB)];
      case 'clouds':
        return [const Color(0xFF4A5568), const Color(0xFF718096)];
      case 'rain':
      case 'drizzle':
        return [const Color(0xFF2D3748), const Color(0xFF4A5568)];
      case 'thunderstorm':
        return [const Color(0xFF1A202C), const Color(0xFF2D3748)];
      case 'snow':
        return [const Color(0xFF90CDF4), const Color(0xFFBEE3F8)];
      case 'mist':
      case 'fog':
      case 'haze':
        return [const Color(0xFF718096), const Color(0xFFA0AEC0)];
      default:
        return [const Color(0xFF2B6CB0), const Color(0xFF4299E1)];
    }
  }

  static Color cardColor(String main) {
    return Colors.white.withOpacity(0.15);
  }

  static String weatherEmoji(String main) {
    switch (main.toLowerCase()) {
      case 'clear':
        return '☀️';
      case 'clouds':
        return '☁️';
      case 'rain':
        return '🌧️';
      case 'drizzle':
        return '🌦️';
      case 'thunderstorm':
        return '⛈️';
      case 'snow':
        return '❄️';
      case 'mist':
      case 'fog':
      case 'haze':
        return '🌫️';
      default:
        return '🌤️';
    }
  }

  static String windDirection(int deg) {
    const dirs = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    return dirs[((deg + 22.5) / 45).floor() % 8];
  }
}

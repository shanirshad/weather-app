import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/screens/route_forecast_screen.dart';
import 'models/app_theme.dart';
import 'services/weather_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => WeatherProvider(),
      child: const WeatherApp(),
    ),
  );
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Route Forecast',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const RouteForecastScreen(),
    );
  }
}

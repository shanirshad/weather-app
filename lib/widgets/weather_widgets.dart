import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/weather_model.dart';
import '../models/app_theme.dart';

// ─── Glass Card ─────────────────────────────────────────────────────────────
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: Colors.white.withOpacity(0.25), width: 1),
      ),
      child: child,
    );
  }
}

// ─── Stat Tile ───────────────────────────────────────────────────────────────
class StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const StatTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white70, size: 16),
              const SizedBox(width: 6),
              Text(label,
                  style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Hourly Forecast Row ─────────────────────────────────────────────────────
class HourlyForecastRow extends StatelessWidget {
  final List<HourlyForecast> hourly;
  final bool isCelsius;
  final double Function(double) convertTemp;

  const HourlyForecastRow({
    super.key,
    required this.hourly,
    required this.isCelsius,
    required this.convertTemp,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: hourly.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final h = hourly[i];
          final isNow = i == 0;
          return GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isNow ? 'Now' : DateFormat('ha').format(h.time),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight:
                        isNow ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                Text(
                  _owmIconToEmoji(h.icon),
                  style: const TextStyle(fontSize: 22),
                ),
                Text(
                  '${convertTemp(h.temp).round()}°',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ─── Daily Forecast List ─────────────────────────────────────────────────────
class DailyForecastList extends StatelessWidget {
  final List<DailyForecast> daily;
  final bool isCelsius;
  final double Function(double) convertTemp;

  const DailyForecastList({
    super.key,
    required this.daily,
    required this.isCelsius,
    required this.convertTemp,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Column(
        children: daily.asMap().entries.map((entry) {
          final i = entry.key;
          final d = entry.value;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    SizedBox(
                      width: 90,
                      child: Text(
                        i == 0
                            ? 'Today'
                            : i == 1
                                ? 'Tomorrow'
                                : DateFormat('EEEE').format(d.date),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Text(_owmIconToEmoji(d.icon),
                        style: const TextStyle(fontSize: 20)),
                    const Spacer(),
                    if (d.pop > 0)
                      Text(
                        '💧 ${(d.pop * 100).round()}%',
                        style: const TextStyle(
                          color: Colors.lightBlueAccent,
                          fontSize: 12,
                        ),
                      ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 80,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '${convertTemp(d.tempMin).round()}°',
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${convertTemp(d.tempMax).round()}°',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (i < daily.length - 1)
                Divider(color: Colors.white.withOpacity(0.15), height: 1),
            ],
          );
        }).toList(),
      ),
    );
  }
}

// ─── Helper ──────────────────────────────────────────────────────────────────
String _owmIconToEmoji(String icon) {
  // Map OpenWeatherMap icon codes to emojis
  const map = {
    '01d': '☀️', '01n': '🌙',
    '02d': '⛅', '02n': '☁️',
    '03d': '☁️', '03n': '☁️',
    '04d': '☁️', '04n': '☁️',
    '09d': '🌧️', '09n': '🌧️',
    '10d': '🌦️', '10n': '🌧️',
    '11d': '⛈️', '11n': '⛈️',
    '13d': '❄️', '13n': '❄️',
    '50d': '🌫️', '50n': '🌫️',
  };
  return map[icon] ?? '🌤️';
}

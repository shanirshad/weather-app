class WeatherData {
  final String cityName;
  final String country;
  final double temperature;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int humidity;
  final double windSpeed;
  final int windDeg;
  final String description;
  final String icon;
  final String main;
  final int visibility;
  final double uvi;
  final DateTime sunrise;
  final DateTime sunset;
  final List<HourlyForecast> hourly;
  final List<DailyForecast> daily;

  WeatherData({
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.windSpeed,
    required this.windDeg,
    required this.description,
    required this.icon,
    required this.main,
    required this.visibility,
    required this.uvi,
    required this.sunrise,
    required this.sunset,
    required this.hourly,
    required this.daily,
  });

  /// Build from OpenWeatherMap /weather + /forecast merged result
  factory WeatherData.fromJson(
    Map<String, dynamic> current,
    String city,
    String country,
    List<dynamic> hourlyList,
    List<dynamic> dailyList,
  ) {
    return WeatherData(
      cityName: city,
      country: country,
      temperature: (current['main']['temp'] as num).toDouble(),
      feelsLike: (current['main']['feels_like'] as num).toDouble(),
      tempMin: (current['main']['temp_min'] as num).toDouble(),
      tempMax: (current['main']['temp_max'] as num).toDouble(),
      humidity: current['main']['humidity'] as int,
      windSpeed: (current['wind']['speed'] as num).toDouble(),
      windDeg: (current['wind']['deg'] as num).toInt(),
      description: current['weather'][0]['description'] as String,
      icon: current['weather'][0]['icon'] as String,
      main: current['weather'][0]['main'] as String,
      visibility: (current['visibility'] as num).toInt(),
      uvi: 0,
      sunrise: DateTime.fromMillisecondsSinceEpoch(
          (current['sys']['sunrise'] as int) * 1000),
      sunset: DateTime.fromMillisecondsSinceEpoch(
          (current['sys']['sunset'] as int) * 1000),
      hourly: hourlyList
          .take(24)
          .map((e) => HourlyForecast.fromJson(e))
          .toList(),
      daily: dailyList.map((e) => DailyForecast.fromJson(e)).toList(),
    );
  }
}

class HourlyForecast {
  final DateTime time;
  final double temp;
  final String icon;
  final String description;
  final double pop; // probability of precipitation

  HourlyForecast({
    required this.time,
    required this.temp,
    required this.icon,
    required this.description,
    required this.pop,
  });

  factory HourlyForecast.fromJson(Map<String, dynamic> json) {
    return HourlyForecast(
      time: DateTime.fromMillisecondsSinceEpoch((json['dt'] as int) * 1000),
      temp: (json['main']['temp'] as num).toDouble(),
      icon: json['weather'][0]['icon'] as String,
      description: json['weather'][0]['description'] as String,
      pop: ((json['pop'] ?? 0) as num).toDouble(),
    );
  }
}

class DailyForecast {
  final DateTime date;
  final double tempMin;
  final double tempMax;
  final String icon;
  final String description;
  final double pop;

  DailyForecast({
    required this.date,
    required this.tempMin,
    required this.tempMax,
    required this.icon,
    required this.description,
    required this.pop,
  });

  factory DailyForecast.fromJson(Map<String, dynamic> json) {
    return DailyForecast(
      date: DateTime.fromMillisecondsSinceEpoch((json['dt'] as int) * 1000),
      tempMin: (json['temp']['min'] as num).toDouble(),
      tempMax: (json['temp']['max'] as num).toDouble(),
      icon: json['weather'][0]['icon'] as String,
      description: json['weather'][0]['description'] as String,
      pop: ((json['pop'] ?? 0) as num).toDouble(),
    );
  }
}

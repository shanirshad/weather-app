import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/app_theme.dart';
import '../services/weather_provider.dart';
import '../widgets/weather_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _fadeController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _search(BuildContext context) {
    final city = _searchController.text.trim();
    if (city.isNotEmpty) {
      context.read<WeatherProvider>().fetchWeather(city);
      FocusScope.of(context).unfocus();
      _searchController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();
    final gradient = provider.weatherData != null
        ? AppTheme.backgroundGradient(provider.weatherData!.main)
        : [const Color(0xFF1E90FF), const Color(0xFF87CEEB)];

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 800),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(context, provider)),
              if (provider.status == WeatherStatus.loading)
                const SliverFillRemaining(child: _LoadingIndicator()),
              if (provider.status == WeatherStatus.error)
                SliverFillRemaining(
                  child: _ErrorView(message: provider.errorMessage),
                ),
              if (provider.status == WeatherStatus.success &&
                  provider.weatherData != null)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _MainWeatherCard(provider: provider),
                      const SizedBox(height: 20),
                      _SectionLabel(label: 'Hourly Forecast'),
                      const SizedBox(height: 10),
                      HourlyForecastRow(
                        hourly: provider.weatherData!.hourly,
                        isCelsius: provider.isCelsius,
                        convertTemp: provider.convertTemp,
                      ),
                      const SizedBox(height: 20),
                      _SectionLabel(label: '5-Day Forecast'),
                      const SizedBox(height: 10),
                      if (provider.weatherData!.daily.isNotEmpty)
                        DailyForecastList(
                          daily: provider.weatherData!.daily,
                          isCelsius: provider.isCelsius,
                          convertTemp: provider.convertTemp,
                        ),
                      const SizedBox(height: 20),
                      _SectionLabel(label: 'Details'),
                      const SizedBox(height: 10),
                      _DetailsGrid(provider: provider),
                    ]),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WeatherProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              borderRadius: 50,
              child: TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.white),
                cursorColor: Colors.white,
                decoration: const InputDecoration(
                  hintText: 'Search city…',
                  hintStyle: TextStyle(color: Colors.white60),
                  border: InputBorder.none,
                  icon: Icon(Icons.search, color: Colors.white70),
                ),
                onSubmitted: (_) => _search(context),
                textInputAction: TextInputAction.search,
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () => provider.toggleUnit(),
            child: GlassCard(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              borderRadius: 50,
              child: Text(
                provider.isCelsius ? '°C' : '°F',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Main weather hero card ──────────────────────────────────────────────────
class _MainWeatherCard extends StatelessWidget {
  final WeatherProvider provider;
  const _MainWeatherCard({required this.provider});

  @override
  Widget build(BuildContext context) {
    final w = provider.weatherData!;
    return Column(
      children: [
        const SizedBox(height: 16),
        // Location
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.location_on, color: Colors.white70, size: 16),
            const SizedBox(width: 4),
            Text(
              '${w.cityName}, ${w.country}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          DateFormat('EEEE, MMM d').format(DateTime.now()),
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
        const SizedBox(height: 20),
        // Big emoji
        Text(
          AppTheme.weatherEmoji(w.main),
          style: const TextStyle(fontSize: 80),
        ),
        const SizedBox(height: 12),
        // Temperature
        Text(
          '${provider.convertTemp(w.temperature).round()}${provider.tempUnit}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 72,
            fontWeight: FontWeight.w200,
            height: 1,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _capitalize(w.description),
          style: const TextStyle(color: Colors.white70, fontSize: 16),
        ),
        const SizedBox(height: 12),
        // Feels like + H/L
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Feels like ${provider.convertTemp(w.feelsLike).round()}°',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(width: 16),
            Text(
              'H:${provider.convertTemp(w.tempMax).round()}° L:${provider.convertTemp(w.tempMin).round()}°',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

// ─── Details 2x3 grid ───────────────────────────────────────────────────────
class _DetailsGrid extends StatelessWidget {
  final WeatherProvider provider;
  const _DetailsGrid({required this.provider});

  @override
  Widget build(BuildContext context) {
    final w = provider.weatherData!;
    final tiles = [
      StatTile(
          label: 'Humidity',
          value: '${w.humidity}%',
          icon: Icons.water_drop_outlined),
      StatTile(
          label: 'Wind',
          value:
              '${w.windSpeed.round()} m/s ${AppTheme.windDirection(w.windDeg)}',
          icon: Icons.air),
      StatTile(
          label: 'Visibility',
          value: '${(w.visibility / 1000).toStringAsFixed(1)} km',
          icon: Icons.visibility_outlined),
      StatTile(
          label: 'Sunrise',
          value: DateFormat('h:mm a').format(w.sunrise),
          icon: Icons.wb_twilight),
      StatTile(
          label: 'Sunset',
          value: DateFormat('h:mm a').format(w.sunset),
          icon: Icons.nights_stay_outlined),
      StatTile(
          label: 'Pressure',
          value: '1013 hPa',
          icon: Icons.compress),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: tiles,
    );
  }
}

// ─── Section label ───────────────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        color: Colors.white70,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.4,
      ),
    );
  }
}

// ─── Loading ─────────────────────────────────────────────────────────────────
class _LoadingIndicator extends StatelessWidget {
  const _LoadingIndicator();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Colors.white),
          SizedBox(height: 16),
          Text('Fetching weather…',
              style: TextStyle(color: Colors.white70, fontSize: 14)),
        ],
      ),
    );
  }
}

// ─── Error ───────────────────────────────────────────────────────────────────
class _ErrorView extends StatelessWidget {
  final String message;
  const _ErrorView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🌩️', style: TextStyle(fontSize: 60)),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () =>
                  context.read<WeatherProvider>().fetchWeather('London'),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.white),
                foregroundColor: Colors.white,
              ),
              child: const Text('Try London'),
            ),
          ],
        ),
      ),
    );
  }
}

String _capitalize(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

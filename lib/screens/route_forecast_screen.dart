import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../services/route_service.dart';
import '../services/open_meteo_service.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class RouteForecastScreen extends StatefulWidget {
  const RouteForecastScreen({super.key});

  @override
  State<RouteForecastScreen> createState() => _RouteForecastScreenState();
}

class _RouteForecastScreenState extends State<RouteForecastScreen> {
  final _originController = TextEditingController(text: 'London');
  final _destinationController = TextEditingController(text: 'Paris');

  final RouteService _routeService = RouteService();
  final OpenMeteoService _weatherService = OpenMeteoService();
  final MapController _mapController = MapController();

  List<LatLng> _routePoints = [];
  List<RouteWeather> _weatherMarkers = [];
  bool _isLoading = false;

  Future<LatLng?> _geocode(String address) async {
    final url = 'https://nominatim.openstreetmap.org/search?q=$address&format=json&limit=1';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data.isNotEmpty) {
        return LatLng(
          double.parse(data[0]['lat']),
          double.parse(data[0]['lon']),
        );
      }
    }
    return null;
  }

  Future<void> _calculateRoute() async {
    setState(() {
      _isLoading = true;
      _routePoints = [];
      _weatherMarkers = [];
    });

    try {
      // 1. Geocode locations using Nominatim (better web support)
      LatLng? origin = await _geocode(_originController.text);
      LatLng? destination = await _geocode(_destinationController.text);

      if (origin == null || destination == null) throw 'Location not found';

      // 2. Fetch Route
      RouteData routeData = await _routeService.getRoute(origin, destination);

      // 3. Sample Points
      List<LatLng> sampledPoints = _routeService.samplePoints(routeData.points, interval: 100);

      // 4. Fetch Weather for sampled points
      List<RouteWeather> weatherResults = [];
      for (var point in sampledPoints) {
        try {
          RouteWeather weather = await _weatherService.getWeatherForPoint(point);
          weatherResults.add(weather);
        } catch (e) {
          print('Error fetching weather for point: $e');
        }
      }

      setState(() {
        _routePoints = routeData.points;
        _weatherMarkers = weatherResults;
        _isLoading = false;
      });

      // Fit map to bounds
      if (_routePoints.isNotEmpty) {
        final bounds = LatLngBounds.fromPoints(_routePoints);
        _mapController.fitBounds(bounds, options: const FitBoundsOptions(padding: EdgeInsets.all(50)));
      }

    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Route Forecast'),
        backgroundColor: Colors.blueAccent,
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              center: const LatLng(51.5074, -0.1278),
              zoom: 6.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.weather_app',
              ),
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: _routePoints,
                    strokeWidth: 4,
                    color: Colors.blue,
                  ),
                ],
              ),
              MarkerLayer(
                markers: _weatherMarkers.map<Marker>((w) {
                  return Marker(
                    point: w.point,
                    child: GestureDetector(
                      onTap: () {
                        _showWeatherDetails(w);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.8),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.blueAccent),
                        ),
                        child: Icon(
                          _getWeatherIcon(w.weatherCode),
                          color: Colors.orange,
                          size: 20,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          Positioned(
            top: 10,
            left: 10,
            right: 10,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _originController,
                      decoration: const InputDecoration(labelText: 'Origin'),
                    ),
                    TextField(
                      controller: _destinationController,
                      decoration: const InputDecoration(labelText: 'Destination'),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _calculateRoute,
                      child: _isLoading
                        ? const CircularProgressIndicator()
                        : const Text('Calculate Route Forecast'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getWeatherIcon(int code) {
    if (code == 0) return Icons.wb_sunny;
    if (code <= 3) return Icons.cloud_queue;
    if (code <= 48) return Icons.visibility_off;
    if (code <= 65) return Icons.umbrella;
    if (code <= 77) return Icons.ac_unit;
    if (code <= 82) return Icons.beach_access;
    return Icons.wb_cloudy;
  }

  void _showWeatherDetails(RouteWeather w) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Weather Detail'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Temperature: ${w.temperature}°C'),
            Text('Condition: ${_weatherService.getWeatherDescription(w.weatherCode)}'),
            Text('Location: ${w.point.latitude.toStringAsFixed(2)}, ${w.point.longitude.toStringAsFixed(2)}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }
}

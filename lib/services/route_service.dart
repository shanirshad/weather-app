import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';

class RouteService {
  static const String _osrmBaseUrl = 'https://router.project-osrm.org/route/v1/driving';

  Future<RouteData> getRoute(LatLng start, LatLng end) async {
    final url = '$_osrmBaseUrl/${start.longitude},${start.latitude};${end.longitude},${end.latitude}?overview=full&geometries=polyline';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['code'] == 'Ok') {
        final route = data['routes'][0];
        final String encodedPolyline = route['geometry'];
        final double distance = (route['distance'] as num).toDouble();
        final double duration = (route['duration'] as num).toDouble();

        PolylinePoints polylinePoints = PolylinePoints();
        List<PointLatLng> result = polylinePoints.decodePolyline(encodedPolyline);
        List<LatLng> points = result.map((p) => LatLng(p.latitude, p.longitude)).toList();

        return RouteData(
          points: points,
          distance: distance,
          duration: duration,
        );
      }
    }
    throw Exception('Failed to fetch route');
  }

  List<LatLng> samplePoints(List<LatLng> points, {int interval = 50}) {
    List<LatLng> sampled = [];
    if (points.isEmpty) return sampled;

    sampled.add(points.first);
    for (int i = interval; i < points.length - 1; i += interval) {
      sampled.add(points[i]);
    }
    if (points.length > 1) {
      sampled.add(points.last);
    }
    return sampled;
  }
}

class RouteData {
  final List<LatLng> points;
  final double distance; // in meters
  final double duration; // in seconds

  RouteData({
    required this.points,
    required this.distance,
    required this.duration,
  });
}

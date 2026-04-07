import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../errors/app_exception.dart';
import '../../config/app_constants.dart';

class ApiClient {
  // OSRM: маршрут алу (тегін, API кілт керек емес)
  static Future<Map<String, dynamic>> getRoute(LatLng origin, LatLng dest) async {
    final url = Uri.parse(
      '${AppConstants.osrmBaseUrl}/${origin.longitude},${origin.latitude};'
      '${dest.longitude},${dest.latitude}'
      '?overview=full&geometries=geojson&steps=false',
    );
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      }
      throw const NetworkException('Маршрут жүктелмеді');
    } catch (e) {
      if (e is AppException) rethrow;
      throw const NetworkException();
    }
  }

  // Nominatim: мекенжай іздеу (тегін, API кілт керек емес)
  static Future<List<Map<String, dynamic>>> searchAddress(String query) async {
    final url = Uri.parse(
      '${AppConstants.nominatimBaseUrl}/search'
      '?q=${Uri.encodeComponent(query)}'
      '&format=json&limit=5&accept-language=kk,ru',
    );
    try {
      final response = await http.get(
        url,
        headers: {'User-Agent': 'TulparGo/1.0'},
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(json.decode(response.body));
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  // Nominatim: кері геокодинг (координат → мекенжай)
  static Future<String> reverseGeocode(LatLng location) async {
    final url = Uri.parse(
      '${AppConstants.nominatimBaseUrl}/reverse'
      '?lat=${location.latitude}&lon=${location.longitude}'
      '&format=json&accept-language=kk,ru',
    );
    try {
      final response = await http.get(
        url,
        headers: {'User-Agent': 'TulparGo/1.0'},
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        return data['display_name'] as String? ?? 'Белгісіз мекенжай';
      }
      return 'Белгісіз мекенжай';
    } catch (_) {
      return 'Белгісіз мекенжай';
    }
  }

  // OSRM жауабынан маршрут нүктелерін алу
  static List<LatLng> parseRoutePoints(Map<String, dynamic> osrmResponse) {
    try {
      final routes = osrmResponse['routes'] as List;
      if (routes.isEmpty) return [];
      final geometry = routes[0]['geometry'] as Map<String, dynamic>;
      final coords = geometry['coordinates'] as List;
      return coords.map((c) => LatLng(c[1].toDouble(), c[0].toDouble())).toList();
    } catch (_) {
      return [];
    }
  }

  static double parseDistance(Map<String, dynamic> osrmResponse) {
    try {
      final routes = osrmResponse['routes'] as List;
      if (routes.isEmpty) return 0;
      return ((routes[0]['distance'] as num) / 1000); // метр → км
    } catch (_) {
      return 0;
    }
  }

  static int parseDuration(Map<String, dynamic> osrmResponse) {
    try {
      final routes = osrmResponse['routes'] as List;
      if (routes.isEmpty) return 0;
      return ((routes[0]['duration'] as num) / 60).round(); // секунд → минут
    } catch (_) {
      return 0;
    }
  }
}

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import 'package:rydo/core/models/route_result.dart';
import 'package:rydo/core/utils/exceptions.dart';

class RoutingService {
  static const _host = 'router.project-osrm.org';
  static const _timeout = Duration(seconds: 15);

  Future<RouteResult> getShortestRoute(LatLng from, LatLng to) async {
    final coordinates =
        '${from.longitude},${from.latitude};'
        '${to.longitude},${to.latitude}';

    final uri = Uri.https(_host, '/route/v1/driving/$coordinates', {
      'overview': 'full',
      'geometries': 'geojson',
      'alternatives': 'true',
    });

    final response = await http.get(uri).timeout(_timeout);

    Map<String, dynamic> data;
    try {
      data = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw Exception('Routing service unavailable');
    }

    final code = data['code'];
    if (code == 'NoRoute') throw RouteNotFoundException();
    if (response.statusCode != 200 || code != 'Ok') {
      throw Exception('Routing service error');
    }

    final routes = (data['routes'] as List?) ?? [];
    if (routes.isEmpty) throw RouteNotFoundException();

    // Pick the route with the smallest distance.
    final best = routes.reduce(
      (a, b) => (a['distance'] as num) <= (b['distance'] as num) ? a : b,
    ) as Map<String, dynamic>;

    final coords = best['geometry']['coordinates'] as List;
    final points = coords
        .map(
          (c) => LatLng(
            (c[1] as num).toDouble(), // OSRM gives [lng, lat]
            (c[0] as num).toDouble(),
          ),
        )
        .toList();

    return RouteResult(
      points,
      (best['distance'] as num).toDouble(),
      (best['duration'] as num).toDouble(),
    );
  }
}

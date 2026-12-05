import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import 'package:rydo/core/constants/app_constants.dart';

class GeocodingService {
  static const _host = 'nominatim.openstreetmap.org';
  static const _headers = {'User-Agent': AppConstants.nominatimUserAgent};

  /// Turns coordinates into a readable place name using Nominatim (OSM).
  Future<String> reverse(LatLng point) async {
    final uri = Uri.https(_host, '/reverse', {
      'format': 'jsonv2',
      'lat': '${point.latitude}',
      'lon': '${point.longitude}',
      'zoom': '18',
      'addressdetails': '1',
      'accept-language': 'en',
    });

    final response = await http
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Could not get the place name');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (data['error'] != null) return 'Unknown place';
    return _formatName(data);
  }

  String _formatName(Map<String, dynamic> data) {
    final name = (data['name'] as String?)?.trim() ?? '';
    final address = (data['address'] as Map<String, dynamic>?) ?? {};

    final road = address['road'] as String?;
    final area =
        (address['suburb'] ??
                address['neighbourhood'] ??
                address['city_district'] ??
                address['city'] ??
                address['town'] ??
                address['village'])
            as String?;

    final parts = <String>[if (name.isNotEmpty) name else ?road, ?area];

    if (parts.isNotEmpty) return parts.toSet().join(', ');
    return (data['display_name'] as String?) ?? 'Unknown place';
  }
}

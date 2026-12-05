import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import 'package:rydo/core/constants/app_constants.dart';
import 'package:rydo/core/models/place.dart';

class GeocodingService {
  static const _host = 'nominatim.openstreetmap.org';
  static const _headers = {'User-Agent': AppConstants.nominatimUserAgent};
  static const _timeout = Duration(seconds: 10);

  /// Turns coordinates into a readable place name.
  Future<String> reverse(LatLng point) async {
    final uri = Uri.https(_host, '/reverse', {
      'format': 'jsonv2',
      'lat': '${point.latitude}',
      'lon': '${point.longitude}',
      'zoom': '18',
      'addressdetails': '1',
      'accept-language': 'en',
    });

    final response = await http.get(uri, headers: _headers).timeout(_timeout);
    if (response.statusCode != 200) {
      throw Exception('Could not get the place name');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (data['error'] != null) return 'Unknown place';
    return _formatName(data);
  }

  /// Searches places by text. Results near [near] are ranked first.
  Future<List<Place>> search(String query, {LatLng? near}) async {
    final params = <String, String>{
      'q': query,
      'format': 'jsonv2',
      'limit': '5',
      'addressdetails': '1',
      'accept-language': 'en',
    };

    if (near != null) {
      const d = 0.5; // roughly a 50 km box, only used to rank nearby results
      params['viewbox'] =
          '${near.longitude - d},${near.latitude + d},'
          '${near.longitude + d},${near.latitude - d}';
      params['bounded'] = '0';
    }

    final uri = Uri.https(_host, '/search', params);
    final response = await http.get(uri, headers: _headers).timeout(_timeout);
    if (response.statusCode != 200) throw Exception('Search failed');

    final list = jsonDecode(response.body) as List;
    return list.map((item) {
      final m = item as Map<String, dynamic>;
      return Place(
        name: _formatName(m),
        point: LatLng(double.parse(m['lat']), double.parse(m['lon'])),
      );
    }).toList();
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

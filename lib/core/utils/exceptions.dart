class LocationPermissionException implements Exception {
  @override
  String toString() => 'Location permission denied';
}

class RouteNotFoundException implements Exception {
  @override
  String toString() => 'No route found between these places';
}
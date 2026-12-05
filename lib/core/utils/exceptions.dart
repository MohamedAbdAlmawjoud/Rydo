class LocationPermissionException implements Exception {
  @override
  String toString() => 'Location permission denied';
}

class LocationDisabledException implements Exception {
  @override
  String toString() => 'Location services are turned off';
}

class RouteNotFoundException implements Exception {
  @override
  String toString() => 'No route found between these places';
}

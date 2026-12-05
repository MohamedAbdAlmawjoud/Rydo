import 'package:latlong2/latlong.dart';

class AppConstants {
  AppConstants._();

  /// Fallback location (Cairo) if we can't get the user's position.
  static const defaultLocation = LatLng(30.0444, 31.2357);
  static const defaultZoom = 15.0;

  static const tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  /// Must match the applicationId in android/app/build.gradle(.kts).
  static const userAgentPackage = 'com.example.rydo';

  /// Required by Nominatim's usage policy.
  static const nominatimUserAgent = 'RydoApp/1.0';

  static const pricePerKm = 10.0; // EGP, fake price for the demo
}

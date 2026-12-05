import 'dart:math';

import 'package:rydo/core/constants/app_constants.dart';

/// Fake fare for the demo: price per km, with a minimum fare.
double calculatePrice(double distanceMeters) {
  final fare = (distanceMeters / 1000) * AppConstants.pricePerKm;
  return max(10.0, fare).roundToDouble();
}

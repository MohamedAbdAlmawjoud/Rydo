/// 850 -> "850 m", 6400 -> "6.4 km"
String formatDistance(double meters) {
  if (meters < 1000) return '${meters.round()} m';
  return '${(meters / 1000).toStringAsFixed(1)} km';
}

/// 40 -> "< 1 min", 840 -> "14 min", 4500 -> "1 h 15 min"
String formatDuration(double seconds) {
  final minutes = (seconds / 60).round();
  if (minutes < 1) return '< 1 min';
  if (minutes < 60) return '$minutes min';

  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0 ? '$hours h' : '$hours h $rest min';
}

/// 64.0 -> "64 EGP"
String formatPrice(double price) => '${price.round()} EGP';

// Math Formula: P_predicted = (P_2025 * 0.6) + (P_2024 * 0.4)
double calculatePredictedCutoff(Map<String, dynamic> faculty, String section) {
  final List<dynamic> degrees = faculty['minimumDegrees'] ?? [];
  double? p2025;
  double? p2024;

  for (var d in degrees) {
    if (d['section'] == section) {
      if (d['year'] == 2025) {
        p2025 = (d['minimumPercent'] as num).toDouble();
      } else if (d['year'] == 2024) {
        p2024 = (d['minimumPercent'] as num).toDouble();
      }
    }
  }

  if (p2025 != null && p2024 != null) {
    return p2025 * 0.6 + p2024 * 0.4;
  } else if (p2025 != null) {
    return p2025;
  } else if (p2024 != null) {
    return p2024;
  }
  return 0.0;
}

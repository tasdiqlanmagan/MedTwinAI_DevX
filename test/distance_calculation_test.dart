import 'dart:math';
import 'package:flutter_test/flutter_test.dart';

double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
  var p = 0.017453292519943295; // Math.PI / 180
  var c = cos;
  var a = 0.5 - c((lat2 - lat1) * p)/2 + 
        c(lat1 * p) * c(lat2 * p) * 
        (1 - c((lon2 - lon1) * p))/2;
  return 12742 * asin(sqrt(a)); // 2 * R; R = 6371 km
}

void main() {
  group('Distance Calculation (Haversine)', () {
    test('calculates correct distance between Tashkent locations', () {
      // Akfa Medline coordinates: 41.3444, 69.2081
      // Respublika Shoshilinch (16-gorbolnitsa): 41.2829, 69.1915
      // Approximated distance is roughly 6.9 - 7.0 km
      final dist = calculateDistance(41.3444, 69.2081, 41.2829, 69.1915);
      expect(dist, closeTo(6.96, 0.2));
    });

    test('calculates zero distance for same coordinates', () {
      final dist = calculateDistance(41.3444, 69.2081, 41.3444, 69.2081);
      expect(dist, equals(0.0));
    });

    test('calculates correct distance between Tashkent and Samarkand', () {
      // Tashkent: 41.2995, 69.2401
      // Samarkand: 39.6542, 66.9597
      // Approximated distance is around 268 km
      final dist = calculateDistance(41.2995, 69.2401, 39.6542, 66.9597);
      expect(dist, closeTo(268.0, 5.0));
    });
  });
}

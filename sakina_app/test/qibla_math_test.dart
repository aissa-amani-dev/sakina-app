import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_app/core/utils/qibla_math.dart';

void main() {
  test('Algiers Qibla bearing is approximately east-southeast (~105°)', () {
    final bearing = QiblaMath.calculateBearingDegrees(36.7538, 3.0588);
    expect(bearing, greaterThan(100));
    expect(bearing, lessThan(112));
  });

  test('Relative turn handles wrap-around cleanly', () {
    expect(
      QiblaMath.relativeTurnDegrees(qiblaBearing: 10, deviceHeading: 350),
      closeTo(20, 0.001),
    );
    expect(
      QiblaMath.relativeTurnDegrees(qiblaBearing: 350, deviceHeading: 10),
      closeTo(-20, 0.001),
    );
  });

  test('Distance from Algiers to Kaaba is around 3,900 km', () {
    final km = QiblaMath.distanceToKaabaKm(36.7538, 3.0588);
    expect(km, greaterThan(3700));
    expect(km, lessThan(4100));
  });
}

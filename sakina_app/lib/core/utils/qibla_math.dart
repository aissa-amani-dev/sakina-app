import 'dart:math' as math;
import '../constants/app_constants.dart';

/// معادلة القبلة الدقيقة الواردة في التقرير (صفحة 20):
/// θ = atan2( sin Δλ , cos φ1 · tan φ2 − sin φ1 · cos Δλ )
class QiblaMath {
  QiblaMath._();

  static double calculateBearingDegrees(double latitude, double longitude) {
    final phi1 = _degToRad(latitude);
    final phi2 = _degToRad(AppConstants.kaabaLatitude);
    final deltaLambda = _degToRad(AppConstants.kaabaLongitude - longitude);

    final y = math.sin(deltaLambda);
    final x = math.cos(phi1) * math.tan(phi2) -
        math.sin(phi1) * math.cos(deltaLambda);

    final bearingRad = math.atan2(y, x);
    return (_radToDeg(bearingRad) + 360.0) % 360.0;
  }

  /// المسافة بالكيلومتر باستخدام صيغة Haversine (لاكتشاف السفر والمسافة إلى مكة).
  static double distanceKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadiusKm = 6371.0;
    final dLat = _degToRad(lat2 - lat1);
    final dLon = _degToRad(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degToRad(lat1)) *
            math.cos(_degToRad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double distanceToKaabaKm(double latitude, double longitude) {
    return distanceKm(
      latitude,
      longitude,
      AppConstants.kaabaLatitude,
      AppConstants.kaabaLongitude,
    );
  }

  /// الفرق الزاوي الموقّع (-180..+180) لإخبار المستخدم: "أدر يميناً/يساراً X°".
  static double relativeTurnDegrees({
    required double qiblaBearing,
    required double deviceHeading,
  }) {
    var diff = (qiblaBearing - deviceHeading + 540.0) % 360.0 - 180.0;
    if (diff == -180.0) diff = 180.0;
    return diff;
  }

  static double _degToRad(double deg) => deg * math.pi / 180.0;
  static double _radToDeg(double rad) => rad * 180.0 / math.pi;
}

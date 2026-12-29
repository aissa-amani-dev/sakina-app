import 'dart:math' as math;
import '../../core/constants/calculation_methods.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/prayer_models.dart';

/// واجهة عامة لمحرّك حساب المواقيت (تسمح لاحقاً باستبدال المحرّك بـ `package:adhan` بسهولة).
abstract class IPrayerCalculator {
  DailyPrayerTimes calculateForDate({
    required DateTime date,
    required double latitude,
    required double longitude,
    required CalculationMethodConfig method,
    required AsrMadhab madhab,
    required Map<String, int> offsets,
  });
}

/// محرك حساب فلكي محلي دقيق (PrayTimes / Jean Meeus) يعمل 100% دون إنترنت.
/// يطبق إعداد الجزائر الافتراضي (الفجر 18°، العشاء 17°) كما في التقرير ص20.
class OfflineAstronomicalPrayerCalculator implements IPrayerCalculator {
  const OfflineAstronomicalPrayerCalculator();

  @override
  DailyPrayerTimes calculateForDate({
    required DateTime date,
    required double latitude,
    required double longitude,
    required CalculationMethodConfig method,
    required AsrMadhab madhab,
    required Map<String, int> offsets,
  }) {
    final tzOffsetHours = date.timeZoneOffset.inMinutes / 60.0;
    final jd = _julianDate(date.year, date.month, date.day) - longitude / (15.0 * 24.0);

    // حساب أولي لزمن الظهيرة والانحراف الشمسي ومعادلة الزمن
    final noonH = _midDay(jd, 0.5);
    final sunriseH = _sunAngleTime(jd, 0.833, latitude, 0.25, ccw: true);
    final sunsetH = _sunAngleTime(jd, 0.833, latitude, 0.75, ccw: false);
    final fajrH = _sunAngleTime(jd, method.fajrAngle, latitude, 0.2, ccw: true);
    final asrFactor = madhab == AsrMadhab.hanafi ? 2.0 : 1.0;
    final asrH = _asrTime(jd, asrFactor, latitude, 0.55);

    double ishaH;
    if (method.ishaIntervalMinutes != null) {
      ishaH = sunsetH + method.ishaIntervalMinutes! / 60.0;
    } else {
      ishaH = _sunAngleTime(jd, method.ishaAngle, latitude, 0.85, ccw: false);
    }

    // تحويل الساعات الشمسية إلى التوقيت المحلي
    DateTime toLocal(double solarHours, int offsetMinutes) {
      var h = solarHours + tzOffsetHours - longitude / 15.0;
      while (h < 0) {
        h += 24;
      }
      while (h >= 24) {
        h -= 24;
      }
      final totalMinutes = (h * 60.0).round() + offsetMinutes;
      return DateTime(date.year, date.month, date.day).add(
        Duration(minutes: totalMinutes),
      );
    }

    return DailyPrayerTimes(
      date: DateTime(date.year, date.month, date.day),
      fajr: toLocal(fajrH, offsets['fajr'] ?? 0),
      sunrise: toLocal(sunriseH, 0),
      dhuhr: toLocal(noonH, offsets['dhuhr'] ?? 0),
      asr: toLocal(asrH, offsets['asr'] ?? 0),
      maghrib: toLocal(sunsetH, offsets['maghrib'] ?? 0),
      isha: toLocal(ishaH, offsets['isha'] ?? 0),
    );
  }

  double _julianDate(int year, int month, int day) {
    var y = year;
    var m = month;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100.0).floor();
    final b = 2 - a + (a / 4.0).floor();
    return (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        day +
        b -
        1524.5;
  }

  // (declinationDeg, equationOfTimeHours)
  (double, double) _sunPosition(double jd) {
    final d = jd - 2451545.0;
    final g = _fixAngle(357.529 + 0.98560028 * d);
    final q = _fixAngle(280.459 + 0.98564736 * d);
    final l = _fixAngle(
      q + 1.915 * _dSin(g) + 0.020 * _dSin(2 * g),
    );

    final e = 23.439 - 0.00000036 * d;
    final ra = _dAtan2(_dCos(e) * _dSin(l), _dCos(l)) / 15.0;
    final eqt = q / 15.0 - _fixHour(ra);
    final decl = _dAsin(_dSin(e) * _dSin(l));
    return (decl, eqt);
  }

  double _midDay(double jd, double fraction) {
    final (_, eqt) = _sunPosition(jd + fraction);
    return _fixHour(12.0 - eqt);
  }

  double _sunAngleTime(
    double jd,
    double angleDeg,
    double latDeg,
    double fraction, {
    required bool ccw,
  }) {
    final (decl, _) = _sunPosition(jd + fraction);
    final noon = _midDay(jd, fraction);
    final numVal = -_dSin(angleDeg) - _dSin(decl) * _dSin(latDeg);
    final denVal = _dCos(decl) * _dCos(latDeg);
    final ratio = (numVal / denVal).clamp(-1.0, 1.0);
    final t = _dAcos(ratio) / 15.0;
    return noon + (ccw ? -t : t);
  }

  double _asrTime(double jd, double factor, double latDeg, double fraction) {
    final (decl, _) = _sunPosition(jd + fraction);
    final angle = -_dAcot(factor + _dTan((latDeg - decl).abs()));
    return _sunAngleTime(jd, angle, latDeg, fraction, ccw: false);
  }

  double _fixAngle(double a) => a - 360.0 * (a / 360.0).floor();
  double _fixHour(double h) => h - 24.0 * (h / 24.0).floor();

  double _dSin(double d) => math.sin(d * math.pi / 180.0);
  double _dCos(double d) => math.cos(d * math.pi / 180.0);
  double _dTan(double d) => math.tan(d * math.pi / 180.0);
  double _dAsin(double x) => math.asin(x.clamp(-1.0, 1.0)) * 180.0 / math.pi;
  double _dAcos(double x) => math.acos(x.clamp(-1.0, 1.0)) * 180.0 / math.pi;
  double _dAtan2(double y, double x) => math.atan2(y, x) * 180.0 / math.pi;
  double _dAcot(double x) => math.atan(1.0 / x) * 180.0 / math.pi;
}

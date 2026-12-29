import 'package:flutter_compass/flutter_compass.dart';

/// خدمة قراءة مستشعر البوصلة مع دعم حالة غياب الحساس (صفحة 17 من التقرير).
class QiblaCompassService {
  const QiblaCompassService();

  Stream<CompassEvent>? get headingStream => FlutterCompass.events;
}

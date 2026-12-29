import 'package:geolocator/geolocator.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/qibla_math.dart';

class DeviceLocationResult {
  const DeviceLocationResult({
    required this.latitude,
    required this.longitude,
    this.errorMessage,
  });

  final double? latitude;
  final double? longitude;
  final String? errorMessage;

  bool get isSuccess => latitude != null && longitude != null;
}

/// خدمة الموقع المحلية: تبقى الإحداثيات داخل الجهاز فقط ولا تُرسَل لأي خادم.
class LocationService {
  const LocationService();

  Future<DeviceLocationResult> getCurrentPosition() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const DeviceLocationResult(
          latitude: null,
          longitude: null,
          errorMessage: 'خدمة الموقع مغلقة. يمكنك اختيار المدينة يدوياً.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const DeviceLocationResult(
          latitude: null,
          longitude: null,
          errorMessage: 'لم يُمنح إذن الموقع. تم التبديل لاختيار المدينة يدوياً.',
        );
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low, // يكفي لمواقيت الصلاة ويوفر البطارية والخصوصية
        ),
      );
      return DeviceLocationResult(
        latitude: pos.latitude,
        longitude: pos.longitude,
      );
    } catch (_) {
      return const DeviceLocationResult(
        latitude: null,
        longitude: null,
        errorMessage: 'تعذّر تحديد الموقع حالياً. اختر المدينة يدوياً.',
      );
    }
  }

  /// اكتشاف السفر عند تغيّر الإحداثيات بأكثر من 30 كم (صفحة 18 من التقرير).
  bool didTravelFar({
    required double oldLat,
    required double oldLon,
    required double newLat,
    required double newLon,
  }) {
    final km = QiblaMath.distanceKm(oldLat, oldLon, newLat, newLon);
    return km >= AppConstants.travelDistanceThresholdKm;
  }
}

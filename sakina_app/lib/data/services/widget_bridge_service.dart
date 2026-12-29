import '../../domain/models/prayer_models.dart';

/// جسر جاهز لربط أداة الشاشة الرئيسية (Home Screen Widget) على Android عبر `home_widget`.
/// يتماشى مع توصية التقرير بجعل الميزة مجانية وسريعة الوصول دون حظر بالإعلانات.
class WidgetBridgeService {
  const WidgetBridgeService();

  Map<String, String> buildWidgetPayload({
    required DailyPrayerTimes times,
    required String cityName,
    required int prayedCount,
  }) {
    final now = DateTime.now();
    final next = times.nextPrayer(now);
    final nextTime = times.nextPrayerTime(now);
    return {
      'city': cityName,
      'nextPrayer': next.key,
      'nextTimeIso': nextTime.toIso8601String(),
      'prayedCount': '$prayedCount/5',
      'fajr': times.fajr.toIso8601String(),
      'dhuhr': times.dhuhr.toIso8601String(),
      'asr': times.asr.toIso8601String(),
      'maghrib': times.maghrib.toIso8601String(),
      'isha': times.isha.toIso8601String(),
    };
  }

  Future<void> pushUpdate(Map<String, String> payload) async {
    // عند تفعيل حزمة home_widget:
    // for (final e in payload.entries) {
    //   await HomeWidget.saveWidgetData<String>(e.key, e.value);
    // }
    // await HomeWidget.updateWidget(androidName: 'PrayerTimesWidgetProvider');
  }
}

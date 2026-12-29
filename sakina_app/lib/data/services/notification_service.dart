import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../../core/constants/app_constants.dart';
import '../../core/constants/calculation_methods.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/prayer_models.dart';
import 'prayer_calculation_service.dart';

/// خدمة جدولة الأذان والتنبيهات المحلية لـ 7 أيام قادمة دون إنترنت (التقرير ص20 وص21).
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  static const _channelIdAdhan = 'sakina_adhan_channel';
  static const _channelIdReminder = 'sakina_reminder_channel';

  Future<void> initialize() async {
    if (_initialized) return;
    tz.initializeTimeZones();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _plugin.initialize(initSettings);

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelIdAdhan,
        'تنبيهات الأذان',
        description: 'إشعارات دخول وقت الصلاة مع صوت الأذان أو الاهتزاز.',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
      ),
    );
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelIdReminder,
        'تذكير قبل الصلاة',
        description: 'تنبيه هادئ قبل دخول وقت الصلاة.',
        importance: Importance.high,
        playSound: true,
      ),
    );

    _initialized = true;
  }

  Future<bool> requestPermission() async {
    await initialize();
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await androidPlugin?.requestNotificationsPermission();
    try {
      await androidPlugin?.requestExactAlarmsPermission();
    } catch (_) {
      // بعض الإصدارات تمنحه تلقائياً أو تتطلب فتح الإعدادات يدوياً.
    }
    return granted ?? false;
  }

  Future<void> sendTestNotification({required String lang}) async {
    await initialize();
    final title = lang == 'en'
        ? 'Sakina — Adhan Test'
        : (lang == 'fr' ? 'Sakina — Test Adhan' : 'سكينة — تجربة تنبيه الأذان');
    final body = lang == 'en'
        ? 'Notifications are working correctly.'
        : (lang == 'fr'
            ? 'Les notifications fonctionnent correctement.'
            : 'التنبيهات تعمل بنجاح. تأكد من استثناء التطبيق من قيود البطارية.');

    await _plugin.show(
      99999,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelIdAdhan,
          'تنبيهات الأذان',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }

  /// جدولة صلوات الأيام السبعة القادمة + تذكير قبل الصلاة.
  Future<int> scheduleNextDays({
    required AppSettings settings,
    required IPrayerCalculator calculator,
    int days = AppConstants.scheduledNotificationDays,
  }) async {
    await initialize();
    await _plugin.cancelAll();

    final method = CalculationMethods.byId(settings.methodId);
    final now = DateTime.now();
    var scheduledCount = 0;

    for (var dayOffset = 0; dayOffset < days; dayOffset++) {
      final targetDate = DateTime(now.year, now.month, now.day + dayOffset);
      final times = calculator.calculateForDate(
        date: targetDate,
        latitude: settings.latitude,
        longitude: settings.longitude,
        method: method,
        madhab: settings.madhab,
        offsets: settings.prayerOffsets,
      );

      for (final prayer in PrayerIdX.obligatory) {
        final mode = settings.prayerSoundModes[prayer.key] ?? PrayerSoundMode.adhan;
        if (mode == PrayerSoundMode.silent) continue;

        final prayerTime = times.timeFor(prayer);
        if (prayerTime.isAfter(now)) {
          final id = dayOffset * 100 + prayer.index;
          await _scheduleOne(
            id: id,
            when: prayerTime,
            title: _prayerTitle(prayer, settings.lang),
            body: _prayerBody(prayer, settings.cityName, settings.lang),
            channelId: _channelIdAdhan,
            playSound: mode == PrayerSoundMode.adhan || mode == PrayerSoundMode.beep,
            enableVibration: mode != PrayerSoundMode.silent,
          );
          scheduledCount++;
        }

        // تذكير قبل الصلاة
        final preMin = settings.prayerReminderMinutes[prayer.key] ?? 0;
        if (preMin > 0) {
          final reminderTime = prayerTime.subtract(Duration(minutes: preMin));
          if (reminderTime.isAfter(now)) {
            final remId = 5000 + dayOffset * 100 + prayer.index;
            await _scheduleOne(
              id: remId,
              when: reminderTime,
              title: _prayerTitle(prayer, settings.lang),
              body: settings.lang == 'ar'
                  ? 'بقي $preMin دقائق على دخول وقت الصلاة.'
                  : '$preMin min left until prayer time.',
              channelId: _channelIdReminder,
              playSound: false,
              enableVibration: true,
            );
            scheduledCount++;
          }
        }
      }
    }

    return scheduledCount;
  }

  Future<void> _scheduleOne({
    required int id,
    required DateTime when,
    required String title,
    required String body,
    required String channelId,
    required bool playSound,
    required bool enableVibration,
  }) async {
    final tzDate = tz.TZDateTime.from(when, tz.local);
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tzDate,
      NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelId == _channelIdAdhan ? 'تنبيهات الأذان' : 'تذكير قبل الصلاة',
          importance: Importance.max,
          priority: Priority.high,
          playSound: playSound,
          enableVibration: enableVibration,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  String _prayerTitle(PrayerId id, String lang) {
    if (lang == 'ar') {
      switch (id) {
        case PrayerId.fajr:
          return 'حان وقت صلاة الفجر';
        case PrayerId.dhuhr:
          return 'حان وقت صلاة الظهر';
        case PrayerId.asr:
          return 'حان وقت صلاة العصر';
        case PrayerId.maghrib:
          return 'حان وقت صلاة المغرب';
        case PrayerId.isha:
          return 'حان وقت صلاة العشاء';
        case PrayerId.sunrise:
          return 'وقت الشروق';
      }
    }
    return 'Time for ${id.name.toUpperCase()}';
  }

  String _prayerBody(PrayerId id, String city, String lang) {
    if (lang == 'ar') return 'بتوقيت $city — الله أكبر';
    return '$city local time';
  }
}

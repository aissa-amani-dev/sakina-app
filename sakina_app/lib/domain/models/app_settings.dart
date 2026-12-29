import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';

enum AsrMadhab { standard, hanafi }

enum PrayerSoundMode { adhan, beep, vibrate, silent }

class AppSettings {
  const AppSettings({
    this.lang = 'ar',
    this.methodId = 'algeria',
    this.themeMode = AppThemeModeOption.dark,
    this.use24Hour = false,
    this.madhab = AsrMadhab.standard,
    this.cityName = AppConstants.defaultCityNameAr,
    this.latitude = AppConstants.defaultLatitude,
    this.longitude = AppConstants.defaultLongitude,
    this.hijriDayOffset = 0,
    this.dailyReadingGoalMinutes = 5,
    this.selectedRiwaya = 'hafs',
    this.selectedReciterId = 'alafasy',
    this.muadhinName = 'مؤذن هادئ',
    this.prayerOffsets = const {
      'fajr': 0,
      'dhuhr': 0,
      'asr': 0,
      'maghrib': 0,
      'isha': 0,
    },
    this.prayerSoundModes = const {
      'fajr': PrayerSoundMode.adhan,
      'dhuhr': PrayerSoundMode.adhan,
      'asr': PrayerSoundMode.adhan,
      'maghrib': PrayerSoundMode.adhan,
      'isha': PrayerSoundMode.adhan,
    },
    this.prayerReminderMinutes = const {
      'fajr': 10,
      'dhuhr': 10,
      'asr': 10,
      'maghrib': 10,
      'isha': 10,
    },
    this.onboardingDone = false,
  });

  final String lang;
  final String methodId;
  final AppThemeModeOption themeMode;
  final bool use24Hour;
  final AsrMadhab madhab;
  final String cityName;
  final double latitude;
  final double longitude;
  final int hijriDayOffset;
  final int dailyReadingGoalMinutes;
  final String selectedRiwaya;
  final String selectedReciterId;
  final String muadhinName;
  final Map<String, int> prayerOffsets;
  final Map<String, PrayerSoundMode> prayerSoundModes;
  final Map<String, int> prayerReminderMinutes;
  final bool onboardingDone;

  AppSettings copyWith({
    String? lang,
    String? methodId,
    AppThemeModeOption? themeMode,
    bool? use24Hour,
    AsrMadhab? madhab,
    String? cityName,
    double? latitude,
    double? longitude,
    int? hijriDayOffset,
    int? dailyReadingGoalMinutes,
    String? selectedRiwaya,
    String? selectedReciterId,
    String? muadhinName,
    Map<String, int>? prayerOffsets,
    Map<String, PrayerSoundMode>? prayerSoundModes,
    Map<String, int>? prayerReminderMinutes,
    bool? onboardingDone,
  }) {
    return AppSettings(
      lang: lang ?? this.lang,
      methodId: methodId ?? this.methodId,
      themeMode: themeMode ?? this.themeMode,
      use24Hour: use24Hour ?? this.use24Hour,
      madhab: madhab ?? this.madhab,
      cityName: cityName ?? this.cityName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      hijriDayOffset: hijriDayOffset ?? this.hijriDayOffset,
      dailyReadingGoalMinutes:
          dailyReadingGoalMinutes ?? this.dailyReadingGoalMinutes,
      selectedRiwaya: selectedRiwaya ?? this.selectedRiwaya,
      selectedReciterId: selectedReciterId ?? this.selectedReciterId,
      muadhinName: muadhinName ?? this.muadhinName,
      prayerOffsets: prayerOffsets ?? this.prayerOffsets,
      prayerSoundModes: prayerSoundModes ?? this.prayerSoundModes,
      prayerReminderMinutes:
          prayerReminderMinutes ?? this.prayerReminderMinutes,
      onboardingDone: onboardingDone ?? this.onboardingDone,
    );
  }
}

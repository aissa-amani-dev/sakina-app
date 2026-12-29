import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/app_settings.dart';
import '../services/database_service.dart';

class SettingsRepository {
  SettingsRepository({DatabaseService? dbService})
      : _dbService = dbService ?? DatabaseService.instance;

  final DatabaseService _dbService;

  Future<AppSettings> load() async {
    final db = await _dbService.database;
    final rows = await db.query('settings');
    if (rows.isEmpty) return const AppSettings();

    final map = <String, String>{};
    for (final row in rows) {
      map[row['key'] as String] = row['value'] as String;
    }

    Map<String, int> decodeIntMap(String? raw, Map<String, int> fallback) {
      if (raw == null) return fallback;
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        return decoded.map((k, v) => MapEntry(k, (v as num).toInt()));
      } catch (_) {
        return fallback;
      }
    }

    Map<String, PrayerSoundMode> decodeSoundMap(String? raw) {
      const defaults = {
        'fajr': PrayerSoundMode.adhan,
        'dhuhr': PrayerSoundMode.adhan,
        'asr': PrayerSoundMode.adhan,
        'maghrib': PrayerSoundMode.adhan,
        'isha': PrayerSoundMode.adhan,
      };
      if (raw == null) return defaults;
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        return decoded.map((k, v) => MapEntry(
              k,
              PrayerSoundMode.values.firstWhere(
                (e) => e.name == v,
                orElse: () => PrayerSoundMode.adhan,
              ),
            ));
      } catch (_) {
        return defaults;
      }
    }

    return AppSettings(
      lang: map['lang'] ?? 'ar',
      methodId: map['methodId'] ?? 'algeria',
      themeMode: AppThemeModeOption.values.firstWhere(
        (t) => t.name == (map['themeMode'] ?? 'dark'),
        orElse: () => AppThemeModeOption.dark,
      ),
      use24Hour: map['use24Hour'] == '1',
      madhab: map['madhab'] == 'hanafi' ? AsrMadhab.hanafi : AsrMadhab.standard,
      cityName: map['cityName'] ?? 'الجزائر العاصمة',
      latitude: double.tryParse(map['latitude'] ?? '') ?? 36.7538,
      longitude: double.tryParse(map['longitude'] ?? '') ?? 3.0588,
      hijriDayOffset: int.tryParse(map['hijriDayOffset'] ?? '') ?? 0,
      dailyReadingGoalMinutes:
          int.tryParse(map['dailyReadingGoalMinutes'] ?? '') ?? 5,
      selectedRiwaya: map['selectedRiwaya'] ?? 'hafs',
      selectedReciterId: map['selectedReciterId'] ?? 'alafasy',
      muadhinName: map['muadhinName'] ?? 'مؤذن هادئ',
      prayerOffsets: decodeIntMap(
        map['prayerOffsets'],
        const {'fajr': 0, 'dhuhr': 0, 'asr': 0, 'maghrib': 0, 'isha': 0},
      ),
      prayerSoundModes: decodeSoundMap(map['prayerSoundModes']),
      prayerReminderMinutes: decodeIntMap(
        map['prayerReminderMinutes'],
        const {'fajr': 10, 'dhuhr': 10, 'asr': 10, 'maghrib': 10, 'isha': 10},
      ),
      onboardingDone: map['onboardingDone'] == '1',
    );
  }

  Future<void> save(AppSettings settings) async {
    final db = await _dbService.database;
    final entries = <String, String>{
      'lang': settings.lang,
      'methodId': settings.methodId,
      'themeMode': settings.themeMode.name,
      'use24Hour': settings.use24Hour ? '1' : '0',
      'madhab': settings.madhab.name,
      'cityName': settings.cityName,
      'latitude': settings.latitude.toString(),
      'longitude': settings.longitude.toString(),
      'hijriDayOffset': settings.hijriDayOffset.toString(),
      'dailyReadingGoalMinutes': settings.dailyReadingGoalMinutes.toString(),
      'selectedRiwaya': settings.selectedRiwaya,
      'selectedReciterId': settings.selectedReciterId,
      'muadhinName': settings.muadhinName,
      'prayerOffsets': jsonEncode(settings.prayerOffsets),
      'prayerSoundModes': jsonEncode(
        settings.prayerSoundModes.map((k, v) => MapEntry(k, v.name)),
      ),
      'prayerReminderMinutes': jsonEncode(settings.prayerReminderMinutes),
      'onboardingDone': settings.onboardingDone ? '1' : '0',
    };

    final batch = db.batch();
    for (final e in entries.entries) {
      batch.insert(
        'settings',
        {'key': e.key, 'value': e.value},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> deleteAllData() => _dbService.clearAllUserData();
}

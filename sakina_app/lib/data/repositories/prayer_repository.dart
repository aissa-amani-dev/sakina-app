import 'package:sqflite/sqflite.dart';
import '../../core/constants/calculation_methods.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/prayer_models.dart';
import '../services/database_service.dart';
import '../services/prayer_calculation_service.dart';

class PrayerRepository {
  PrayerRepository({
    DatabaseService? dbService,
    IPrayerCalculator? calculator,
  })  : _dbService = dbService ?? DatabaseService.instance,
        calculator = calculator ?? const OfflineAstronomicalPrayerCalculator();

  final DatabaseService _dbService;
  final IPrayerCalculator calculator;

  static String dateKey(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }

  DailyPrayerTimes getTimesForDate(DateTime date, AppSettings settings) {
    return calculator.calculateForDate(
      date: date,
      latitude: settings.latitude,
      longitude: settings.longitude,
      method: CalculationMethods.byId(settings.methodId),
      madhab: settings.madhab,
      offsets: settings.prayerOffsets,
    );
  }

  Future<Map<String, bool>> getPrayerLog(DateTime date) async {
    final db = await _dbService.database;
    final key = dateKey(date);
    final rows = await db.query(
      'prayer_log',
      where: 'date = ?',
      whereArgs: [key],
    );
    final map = <String, bool>{
      for (final p in PrayerIdX.obligatory) p.key: false,
    };
    for (final row in rows) {
      map[row['prayer'] as String] = (row['done'] as int) == 1;
    }
    return map;
  }

  Future<void> setPrayerDone(DateTime date, PrayerId prayer, bool done) async {
    final db = await _dbService.database;
    await db.insert(
      'prayer_log',
      {
        'date': dateKey(date),
        'prayer': prayer.key,
        'done': done ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> markAllDone(DateTime date) async {
    final db = await _dbService.database;
    final key = dateKey(date);
    final batch = db.batch();
    for (final p in PrayerIdX.obligatory) {
      batch.insert(
        'prayer_log',
        {'date': key, 'prayer': p.key, 'done': 1},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  /// عدد الصلوات المصلّاة خلال آخر 7 أيام (للمتابعة والإحصاءات).
  Future<Map<String, int>> getWeeklyCompletionCounts() async {
    final db = await _dbService.database;
    final now = DateTime.now();
    final result = <String, int>{};

    for (var i = 6; i >= 0; i--) {
      final d = DateTime(now.year, now.month, now.day - i);
      final k = dateKey(d);
      final rows = await db.query(
        'prayer_log',
        where: 'date = ? AND done = 1',
        whereArgs: [k],
      );
      result[k] = rows.length;
    }
    return result;
  }

  /// سلسلة الأيام المتتالية (بدون لوم أو تأنيب — التقرير ص17 وص22).
  Future<int> getCurrentStreakDays() async {
    final db = await _dbService.database;
    final now = DateTime.now();
    var streak = 0;

    for (var i = 0; i < 365; i++) {
      final d = DateTime(now.year, now.month, now.day - i);
      final k = dateKey(d);
      final rows = await db.query(
        'prayer_log',
        where: 'date = ? AND done = 1',
        whereArgs: [k],
      );
      if (rows.length >= 5) {
        streak++;
      } else if (i == 0) {
        // اليوم لم ينتهِ بعد؛ لا نكسر السلسلة
        continue;
      } else {
        break;
      }
    }
    return streak;
  }
}

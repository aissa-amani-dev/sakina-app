import 'package:sqflite/sqflite.dart';
import '../../domain/models/tracking_models.dart';
import '../services/database_service.dart';
import 'prayer_repository.dart';

class TrackingRepository {
  TrackingRepository({DatabaseService? dbService})
      : _dbService = dbService ?? DatabaseService.instance;

  final DatabaseService _dbService;

  Future<List<FastingLogEntry>> getFastingLogs() async {
    final db = await _dbService.database;
    final rows = await db.query('fasting_log', orderBy: 'date DESC');
    return rows
        .map(
          (r) => FastingLogEntry(
            dateKey: r['date'] as String,
            type: r['type'] as String,
            completed: (r['completed'] as int) == 1,
          ),
        )
        .toList();
  }

  Future<void> toggleFastingToday({String type = 'sunnah'}) async {
    final db = await _dbService.database;
    final k = PrayerRepository.dateKey(DateTime.now());
    final existing = await db.query('fasting_log', where: 'date = ?', whereArgs: [k]);
    if (existing.isNotEmpty) {
      await db.delete('fasting_log', where: 'date = ?', whereArgs: [k]);
    } else {
      await db.insert(
        'fasting_log',
        {'date': k, 'type': type, 'completed': 1},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<List<JournalEntry>> getJournalEntries() async {
    final db = await _dbService.database;
    final rows = await db.query('journal_entries', orderBy: 'created_at DESC');
    return rows
        .map(
          (r) => JournalEntry(
            id: r['id'] as int,
            dateKey: r['date'] as String,
            mood: r['mood'] as String,
            note: r['note'] as String,
            photoPath: r['photo_path'] as String?,
            createdAt: DateTime.fromMillisecondsSinceEpoch(r['created_at'] as int),
          ),
        )
        .toList();
  }

  Future<void> addJournalEntry({
    required String mood,
    required String note,
    String? photoPath,
  }) async {
    final db = await _dbService.database;
    await db.insert('journal_entries', {
      'date': PrayerRepository.dateKey(DateTime.now()),
      'mood': mood,
      'note': note,
      'photo_path': photoPath,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
  }
}

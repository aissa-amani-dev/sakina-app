import 'package:sqflite/sqflite.dart';
import '../../domain/models/quran_models.dart';
import '../services/database_service.dart';
import '../services/quran_asset_service.dart';
import 'prayer_repository.dart';

class QuranRepository {
  QuranRepository({
    DatabaseService? dbService,
    QuranAssetService? assetService,
  })  : _dbService = dbService ?? DatabaseService.instance,
        _assetService = assetService ?? QuranAssetService();

  final DatabaseService _dbService;
  final QuranAssetService _assetService;

  bool get isTanzilTextAvailable => _assetService.isTanzilTextAvailable;

  Future<List<SurahMeta>> getSurahs() => _assetService.loadSurahMetadata();

  Future<List<AyahItem>> getAyahs(int surahNumber, {String riwaya = 'hafs'}) =>
      _assetService.loadSurahAyahs(surahNumber, riwaya: riwaya);

  Future<List<QuranBookmark>> getBookmarks() async {
    final db = await _dbService.database;
    final rows = await db.query('bookmarks', orderBy: 'created_at DESC');
    return rows
        .map(
          (r) => QuranBookmark(
            id: r['id'] as int,
            surah: r['surah'] as int,
            ayah: r['ayah'] as int,
            createdAt: DateTime.fromMillisecondsSinceEpoch(r['created_at'] as int),
          ),
        )
        .toList();
  }

  Future<bool> toggleBookmark(int surah, int ayah) async {
    final db = await _dbService.database;
    final existing = await db.query(
      'bookmarks',
      where: 'surah = ? AND ayah = ?',
      whereArgs: [surah, ayah],
    );
    if (existing.isNotEmpty) {
      await db.delete(
        'bookmarks',
        where: 'surah = ? AND ayah = ?',
        whereArgs: [surah, ayah],
      );
      return false;
    }
    await db.insert('bookmarks', {
      'surah': surah,
      'ayah': ayah,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
    return true;
  }

  Future<List<RecentReadItem>> getRecents({int limit = 10}) async {
    final db = await _dbService.database;
    final rows = await db.query(
      'quran_recent',
      orderBy: 'read_at DESC',
      limit: limit,
    );
    return rows
        .map(
          (r) => RecentReadItem(
            surah: r['surah'] as int,
            ayah: r['ayah'] as int,
            readAt: DateTime.fromMillisecondsSinceEpoch(r['read_at'] as int),
          ),
        )
        .toList();
  }

  Future<void> recordReadPosition(int surah, int ayah) async {
    final db = await _dbService.database;
    await db.insert(
      'quran_recent',
      {
        'surah': surah,
        'ayah': ayah,
        'read_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> getTodayReadingMinutes() async {
    final db = await _dbService.database;
    final k = PrayerRepository.dateKey(DateTime.now());
    final rows = await db.query(
      'reading_progress',
      where: 'date = ?',
      whereArgs: [k],
    );
    if (rows.isEmpty) return 0;
    return rows.first['minutes'] as int;
  }

  Future<void> addReadingMinutes(int delta, int lastSurah, int lastAyah) async {
    final db = await _dbService.database;
    final k = PrayerRepository.dateKey(DateTime.now());
    final current = await getTodayReadingMinutes();
    await db.insert(
      'reading_progress',
      {
        'date': k,
        'minutes': current + delta,
        'last_surah': lastSurah,
        'last_ayah': lastAyah,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Set<int>> getMemorizedPages() async {
    final db = await _dbService.database;
    final rows = await db.query('memorized_pages');
    return rows.map((r) => r['page'] as int).toSet();
  }

  Future<void> toggleMemorizedPage(int page) async {
    final db = await _dbService.database;
    final existing = await db.query(
      'memorized_pages',
      where: 'page = ?',
      whereArgs: [page],
    );
    if (existing.isNotEmpty) {
      await db.delete('memorized_pages', where: 'page = ?', whereArgs: [page]);
    } else {
      await db.insert('memorized_pages', {
        'page': page,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      });
    }
  }
}

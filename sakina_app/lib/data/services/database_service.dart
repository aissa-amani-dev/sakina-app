import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// قاعدة البيانات المحلية SQLite مطابقة لنموذج البيانات في التقرير (صفحة 20) مع جداول التوسّع.
class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  static const _dbName = 'sakina_local.db';
  static const _dbVersion = 1;

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbDir = await getDatabasesPath();
    final path = p.join(dbDir, _dbName);
    _db = await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );
    return _db!;
  }

  Future<void> _onCreate(Database db, int version) async {
    // settings(lang, method, offsets, theme, ...)
    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    // prayer_log(date, prayer, done)
    await db.execute('''
      CREATE TABLE prayer_log (
        date TEXT NOT NULL,
        prayer TEXT NOT NULL,
        done INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY (date, prayer)
      )
    ''');

    // bookmarks(surah, ayah, created_at)
    await db.execute('''
      CREATE TABLE bookmarks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        surah INTEGER NOT NULL,
        ayah INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        UNIQUE(surah, ayah)
      )
    ''');

    // reading_progress(date, minutes, last_surah, last_ayah)
    await db.execute('''
      CREATE TABLE reading_progress (
        date TEXT PRIMARY KEY,
        minutes INTEGER NOT NULL DEFAULT 0,
        last_surah INTEGER NOT NULL DEFAULT 1,
        last_ayah INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // quran_recent
    await db.execute('''
      CREATE TABLE quran_recent (
        surah INTEGER NOT NULL,
        ayah INTEGER NOT NULL,
        read_at INTEGER NOT NULL,
        PRIMARY KEY (surah, ayah)
      )
    ''');

    // memorized_pages (1..604)
    await db.execute('''
      CREATE TABLE memorized_pages (
        page INTEGER PRIMARY KEY,
        updated_at INTEGER NOT NULL
      )
    ''');

    // tasbih(dhikr, count, target, total_completed)
    await db.execute('''
      CREATE TABLE tasbih (
        dhikr TEXT PRIMARY KEY,
        count INTEGER NOT NULL DEFAULT 0,
        target INTEGER NOT NULL DEFAULT 33,
        total_completed INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // fasting_log
    await db.execute('''
      CREATE TABLE fasting_log (
        date TEXT PRIMARY KEY,
        type TEXT NOT NULL DEFAULT 'sunnah',
        completed INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // journal_entries (يوميات مع تتبع المزاج وصورة اختيارية)
    await db.execute('''
      CREATE TABLE journal_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        mood TEXT NOT NULL,
        note TEXT NOT NULL,
        photo_path TEXT,
        created_at INTEGER NOT NULL
      )
    ''');

    // المجتمع المحلي (قبل ربط Supabase اختيارياً)
    await db.execute('''
      CREATE TABLE community_posts (
        id TEXT PRIMARY KEY,
        author_name TEXT NOT NULL,
        badge TEXT NOT NULL,
        category TEXT NOT NULL,
        text TEXT NOT NULL,
        verse_ref TEXT,
        image_path TEXT,
        created_at INTEGER NOT NULL,
        likes_count INTEGER NOT NULL DEFAULT 0,
        dua_count INTEGER NOT NULL DEFAULT 0,
        comments_count INTEGER NOT NULL DEFAULT 0,
        views_count INTEGER NOT NULL DEFAULT 1,
        liked_by_me INTEGER NOT NULL DEFAULT 0,
        dua_by_me INTEGER NOT NULL DEFAULT 0,
        moderation_status TEXT NOT NULL DEFAULT 'approved'
      )
    ''');

    await db.execute('''
      CREATE TABLE community_comments (
        id TEXT PRIMARY KEY,
        post_id TEXT NOT NULL,
        author_name TEXT NOT NULL,
        text TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE community_reports (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        post_id TEXT NOT NULL,
        reason TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE blocked_users (
        author_name TEXT PRIMARY KEY,
        created_at INTEGER NOT NULL
      )
    ''');

    // أذكار مبدئية للمسبحة
    await db.insert('tasbih', {
      'dhikr': 'اللَّهُ أَكْبَرُ',
      'count': 0,
      'target': 33,
      'total_completed': 0,
    });
    await db.insert('tasbih', {
      'dhikr': 'سُبْحَانَ اللَّهِ',
      'count': 0,
      'target': 33,
      'total_completed': 0,
    });
    await db.insert('tasbih', {
      'dhikr': 'الْحَمْدُ لِلَّهِ',
      'count': 0,
      'target': 33,
      'total_completed': 0,
    });
    await db.insert('tasbih', {
      'dhikr': 'لَا إِلَهَ إِلَّا اللَّهُ',
      'count': 0,
      'target': 99,
      'total_completed': 0,
    });
    await db.insert('tasbih', {
      'dhikr': 'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ',
      'count': 0,
      'target': 33,
      'total_completed': 0,
    });
  }

  /// حذف جميع البيانات المحلية عند طلب المستخدم (مطلب الخصوصية وحذف الحساب — التقرير ص22).
  Future<void> clearAllUserData() async {
    final db = await database;
    final tables = [
      'settings',
      'prayer_log',
      'bookmarks',
      'reading_progress',
      'quran_recent',
      'memorized_pages',
      'fasting_log',
      'journal_entries',
      'community_posts',
      'community_comments',
      'community_reports',
      'blocked_users',
    ];
    for (final t in tables) {
      await db.delete(t);
    }
    await db.update('tasbih', {'count': 0, 'total_completed': 0});
  }
}

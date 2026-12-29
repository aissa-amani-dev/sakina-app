import 'package:sqflite/sqflite.dart';
import '../../domain/models/community_models.dart';
import '../services/database_service.dart';

/// واجهة عامة لمستودع المجتمع — تعمل محلياً الآن ويمكن تبديلها بسهولة إلى Supabase (التقرير ص20 وص22).
abstract class ICommunityRepository {
  Future<List<CommunityPost>> getPosts({String category = 'All'});
  Future<void> createPost({
    required String authorName,
    required String category,
    required String text,
    String? verseRef,
    String? imagePath,
  });
  Future<void> toggleLike(CommunityPost post);
  Future<void> toggleDua(CommunityPost post);
  Future<List<CommunityComment>> getComments(String postId);
  Future<void> addComment(String postId, String authorName, String text);
  Future<void> reportPost(String postId, String reason);
  Future<void> blockAuthor(String authorName);
}

class LocalCommunityRepository implements ICommunityRepository {
  LocalCommunityRepository({DatabaseService? dbService})
      : _dbService = dbService ?? DatabaseService.instance;

  final DatabaseService _dbService;

  Future<void> _seedIfEmpty() async {
    final db = await _dbService.database;
    final count = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM community_posts'),
        ) ??
        0;
    if (count > 0) return;

    final now = DateTime.now().millisecondsSinceEpoch;
    final samples = [
      {
        'id': 'seed_1',
        'author_name': 'أحمد من الجزائر',
        'badge': 'مساهم',
        'category': 'Dua',
        'text': 'اللهم ارزقنا الثبات والسكينة وبارك لنا في أوقاتنا.',
        'verse_ref': null,
        'image_path': null,
        'created_at': now - 3600000 * 3,
        'likes_count': 12,
        'dua_count': 24,
        'comments_count': 1,
        'views_count': 96,
        'liked_by_me': 0,
        'dua_by_me': 0,
        'moderation_status': 'approved',
      },
      {
        'id': 'seed_2',
        'author_name': 'سارة',
        'badge': 'ختمة يومية',
        'category': 'Quran',
        'text': 'تذكير لطيف: 5 دقائق يومياً مع القرآن تصنع فرقاً كبيراً في طمأنينة اليوم.',
        'verse_ref': 'تأمل يومي',
        'image_path': null,
        'created_at': now - 3600000 * 9,
        'likes_count': 19,
        'dua_count': 15,
        'comments_count': 0,
        'views_count': 142,
        'liked_by_me': 0,
        'dua_by_me': 0,
        'moderation_status': 'approved',
      },
      {
        'id': 'seed_3',
        'author_name': 'مجموعة المسجد المحلي',
        'badge': 'البلد',
        'category': 'Country',
        'text': 'لا تنسوا مقارنة مواقيت التطبيق برزنامة مدينتكم المحلية ومشاركتنا أي تعديل بالدقائق.',
        'verse_ref': null,
        'image_path': null,
        'created_at': now - 86400000,
        'likes_count': 8,
        'dua_count': 6,
        'comments_count': 0,
        'views_count': 71,
        'liked_by_me': 0,
        'dua_by_me': 0,
        'moderation_status': 'approved',
      },
    ];

    for (final s in samples) {
      await db.insert('community_posts', s);
    }
    await db.insert('community_comments', {
      'id': 'c_seed_1',
      'post_id': 'seed_1',
      'author_name': 'مستخدم سكينة',
      'text': 'آمين يا رب العالمين.',
      'created_at': now - 3600000 * 2,
    });
  }

  @override
  Future<List<CommunityPost>> getPosts({String category = 'All'}) async {
    await _seedIfEmpty();
    final db = await _dbService.database;
    final blockedRows = await db.query('blocked_users');
    final blockedSet = blockedRows.map((e) => e['author_name'] as String).toSet();

    final rows = category == 'All'
        ? await db.query('community_posts', orderBy: 'created_at DESC')
        : await db.query(
            'community_posts',
            where: 'category = ?',
            whereArgs: [category],
            orderBy: 'created_at DESC',
          );

    return rows
        .where((r) => !blockedSet.contains(r['author_name'] as String))
        .map(
          (r) => CommunityPost(
            id: r['id'] as String,
            authorName: r['author_name'] as String,
            badge: r['badge'] as String,
            category: r['category'] as String,
            text: r['text'] as String,
            verseRef: r['verse_ref'] as String?,
            imagePath: r['image_path'] as String?,
            createdAt: DateTime.fromMillisecondsSinceEpoch(r['created_at'] as int),
            likesCount: r['likes_count'] as int,
            duaCount: r['dua_count'] as int,
            commentsCount: r['comments_count'] as int,
            viewsCount: r['views_count'] as int,
            likedByMe: (r['liked_by_me'] as int) == 1,
            duaByMe: (r['dua_by_me'] as int) == 1,
            moderationStatus: r['moderation_status'] as String,
          ),
        )
        .toList();
  }

  @override
  Future<void> createPost({
    required String authorName,
    required String category,
    required String text,
    String? verseRef,
    String? imagePath,
  }) async {
    final db = await _dbService.database;
    final id = 'post_${DateTime.now().millisecondsSinceEpoch}';
    // أي منشور يحتوي على صورة يمر عبر قائمة المراجعة أولاً (التقرير ص22).
    final status = (imagePath != null && imagePath.isNotEmpty)
        ? 'pending_moderation'
        : 'approved';
    await db.insert('community_posts', {
      'id': id,
      'author_name': authorName,
      'badge': 'عضو',
      'category': category,
      'text': text,
      'verse_ref': verseRef,
      'image_path': imagePath,
      'created_at': DateTime.now().millisecondsSinceEpoch,
      'likes_count': 0,
      'dua_count': 0,
      'comments_count': 0,
      'views_count': 1,
      'liked_by_me': 0,
      'dua_by_me': 0,
      'moderation_status': status,
    });
  }

  @override
  Future<void> toggleLike(CommunityPost post) async {
    final db = await _dbService.database;
    final nextLiked = !post.likedByMe;
    final nextCount = (post.likesCount + (nextLiked ? 1 : -1)).clamp(0, 999999);
    await db.update(
      'community_posts',
      {'liked_by_me': nextLiked ? 1 : 0, 'likes_count': nextCount},
      where: 'id = ?',
      whereArgs: [post.id],
    );
  }

  @override
  Future<void> toggleDua(CommunityPost post) async {
    final db = await _dbService.database;
    final nextDua = !post.duaByMe;
    final nextCount = (post.duaCount + (nextDua ? 1 : -1)).clamp(0, 999999);
    await db.update(
      'community_posts',
      {'dua_by_me': nextDua ? 1 : 0, 'dua_count': nextCount},
      where: 'id = ?',
      whereArgs: [post.id],
    );
  }

  @override
  Future<List<CommunityComment>> getComments(String postId) async {
    final db = await _dbService.database;
    final rows = await db.query(
      'community_comments',
      where: 'post_id = ?',
      whereArgs: [postId],
      orderBy: 'created_at ASC',
    );
    return rows
        .map(
          (r) => CommunityComment(
            id: r['id'] as String,
            postId: r['post_id'] as String,
            authorName: r['author_name'] as String,
            text: r['text'] as String,
            createdAt: DateTime.fromMillisecondsSinceEpoch(r['created_at'] as int),
          ),
        )
        .toList();
  }

  @override
  Future<void> addComment(String postId, String authorName, String text) async {
    final db = await _dbService.database;
    await db.insert('community_comments', {
      'id': 'c_${DateTime.now().millisecondsSinceEpoch}',
      'post_id': postId,
      'author_name': authorName,
      'text': text,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
    await db.rawUpdate(
      'UPDATE community_posts SET comments_count = comments_count + 1 WHERE id = ?',
      [postId],
    );
  }

  @override
  Future<void> reportPost(String postId, String reason) async {
    final db = await _dbService.database;
    await db.insert('community_reports', {
      'post_id': postId,
      'reason': reason,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  @override
  Future<void> blockAuthor(String authorName) async {
    final db = await _dbService.database;
    await db.insert(
      'blocked_users',
      {
        'author_name': authorName,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}

/// قالب جاهز للربط الاختياري مع Supabase عند إضافة حزمة `supabase_flutter`.
/// راجع الجداول المطلوبة في التقرير (posts / comments / reports + moderation queue).
class SupabaseCommunityRepositoryStub extends LocalCommunityRepository {}

class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.authorName,
    required this.badge,
    required this.category, // All, Dua, Quran, Country
    required this.text,
    this.verseRef,
    this.imagePath,
    required this.createdAt,
    this.likesCount = 0,
    this.duaCount = 0,
    this.commentsCount = 0,
    this.viewsCount = 1,
    this.likedByMe = false,
    this.duaByMe = false,
    this.moderationStatus = 'approved', // approved, pending_moderation
  });

  final String id;
  final String authorName;
  final String badge;
  final String category;
  final String text;
  final String? verseRef;
  final String? imagePath;
  final DateTime createdAt;
  final int likesCount;
  final int duaCount;
  final int commentsCount;
  final int viewsCount;
  final bool likedByMe;
  final bool duaByMe;
  final String moderationStatus;

  CommunityPost copyWith({
    int? likesCount,
    int? duaCount,
    int? commentsCount,
    bool? likedByMe,
    bool? duaByMe,
  }) =>
      CommunityPost(
        id: id,
        authorName: authorName,
        badge: badge,
        category: category,
        text: text,
        verseRef: verseRef,
        imagePath: imagePath,
        createdAt: createdAt,
        likesCount: likesCount ?? this.likesCount,
        duaCount: duaCount ?? this.duaCount,
        commentsCount: commentsCount ?? this.commentsCount,
        viewsCount: viewsCount,
        likedByMe: likedByMe ?? this.likedByMe,
        duaByMe: duaByMe ?? this.duaByMe,
        moderationStatus: moderationStatus,
      );
}

class CommunityComment {
  const CommunityComment({
    required this.id,
    required this.postId,
    required this.authorName,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String postId;
  final String authorName;
  final String text;
  final DateTime createdAt;
}

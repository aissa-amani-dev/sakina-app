import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic_time_formatter.dart';
import '../../../domain/models/community_models.dart';
import '../../../l10n/app_strings.dart';
import '../../core/app_controller.dart';
import '../../core/widgets/sakina_card.dart';

/// شاشة المجتمع «أمة» — مطابقة لتشريح التقرير 5.9 (صفحة 16):
/// - شرائح تصنيف: الكل / دعاء / قرآن / البلد.
/// - تفاعل «دعوت لك» + إعجاب + تعليقات + مشاركة + مشاهدات.
/// - زر إبلاغ وحظر وقواعد المجتمع.
/// - زر عائم + لإنشاء منشور، وزر العودة للأعلى.
/// - تعمل محلياً الآن مع قالب جاهز للربط بـ Supabase (صفحة 20 و22).
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final ScrollController _scrollController = ScrollController();
  String _category = 'All';
  List<CommunityPost> _posts = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final posts =
        await widget.controller.communityRepo.getPosts(category: _category);
    if (!mounted) return;
    setState(() => _posts = posts);
  }

  void _openNewPostDialog(AppStrings s) {
    final textCtrl = TextEditingController();
    final verseCtrl = TextEditingController();
    var selectedCat = 'Dua';
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(s.newPost),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 8,
                children: [
                  ('Dua', 'دعاء'),
                  ('Quran', 'قرآن'),
                  ('Country', 'البلد'),
                ].map((c) {
                  return ChoiceChip(
                    label: Text(c.$2),
                    selected: selectedCat == c.$1,
                    onSelected: (_) => setD(() => selectedCat = c.$1),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: textCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'شارك دعاءً أو تأملاً مفيداً...',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: verseCtrl,
                decoration: const InputDecoration(
                  hintText: 'مرجع آية أو ملاحظة (اختياري)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(s.cancel),
            ),
            TextButton(
              onPressed: () async {
                final text = textCtrl.text.trim();
                if (text.isEmpty) return;
                await widget.controller.communityRepo.createPost(
                  authorName: 'أنا',
                  category: selectedCat,
                  text: text,
                  verseRef: verseCtrl.text.trim().isEmpty
                      ? null
                      : verseCtrl.text.trim(),
                );
                if (ctx.mounted) Navigator.pop(ctx);
                _load();
              },
              child: Text(s.save),
            ),
          ],
        ),
      ),
    );
  }

  void _openCommentsSheet(CommunityPost post) async {
    final comments = await widget.controller.communityRepo.getComments(post.id);
    if (!mounted) return;
    final ctrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          20,
          16,
          MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('التعليقات (${comments.length})',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            if (comments.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('لا توجد تعليقات بعد. كن أول من يعلّق.'),
              )
            else
              ...comments.map(
                (c) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(c.authorName),
                  subtitle: Text(c.text),
                ),
              ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: ctrl,
                    decoration: const InputDecoration(hintText: 'اكتب تعليقاً...'),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.actionGreen,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.send),
                  onPressed: () async {
                    final text = ctrl.text.trim();
                    if (text.isEmpty) return;
                    await widget.controller.communityRepo
                        .addComment(post.id, 'أنا', text);
                    if (ctx.mounted) Navigator.pop(ctx);
                    _load();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showRulesDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('قواعد المجتمع والمراجعة'),
        content: const Text(
          '• احرص على الاحترام وحسن الخلق.\n'
          '• يُمنع نشر الفتاوى غير الموثّقة أو المحتوى المسيء.\n'
          '• تمر الصور المرفوعة عبر قائمة مراجعة قبل النشر العلني.\n'
          '• يمكنك الإبلاغ عن أي منشور أو حظر صاحبه فوراً.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('موافق'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);

    final cats = [
      ('All', 'الكل'),
      ('Dua', 'دعاء'),
      ('Quran', 'قرآن'),
      ('Country', 'البلد'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(s.navCommunity),
        actions: [
          IconButton(
            tooltip: 'قواعد المجتمع',
            icon: const Icon(Icons.gavel_outlined),
            onPressed: _showRulesDialog,
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.small(
            heroTag: 'scroll_top',
            onPressed: () => _scrollController.animateTo(
              0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            ),
            child: const Icon(Icons.keyboard_arrow_up),
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            heroTag: 'new_post',
            backgroundColor: AppColors.actionGreen,
            foregroundColor: Colors.white,
            onPressed: () => _openNewPostDialog(s),
            child: const Icon(Icons.add),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: cats.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final c = cats[i];
                final sel = _category == c.$1;
                return ChoiceChip(
                  label: Text(c.$2),
                  selected: sel,
                  onSelected: (_) {
                    _category = c.$1;
                    _load();
                  },
                );
              },
            ),
          ),
          Expanded(
            child: ListView.separated(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 110),
              itemCount: _posts.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, idx) {
                final post = _posts[idx];
                return SakinaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor:
                                AppColors.primaryGreen.withOpacity(0.24),
                            child: Text(post.authorName.characters.first),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(post.authorName,
                                        style: theme.textTheme.labelLarge),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryGreen
                                            .withOpacity(0.18),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        post.badge,
                                        style: const TextStyle(fontSize: 10),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  ArabicTimeFormatter.relativeTimeLabel(
                                    post.createdAt,
                                    lang: widget.controller.settings.lang,
                                  ),
                                  style: theme.textTheme.bodyMedium
                                      ?.copyWith(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuButton<String>(
                            onSelected: (value) async {
                              if (value == 'report') {
                                await widget.controller.communityRepo
                                    .reportPost(post.id, 'محتوى غير مناسب');
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('تم تسجيل البلاغ للمراجعة.'),
                                  ),
                                );
                              } else if (value == 'block') {
                                await widget.controller.communityRepo
                                    .blockAuthor(post.authorName);
                                _load();
                              }
                            },
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'report',
                                child: Text(s.report),
                              ),
                              PopupMenuItem(
                                value: 'block',
                                child: Text(s.block),
                              ),
                            ],
                          ),
                        ],
                      ),
                      if (post.verseRef != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          post.verseRef!,
                          style: const TextStyle(
                            color: AppColors.mintAccent,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Text(post.text, style: theme.textTheme.bodyLarge),
                      if (post.moderationStatus == 'pending_moderation') ...[
                        const SizedBox(height: 8),
                        const Text(
                          'قيد مراجعة الصورة قبل النشر العلني.',
                          style: TextStyle(color: AppColors.gold, fontSize: 12),
                        ),
                      ],
                      const Divider(height: 20),
                      Row(
                        children: [
                          TextButton.icon(
                            onPressed: () async {
                              await widget.controller.communityRepo
                                  .toggleDua(post);
                              _load();
                            },
                            icon: Icon(
                              Icons.volunteer_activism,
                              size: 18,
                              color: post.duaByMe ? AppColors.mintAccent : null,
                            ),
                            label: Text('${s.madeDuaForYou} (${post.duaCount})'),
                          ),
                          IconButton(
                            onPressed: () async {
                              await widget.controller.communityRepo
                                  .toggleLike(post);
                              _load();
                            },
                            icon: Icon(
                              post.likedByMe
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: post.likedByMe ? AppColors.danger : null,
                              size: 20,
                            ),
                          ),
                          Text('${post.likesCount}'),
                          IconButton(
                            onPressed: () => _openCommentsSheet(post),
                            icon: const Icon(Icons.comment_outlined, size: 20),
                          ),
                          Text('${post.commentsCount}'),
                          const Spacer(),
                          const Icon(Icons.visibility_outlined, size: 16),
                          const SizedBox(width: 4),
                          Text('${post.viewsCount}',
                              style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

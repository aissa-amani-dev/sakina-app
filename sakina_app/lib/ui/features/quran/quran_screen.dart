import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic_time_formatter.dart';
import '../../../domain/models/quran_models.dart';
import '../../../l10n/app_strings.dart';
import '../../core/app_controller.dart';
import '../../core/widgets/progress_ring.dart';
import '../../core/widgets/sakina_card.dart';
import 'quran_reader_screen.dart';

/// شاشة قائمة القرآن — مطابقة لتشريح التقرير 5.3 (صفحة 10):
/// - تبويبات: القراءة، التعلم، تقدمي.
/// - بحث بارز في الأعلى.
/// - شريط «الأخيرة» الأفقي.
/// - قائمة السور مع مبدّل العرض (السورة / الجزء / الحزب / الصفحة).
/// - أيقونات الإشارات المرجعية والقراء مع عدد السور المنزّلة.
class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(length: 3, vsync: this);
  String _query = '';
  String _viewMode = 'surah'; // surah, juz, hizb, page
  List<RecentReadItem> _recents = const [];
  List<QuranBookmark> _bookmarks = const [];
  Set<int> _memorizedPages = const {};
  int _todayMinutes = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final recents = await widget.controller.quranRepo.getRecents();
    final bookmarks = await widget.controller.quranRepo.getBookmarks();
    final memPages = await widget.controller.quranRepo.getMemorizedPages();
    final mins = await widget.controller.quranRepo.getTodayReadingMinutes();
    if (!mounted) return;
    setState(() {
      _recents = recents;
      _bookmarks = bookmarks;
      _memorizedPages = memPages;
      _todayMinutes = mins;
    });
  }

  void _openSurah(int surahNumber, {int initialAyah = 1}) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => QuranReaderScreen(
              controller: widget.controller,
              initialSurahNumber: surahNumber,
              initialAyahNumber: initialAyah,
            ),
          ),
        )
        .then((_) => _loadData());
  }

  void _openRecitersSheet() async {
    final selected = widget.controller.settings.selectedReciterId;
    final counts = <String, int>{};
    for (final r in AppConstants.reciters) {
      counts[r['id']!] = await widget.controller.audioService
          .countDownloadedFiles(r['id']!);
    }
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('اختيار القارئ وحالة التنزيل',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            ...AppConstants.reciters.map((r) {
              final id = r['id']!;
              final isSel = id == selected;
              final count = counts[id] ?? 0;
              return ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                leading: CircleAvatar(
                  backgroundColor: AppColors.primaryGreen.withOpacity(0.22),
                  child: const Icon(Icons.headphones, color: AppColors.mintAccent),
                ),
                title: Text(r['nameAr']!),
                subtitle: Text('${r['nameEn']} • $count ملف محلي'),
                trailing: isSel
                    ? const Icon(Icons.check_circle, color: AppColors.mintAccent)
                    : null,
                onTap: () async {
                  await widget.controller.updateSettings(
                    widget.controller.settings.copyWith(selectedReciterId: id),
                    reschedule: false,
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  void _openBookmarksSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('الإشارات المرجعية', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            if (_bookmarks.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: Text('لا توجد إشارات مرجعية بعد.')),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _bookmarks.length,
                  itemBuilder: (_, i) {
                    final b = _bookmarks[i];
                    final surah = widget.controller.surahs.cast<SurahMeta?>().firstWhere(
                          (s) => s?.number == b.surah,
                          orElse: () => null,
                        );
                    return ListTile(
                      leading: const Icon(Icons.bookmark, color: AppColors.mintAccent),
                      title: Text('${surah?.nameAr ?? 'سورة ${b.surah}'} — آية ${b.ayah}'),
                      subtitle: Text(
                        ArabicTimeFormatter.relativeTimeLabel(
                          b.createdAt,
                          lang: widget.controller.settings.lang,
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(ctx);
                        _openSurah(b.surah, initialAyah: b.ayah);
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppStrings.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            children: [
              Expanded(child: Text(s.navQuran, style: theme.textTheme.headlineMedium)),
              IconButton(
                onPressed: _openBookmarksSheet,
                tooltip: s.bookmarks,
                icon: const Icon(Icons.bookmark_outline),
              ),
              IconButton(
                onPressed: _openRecitersSheet,
                tooltip: 'القراء',
                icon: const Icon(Icons.headphones),
              ),
            ],
          ),
        ),
        TabBar(
          controller: _tabController,
          indicatorColor: AppColors.mintAccent,
          labelColor: theme.colorScheme.onSurface,
          tabs: [
            Tab(text: s.readTab),
            Tab(text: s.learnTab),
            Tab(text: s.progressTab),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildReadTab(theme, s),
              _buildLearnTab(theme, s),
              _buildProgressTab(theme, s),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReadTab(ThemeData theme, AppStrings s) {
    final allSurahs = widget.controller.surahs;
    final filtered = allSurahs.where((surah) {
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return surah.nameAr.contains(q) ||
          surah.nameEn.toLowerCase().contains(q) ||
          surah.meaningEn.toLowerCase().contains(q) ||
          surah.number.toString() == q;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        // بحث بارز في الأعلى (تحسين التقرير ص10)
        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(
            hintText: s.searchQuran,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() => _query = ''),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 16),

        // شريط الأخيرة الأفقي
        if (_recents.isNotEmpty) ...[
          Text(s.recents, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          SizedBox(
            height: 98,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _recents.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final rec = _recents[index];
                final surah = allSurahs.cast<SurahMeta?>().firstWhere(
                      (x) => x?.number == rec.surah,
                      orElse: () => null,
                    );
                return SizedBox(
                  width: 128,
                  child: SakinaCard(
                    padding: const EdgeInsets.all(10),
                    onTap: () => _openSurah(rec.surah, initialAyah: rec.ayah),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          surah?.nameAr ?? 'سورة ${rec.surah}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          'آية ${rec.ayah}',
                          style: const TextStyle(
                            color: AppColors.mintAccent,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          ArabicTimeFormatter.relativeTimeLabel(
                            rec.readAt,
                            lang: widget.controller.settings.lang,
                          ),
                          style: theme.textTheme.bodyMedium?.copyWith(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
        ],

        // رأس القائمة + مبدّل العرض (سورة / جزء / حزب / صفحة)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(s.surahList, style: theme.textTheme.titleMedium),
            DropdownButton<String>(
              value: _viewMode,
              underline: const SizedBox.shrink(),
              items: [
                DropdownMenuItem(value: 'surah', child: Text('عرض: ${s.viewSurah}')),
                DropdownMenuItem(value: 'juz', child: Text('عرض: ${s.viewJuz}')),
                DropdownMenuItem(value: 'hizb', child: Text('عرض: ${s.viewHizb}')),
                DropdownMenuItem(value: 'page', child: Text('عرض: ${s.viewPage}')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _viewMode = v);
              },
            ),
          ],
        ),
        const SizedBox(height: 8),

        ...filtered.map((surah) {
          final metaSubtitle = switch (_viewMode) {
            'juz' => 'الجزء ${surah.startJuz} • ${surah.ayahCount} آية',
            'hizb' => 'الحزب ${surah.startHizb} • ${surah.ayahCount} آية',
            'page' => 'الصفحة ${surah.startPage} • ${surah.ayahCount} آية',
            _ => '${surah.nameEn} • ${surah.meaningEn} (${surah.ayahCount})',
          };
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SakinaCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              onTap: () => _openSurah(surah.number),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${surah.number}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.mintAccent,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(surah.nameAr, style: theme.textTheme.titleMedium),
                        Text(
                          metaSubtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'استماع',
                    icon: const Icon(Icons.play_circle_outline,
                        color: AppColors.mintAccent),
                    onPressed: () => widget.controller.playAyah(surah.number, 1),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildLearnTab(ThemeData theme, AppStrings s) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        SakinaCard(
          child: Row(
            children: [
              ProgressRing(
                current: _memorizedPages.length,
                total: 604,
                label: 'صفحة',
                size: 86,
                strokeWidth: 8,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('تتبع الحفظ صفحة بصفحة',
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'اضغط على رقم أي صفحة من المصحف (1–604) لتعليمها كمحفوظة.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text('مفتاح ألوان التجويد', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        SakinaCard(
          child: Column(
            children: const [
              _TajweedRow(color: AppColors.tajweedGhunnah, title: 'الغنة', desc: 'النون والميم المشددتان'),
              Divider(),
              _TajweedRow(color: AppColors.tajweedIkhfa, title: 'الإخفاء', desc: 'النطق بحالة بين الإظهار والإدغام'),
              Divider(),
              _TajweedRow(color: AppColors.tajweedQalqalah, title: 'القلقلة', desc: 'حروف (ق ط ب ج د) الساكنة'),
              Divider(),
              _TajweedRow(color: AppColors.tajweedMadd, title: 'المدود', desc: 'المد اللازم والمتصل والمنفصل'),
              Divider(),
              _TajweedRow(color: AppColors.tajweedIdgham, title: 'الإدغام', desc: 'حروف (يرملون)'),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text('صفحات المصحف (أول 60 صفحة — اضغط للحفظ)',
            style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(60, (idx) {
            final page = idx + 1;
            final saved = _memorizedPages.contains(page);
            return InkWell(
              onTap: () async {
                await widget.controller.quranRepo.toggleMemorizedPage(page);
                _loadData();
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 48,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: saved
                      ? AppColors.actionGreen
                      : theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: saved
                        ? AppColors.mintAccent
                        : theme.dividerTheme.color ?? AppColors.darkCardBorder,
                  ),
                ),
                child: Text(
                  '$page',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: saved ? Colors.white : theme.colorScheme.onSurface,
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildProgressTab(ThemeData theme, AppStrings s) {
    final goal = widget.controller.settings.dailyReadingGoalMinutes;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        SakinaCard(
          child: Row(
            children: [
              ProgressRing(
                current: _todayMinutes,
                total: goal,
                label: 'دقيقة',
                size: 98,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.dailyReadingGoal, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text('سجّلت اليوم $_todayMinutes من أصل $goal دقائق.',
                        style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await widget.controller.quranRepo
                            .addReadingMinutes(5, 1, 1);
                        _loadData();
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('تسجيل +5 دقائق قراءة'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SakinaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ملخصك القرآني', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatPill(label: 'الإشارات', value: '${_bookmarks.length}'),
                  _StatPill(label: 'الصفحات المحفوظة', value: '${_memorizedPages.length}'),
                  _StatPill(label: 'المواضع الأخيرة', value: '${_recents.length}'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TajweedRow extends StatelessWidget {
  const _TajweedRow({
    required this.color,
    required this.title,
    required this.desc,
  });

  final Color color;
  final String title;
  final String desc;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(desc, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.mintAccent,
          ),
        ),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}

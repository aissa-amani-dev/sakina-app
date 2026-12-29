import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/models/quran_models.dart';
import '../../../l10n/app_strings.dart';
import '../../core/app_controller.dart';
import '../../core/widgets/sakina_card.dart';

/// شاشة القراءة — مطابقة لتشريح التقرير 5.4 و5.5 (صفحة 11 و12):
/// - قائمة منسدلة للسور + هدف القراءة اليومي.
/// - مبدّل 3 سمات (عصري / ورق / داكن) مع معاينة حيّة للبسملة.
/// - زر واحد لإظهار/إخفاء النطق اللاتيني والترجمة.
/// - مبدّل الرواية (حفص / ورش للمستخدم المغاربي).
/// - عمود جانبي لفهرس السور على الأجهزة اللوحية (تخطيط عريض).
/// - يحمّل النص الموثّق من assets/quran/quran_tanzil.json ولا يولّد آيات أبداً.
class QuranReaderScreen extends StatefulWidget {
  const QuranReaderScreen({
    super.key,
    required this.controller,
    required this.initialSurahNumber,
    this.initialAyahNumber = 1,
  });

  final AppController controller;
  final int initialSurahNumber;
  final int initialAyahNumber;

  @override
  State<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends State<QuranReaderScreen> {
  late int _surahNumber = widget.initialSurahNumber;
  bool _showTranslationAndTranslit = true;
  bool _loading = true;
  List<AyahItem> _ayahs = const [];
  Set<String> _bookmarkedKeys = const {};
  int _todayMinutes = 0;

  @override
  void initState() {
    super.initState();
    _loadSurah();
  }

  Future<void> _loadSurah() async {
    setState(() => _loading = true);
    final riwaya = widget.controller.settings.selectedRiwaya;
    final ayahs = await widget.controller.quranRepo
        .getAyahs(_surahNumber, riwaya: riwaya);
    final bms = await widget.controller.quranRepo.getBookmarks();
    final mins = await widget.controller.quranRepo.getTodayReadingMinutes();
    await widget.controller.quranRepo
        .recordReadPosition(_surahNumber, widget.initialAyahNumber);
    if (!mounted) return;
    setState(() {
      _ayahs = ayahs;
      _bookmarkedKeys = bms.map((b) => '${b.surah}:${b.ayah}').toSet();
      _todayMinutes = mins;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final settings = widget.controller.settings;
    final readerTheme = AppTheme.fromMode(settings.themeMode);
    final currentSurah = widget.controller.surahs.cast<SurahMeta?>().firstWhere(
          (x) => x?.number == _surahNumber,
          orElse: () => null,
        );

    return Theme(
      data: readerTheme,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isTablet = constraints.maxWidth >= 720;
          return Scaffold(
            appBar: AppBar(
              title: DropdownButton<int>(
                value: _surahNumber,
                underline: const SizedBox.shrink(),
                dropdownColor: readerTheme.colorScheme.surface,
                items: widget.controller.surahs
                    .map((su) => DropdownMenuItem(
                          value: su.number,
                          child: Text('${su.number}. ${su.nameAr}'),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    _surahNumber = v;
                    _loadSurah();
                  }
                },
              ),
              actions: [
                IconButton(
                  tooltip: s.toggleTranslation,
                  icon: Icon(
                    _showTranslationAndTranslit
                        ? Icons.translate
                        : Icons.text_fields,
                  ),
                  onPressed: () => setState(() =>
                      _showTranslationAndTranslit = !_showTranslationAndTranslit),
                ),
                IconButton(
                  tooltip: s.tajweedGuide,
                  icon: const Icon(Icons.palette_outlined),
                  onPressed: () => _showThemeSheet(context, s),
                ),
              ],
            ),
            body: Row(
              children: [
                if (isTablet)
                  SizedBox(
                    width: 240,
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(
                          right: BorderSide(
                            color: readerTheme.dividerTheme.color ??
                                Colors.grey.withOpacity(0.2),
                          ),
                        ),
                      ),
                      child: ListView.builder(
                        itemCount: widget.controller.surahs.length,
                        itemBuilder: (_, idx) {
                          final su = widget.controller.surahs[idx];
                          final active = su.number == _surahNumber;
                          return ListTile(
                            selected: active,
                            title: Text('${su.number}. ${su.nameAr}'),
                            subtitle: Text('${su.ayahCount} آية'),
                            onTap: () {
                              _surahNumber = su.number;
                              _loadSurah();
                            },
                          );
                        },
                      ),
                    ),
                  ),
                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                          children: [
                            // شريط هدف القراءة والرواية
                            SakinaCard(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${s.dailyReadingGoal}: $_todayMinutes/${settings.dailyReadingGoalMinutes} دقيقة',
                                      style: readerTheme.textTheme.labelLarge,
                                    ),
                                  ),
                                  ChoiceChip(
                                    label: const Text('حفص'),
                                    selected: settings.selectedRiwaya == 'hafs',
                                    onSelected: (_) async {
                                      await widget.controller.updateSettings(
                                        settings.copyWith(selectedRiwaya: 'hafs'),
                                        reschedule: false,
                                      );
                                      _loadSurah();
                                    },
                                  ),
                                  const SizedBox(width: 6),
                                  ChoiceChip(
                                    label: const Text('ورش'),
                                    selected: settings.selectedRiwaya == 'warsh',
                                    onSelected: (_) async {
                                      await widget.controller.updateSettings(
                                        settings.copyWith(selectedRiwaya: 'warsh'),
                                        reschedule: false,
                                      );
                                      _loadSurah();
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),

                            // إطار زخرفي لاسم السورة
                            if (currentSurah != null)
                              SakinaCard(
                                backgroundColor: AppColors.primaryGreen
                                    .withOpacity(0.14),
                                child: Column(
                                  children: [
                                    Text(
                                      'سورة ${currentSurah.nameAr}',
                                      style: readerTheme.textTheme.headlineMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${currentSurah.nameEn} • ${currentSurah.meaningEn} • ${currentSurah.ayahCount} آية • ${currentSurah.revelation == 'Meccan' ? 'مكية' : 'مدنية'}',
                                      style: readerTheme.textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                            const SizedBox(height: 16),

                            if (_ayahs.isEmpty)
                              _buildMissingTanzilNotice(readerTheme, currentSurah)
                            else
                              ..._ayahs.map((ayah) =>
                                  _buildAyahCard(readerTheme, ayah)),
                          ],
                        ),
                ),
              ],
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () async {
                await widget.controller.quranRepo
                    .addReadingMinutes(1, _surahNumber, widget.initialAyahNumber);
                _loadSurah();
              },
              backgroundColor: AppColors.actionGreen,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.timer_outlined),
              label: const Text('+1 د قراءة'),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAyahCard(ThemeData theme, AyahItem ayah) {
    final key = '${ayah.surahNumber}:${ayah.ayahNumber}';
    final isBookmarked = _bookmarkedKeys.contains(key);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SakinaCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${ayah.surahNumber}:${ayah.ayahNumber}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'استماع',
                  icon: const Icon(Icons.play_arrow),
                  onPressed: () => widget.controller
                      .playAyah(ayah.surahNumber, ayah.ayahNumber),
                ),
                IconButton(
                  tooltip: 'إشارة مرجعية',
                  icon: Icon(
                    isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                    color: isBookmarked ? AppColors.actionGreen : null,
                  ),
                  onPressed: () async {
                    await widget.controller.quranRepo
                        .toggleBookmark(ayah.surahNumber, ayah.ayahNumber);
                    _loadSurah();
                  },
                ),
                IconButton(
                  tooltip: 'مشاركة',
                  icon: const Icon(Icons.share_outlined),
                  onPressed: () => Share.share(
                    '${ayah.text}\n[سورة ${ayah.surahNumber}: ${ayah.ayahNumber}]',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              ayah.text,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontSize: 28,
                height: 2.0,
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (_showTranslationAndTranslit && ayah.transliteration != null) ...[
              const SizedBox(height: 10),
              Text(
                ayah.transliteration!,
                textDirection: TextDirection.ltr,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            if (_showTranslationAndTranslit && ayah.translation != null) ...[
              const SizedBox(height: 6),
              Text(
                ayah.translation!,
                textDirection: TextDirection.ltr,
                style: theme.textTheme.bodyLarge,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMissingTanzilNotice(ThemeData theme, SurahMeta? surah) {
    return SakinaCard(
      borderColor: AppColors.gold,
      backgroundColor: AppColors.gold.withOpacity(0.1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.verified_outlined, color: AppColors.gold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'ملف نص القرآن الموثّق (Tanzil) غير مضاف بعد',
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'التزاماً بالتقرير (صفحة 20 و21): لا يتم توليد أو تعديل أي نص قرآني تلقائياً داخل الكود حفاظاً على سلامة النص الشريف.\n\n'
            'لإظهار الآيات كاملة دون إنترنت:\n'
            '1. شغّل السكربت: python scripts/fetch_tanzil.py\n'
            '2. أو ضع ملف Tanzil الموثّق في المسار:\n'
            '   assets/quran/quran_tanzil.json\n'
            '3. لرواية ورش المغاربية أضف:\n'
            '   assets/quran/quran_warsh.json',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () => widget.controller.playAyah(_surahNumber, 1),
            icon: const Icon(Icons.play_arrow),
            label: Text(
              'تشغيل تلاوة ${surah?.nameAr ?? ''} (آية 1)',
            ),
          ),
        ],
      ),
    );
  }

  void _showThemeSheet(BuildContext context, AppStrings s) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final current = widget.controller.settings.themeMode;
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.themes, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 14),
              Row(
                children: [
                  _ThemePreviewTile(
                    label: s.themeModern,
                    bg: AppColors.lightBackground,
                    fg: AppColors.lightTextPrimary,
                    selected: current == AppThemeModeOption.light,
                    onTap: () => _changeTheme(ctx, AppThemeModeOption.light),
                  ),
                  const SizedBox(width: 10),
                  _ThemePreviewTile(
                    label: s.themePaper,
                    bg: AppColors.paperBackground,
                    fg: AppColors.paperTextPrimary,
                    selected: current == AppThemeModeOption.paper,
                    onTap: () => _changeTheme(ctx, AppThemeModeOption.paper),
                  ),
                  const SizedBox(width: 10),
                  _ThemePreviewTile(
                    label: s.themeDark,
                    bg: AppColors.darkBackground,
                    fg: AppColors.darkTextPrimary,
                    selected: current == AppThemeModeOption.dark,
                    onTap: () => _changeTheme(ctx, AppThemeModeOption.dark),
                  ),
                ],
              ),
              const SizedBox(height: 14),
            ],
          ),
        );
      },
    );
  }

  Future<void> _changeTheme(BuildContext ctx, AppThemeModeOption mode) async {
    await widget.controller.updateSettings(
      widget.controller.settings.copyWith(themeMode: mode),
      reschedule: false,
    );
    if (ctx.mounted) Navigator.pop(ctx);
    setState(() {});
  }
}

class _ThemePreviewTile extends StatelessWidget {
  const _ThemePreviewTile({
    required this.label,
    required this.bg,
    required this.fg,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color bg;
  final Color fg;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.actionGreen : Colors.grey.shade400,
              width: selected ? 2.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Text(
                'بِسْمِ اللَّهِ',
                style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 16),
              ),
              const SizedBox(height: 4),
              Text(label, style: TextStyle(color: fg, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

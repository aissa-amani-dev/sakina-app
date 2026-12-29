import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic_time_formatter.dart';
import '../../../core/utils/hijri_converter.dart';
import '../../../domain/models/prayer_models.dart';
import '../../../l10n/app_strings.dart';
import '../../core/app_controller.dart';
import '../../core/widgets/progress_ring.dart';
import '../../core/widgets/sakina_card.dart';
import '../adhkar/adhkar_screen.dart';
import '../qibla/qibla_screen.dart';
import '../tasbih/tasbih_screen.dart';
import '../tools/calendar_screen.dart';
import '../tools/hajj_umrah_screen.dart';
import '../tools/zakat_screen.dart';
import '../tracking/tracking_screen.dart';

/// شاشة «اليوم» — ملخص يومي: الصلاة القادمة، حلقة اليوم، هدف القراءة، واختصارات سريعة (صفحة 17).
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  int _prayedCount = 0;
  int _streakDays = 0;
  int _readingMinutes = 0;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    final log = await widget.controller.prayerRepo.getPrayerLog(DateTime.now());
    final streak = await widget.controller.prayerRepo.getCurrentStreakDays();
    final mins = await widget.controller.quranRepo.getTodayReadingMinutes();
    if (!mounted) return;
    setState(() {
      _prayedCount = log.values.where((v) => v).length;
      _streakDays = streak;
      _readingMinutes = mins;
    });
  }

  String _prayerName(PrayerId id, AppStrings s) {
    switch (id) {
      case PrayerId.fajr:
        return s.fajr;
      case PrayerId.sunrise:
        return s.sunrise;
      case PrayerId.dhuhr:
        return s.dhuhr;
      case PrayerId.asr:
        return s.asr;
      case PrayerId.maghrib:
        return s.maghrib;
      case PrayerId.isha:
        return s.isha;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppStrings.of(context);
    final settings = widget.controller.settings;
    final now = DateTime.now();
    final times = widget.controller.prayerRepo.getTimesForDate(now, settings);
    final nextPrayer = times.nextPrayer(now);
    final nextTime = times.nextPrayerTime(now);
    final remaining = nextTime.difference(now);
    final hijri = HijriConverter.fromGregorian(now, dayOffset: settings.hijriDayOffset);

    final shortcuts = [
      (s.qibla, Icons.explore, () => _push(QiblaScreen(controller: widget.controller))),
      (s.tasbih, Icons.grain, () => _push(TasbihScreen(controller: widget.controller))),
      (s.adhkar, Icons.menu_book_outlined, () => _push(AdhkarScreen(controller: widget.controller))),
      (s.tracking, Icons.insights_outlined, () => _push(TrackingScreen(controller: widget.controller))),
      (s.calendar, Icons.calendar_month_outlined, () => _push(CalendarScreen(controller: widget.controller))),
      (s.zakat, Icons.volunteer_activism_outlined, () => _push(const ZakatScreen())),
      (s.hajjUmrah, Icons.map_outlined, () => _push(const HajjUmrahScreen())),
      (s.navPrayers, Icons.access_time, () => widget.controller.setTab(1)),
    ];

    return RefreshIndicator(
      onRefresh: _loadSummary,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${s.appName} — ${settings.cityName}',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${ArabicTimeFormatter.formatGregorianDate(now, lang: settings.lang)}  •  ${hijri.format(lang: settings.lang)}',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.actionGreen.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.local_fire_department,
                        size: 16, color: AppColors.gold),
                    const SizedBox(width: 4),
                    Text(
                      '$_streakDays',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // بطاقة الصلاة القادمة وحلقة الصلوات اليوم
          Row(
            children: [
              Expanded(
                flex: 3,
                child: SakinaCard(
                  onTap: () => widget.controller.setTab(1),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primaryGreen.withOpacity(0.22),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'الصلاة القادمة: ${_prayerName(nextPrayer, s)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.mintAccent,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        ArabicTimeFormatter.formatTime(
                          nextTime,
                          use24Hour: settings.use24Hour,
                          lang: settings.lang,
                        ),
                        style: theme.textTheme.headlineMedium?.copyWith(fontSize: 32),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        ArabicTimeFormatter.formatCountdown(
                          remaining,
                          lang: settings.lang,
                        ),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.mintAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: SakinaCard(
                  onTap: () => widget.controller.setTab(1),
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                  child: Center(
                    child: ProgressRing(
                      current: _prayedCount,
                      total: 5,
                      label: s.prayedLabel,
                      size: 102,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // بطاقة هدف القراءة اليومي
          SakinaCard(
            onTap: () => widget.controller.setTab(2),
            child: Row(
              children: [
                ProgressRing(
                  current: _readingMinutes,
                  total: settings.dailyReadingGoalMinutes,
                  label: 'دقيقة',
                  size: 68,
                  strokeWidth: 7,
                  showCheckBadge: false,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.dailyReadingGoal, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        'واصل تلاوتك اليومية بهدوء — ${_readingMinutes}/${settings.dailyReadingGoalMinutes} دقائق.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // اختصارات سريعة
          Text('الوصول السريع', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.88,
            ),
            itemCount: shortcuts.length,
            itemBuilder: (context, index) {
              final item = shortcuts[index];
              return SakinaCard(
                onTap: item.$3,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(item.$2, color: AppColors.mintAccent, size: 26),
                    const SizedBox(height: 6),
                    Text(
                      item.$1,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 11.5,
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          // شارة الخصوصية أولاً (صفحة 19 من التقرير)
          SakinaCard(
            backgroundColor: AppColors.actionGreen.withOpacity(0.1),
            borderColor: AppColors.primaryGreen.withOpacity(0.5),
            child: Row(
              children: [
                const Icon(Icons.verified_user_outlined, color: AppColors.mintAccent),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.privacyFirst, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(s.privacyDesc, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _push(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page)).then((_) {
      _loadSummary();
    });
  }
}

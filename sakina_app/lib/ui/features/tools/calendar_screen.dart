import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic_time_formatter.dart';
import '../../../core/utils/hijri_converter.dart';
import '../../../l10n/app_strings.dart';
import '../../core/app_controller.dart';
import '../../core/widgets/sakina_card.dart';

/// التقويم الهجري والمناسبات وأوقات السحور والإفطار (صفحة 5 من التقرير).
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selected = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final settings = widget.controller.settings;
    final hijri = HijriConverter.fromGregorian(
      _selected,
      dayOffset: settings.hijriDayOffset,
    );
    final times = widget.controller.prayerRepo.getTimesForDate(_selected, settings);

    return Scaffold(
      appBar: AppBar(title: Text(s.calendar)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          SakinaCard(
            child: Column(
              children: [
                Text(hijri.format(lang: settings.lang),
                    style: theme.textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  ArabicTimeFormatter.formatGregorianDate(_selected,
                      lang: settings.lang),
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () => setState(() =>
                          _selected = _selected.subtract(const Duration(days: 1))),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _selected = DateTime.now()),
                      child: const Text('اليوم'),
                    ),
                    IconButton(
                      onPressed: () => setState(
                          () => _selected = _selected.add(const Duration(days: 1))),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Text('السحور / الإمساك'),
                        const SizedBox(height: 4),
                        Text(
                          ArabicTimeFormatter.formatTime(
                            times.fajr,
                            use24Hour: settings.use24Hour,
                            lang: settings.lang,
                          ),
                          style: theme.textTheme.titleLarge
                              ?.copyWith(color: AppColors.mintAccent),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        const Text('الإفطار / المغرب'),
                        const SizedBox(height: 4),
                        Text(
                          ArabicTimeFormatter.formatTime(
                            times.maghrib,
                            use24Hour: settings.use24Hour,
                            lang: settings.lang,
                          ),
                          style: theme.textTheme.titleLarge
                              ?.copyWith(color: AppColors.gold),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SakinaCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('تعديل رؤية الهلال (± أيام)'),
                Row(
                  children: [
                    IconButton(
                      onPressed: settings.hijriDayOffset <= -2
                          ? null
                          : () => widget.controller.updateSettings(
                                settings.copyWith(
                                  hijriDayOffset: settings.hijriDayOffset - 1,
                                ),
                                reschedule: false,
                              ),
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text('${settings.hijriDayOffset}'),
                    IconButton(
                      onPressed: settings.hijriDayOffset >= 2
                          ? null
                          : () => widget.controller.updateSettings(
                                settings.copyWith(
                                  hijriDayOffset: settings.hijriDayOffset + 1,
                                ),
                                reschedule: false,
                              ),
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('المناسبات الإسلامية', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          ...HijriConverter.occasions.map((occ) {
            final monthName = HijriDate.monthsAr[(occ['month'] as int) - 1];
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SakinaCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primaryGreen.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${occ['day']} $monthName',
                        style: const TextStyle(
                          color: AppColors.mintAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        occ['titleAr'] as String,
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

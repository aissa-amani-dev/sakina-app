import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import '../../core/app_controller.dart';
import '../../core/widgets/sakina_card.dart';
import '../adhkar/adhkar_screen.dart';
import '../qibla/qibla_screen.dart';
import '../settings/settings_screen.dart';
import '../tasbih/tasbih_screen.dart';
import '../tools/calendar_screen.dart';
import '../tools/hajj_umrah_screen.dart';
import '../tools/mosques_finder_screen.dart';
import '../tools/zakat_screen.dart';
import '../tracking/tracking_screen.dart';

/// شاشة «المزيد» — تجمع كل الأدوات الإضافية المذكورة في التقرير.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);

    final items = [
      (s.qibla, 'بوصلة القبلة بخمسة أشكال وخريطة', Icons.explore,
          () => QiblaScreen(controller: controller)),
      (s.tasbih, 'مسبحة رقمية بحبات متحركة واهتزاز', Icons.grain,
          () => TasbihScreen(controller: controller)),
      (s.adhkar, 'أذكار الصباح والمساء والسفر والمناسبات', Icons.menu_book_outlined,
          () => AdhkarScreen(controller: controller)),
      (s.tracking, 'الإحصاءات، السلسلة، الصيام، ويوميات المزاج', Icons.insights_outlined,
          () => TrackingScreen(controller: controller)),
      (s.calendar, 'التاريخ الهجري، المناسبات، السحور والإفطار', Icons.calendar_month_outlined,
          () => CalendarScreen(controller: controller)),
      (s.zakat, 'حساب الزكاة المستحقة حسب النصاب', Icons.volunteer_activism_outlined,
          () => const ZakatScreen()),
      (s.hajjUmrah, 'خطوات العمرة والحج التفاعلية', Icons.map_outlined,
          () => const HajjUmrahScreen()),
      (s.mosquesHalal, 'بحث خاص عبر OpenStreetMap', Icons.mosque_outlined,
          () => MosquesFinderScreen(controller: controller)),
      (s.settings, 'اللغة، السمة، طريقة الحساب، والخصوصية', Icons.settings_outlined,
          () => SettingsScreen(controller: controller)),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        Text(s.navMore, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 12),
        ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SakinaCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => item.$4()),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.primaryGreen.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(item.$3, color: AppColors.mintAccent),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.$1, style: theme.textTheme.titleMedium),
                          Text(item.$2, style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            )),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import 'core/app_controller.dart';
import 'core/widgets/mini_audio_player.dart';
import 'features/community/community_screen.dart';
import 'features/more/more_screen.dart';
import 'features/prayers/prayers_screen.dart';
import 'features/quran/quran_screen.dart';
import 'features/today/today_screen.dart';

/// الهيكل المتجاوب للتطبيق (شريط سفلي على الهواتف + NavigationRail على الأجهزة اللوحية — ص12 وص14).
class ResponsiveShell extends StatelessWidget {
  const ResponsiveShell({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final screens = [
      TodayScreen(controller: controller),
      PrayersScreen(controller: controller),
      QuranScreen(controller: controller),
      CommunityScreen(controller: controller),
      MoreScreen(controller: controller),
    ];

    final destinations = [
      NavigationDestination(
        icon: const Icon(Icons.wb_sunny_outlined),
        selectedIcon: const Icon(Icons.wb_sunny),
        label: s.navToday,
      ),
      NavigationDestination(
        icon: const Icon(Icons.access_time_outlined),
        selectedIcon: const Icon(Icons.access_time_filled),
        label: s.navPrayers,
      ),
      NavigationDestination(
        icon: const Icon(Icons.menu_book_outlined),
        selectedIcon: const Icon(Icons.menu_book),
        label: s.navQuran,
      ),
      NavigationDestination(
        icon: const Icon(Icons.groups_outlined),
        selectedIcon: const Icon(Icons.groups),
        label: s.navCommunity,
      ),
      NavigationDestination(
        icon: const Icon(Icons.grid_view_outlined),
        selectedIcon: const Icon(Icons.grid_view_rounded),
        label: s.navMore,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= 720;
        final currentIndex = controller.selectedTabIndex;

        final bodyStack = Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: IndexedStack(
                  index: currentIndex,
                  children: screens,
                ),
              ),
            ),
            if (controller.showMiniPlayer)
              MiniAudioPlayer(
                audioService: controller.audioService,
                surahs: controller.surahs,
                onClose: controller.hideMiniPlayer,
              ),
          ],
        );

        if (isTablet) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: currentIndex,
                  onDestinationSelected: controller.setTab,
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    NavigationRailDestination(
                      icon: const Icon(Icons.wb_sunny_outlined),
                      label: Text(s.navToday),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.access_time_outlined),
                      label: Text(s.navPrayers),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.menu_book_outlined),
                      label: Text(s.navQuran),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.groups_outlined),
                      label: Text(s.navCommunity),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.grid_view_outlined),
                      label: Text(s.navMore),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: bodyStack),
              ],
            ),
          );
        }

        return Scaffold(
          body: bodyStack,
          bottomNavigationBar: NavigationBar(
            selectedIndex: currentIndex,
            onDestinationSelected: controller.setTab,
            destinations: destinations,
          ),
        );
      },
    );
  }
}

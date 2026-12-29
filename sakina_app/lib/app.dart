import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme/app_theme.dart';
import 'ui/core/app_controller.dart';
import 'ui/features/onboarding/onboarding_screen.dart';
import 'ui/responsive_shell.dart';

class SakinaApp extends StatelessWidget {
  const SakinaApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final settings = controller.settings;
        return MaterialApp(
          title: 'سكينة',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.fromMode(settings.themeMode),
          locale: Locale(settings.lang),
          supportedLocales: const [
            Locale('ar'),
            Locale('fr'),
            Locale('en'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: !controller.isReady
              ? const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                )
              : (!settings.onboardingDone
                  ? OnboardingScreen(controller: controller)
                  : ResponsiveShell(controller: controller)),
        );
      },
    );
  }
}

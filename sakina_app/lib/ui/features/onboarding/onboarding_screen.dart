import 'package:flutter/material.dart';
import '../../../core/constants/cities_catalog.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/models/app_settings.dart';
import '../../core/app_controller.dart';
import '../../core/widgets/sakina_card.dart';

/// شاشة التشغيل الأول (صفحة 17 من التقرير):
/// لغة ← شرح الموقع مع بديل مدينة يدوية ← طريقة الحساب تلقائياً ← تجربة الأذان.
/// لا تسجيل حساب ولا عرض اشتراك قبل رؤية أول مواقيت.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _step = 0;

  String _lang = 'ar';
  CityEntry _selectedCity = CitiesCatalog.all.first;
  String? _locationFeedback;
  bool _locating = false;

  Future<void> _tryGpsLocation() async {
    setState(() {
      _locating = true;
      _locationFeedback = null;
    });
    final res = await widget.controller.locationService.getCurrentPosition();
    if (!mounted) return;
    setState(() {
      _locating = false;
      if (res.isSuccess) {
        _selectedCity = CityEntry(
          nameAr: 'موقعي الحالي (محلياً)',
          nameEn: 'My Location (On-device)',
          countryAr: '',
          countryCode: '',
          latitude: res.latitude!,
          longitude: res.longitude!,
          recommendedMethodId: 'algeria',
        );
        _locationFeedback = 'تم تحديد الموقع محلياً على جهازك دون إرساله لأي خادم.';
      } else {
        _locationFeedback = res.errorMessage;
      }
    });
  }

  Future<void> _finish() async {
    final settings = AppSettings(
      lang: _lang,
      cityName: _lang == 'ar' ? _selectedCity.nameAr : _selectedCity.nameEn,
      latitude: _selectedCity.latitude,
      longitude: _selectedCity.longitude,
      methodId: _selectedCity.recommendedMethodId,
      onboardingDone: true,
    );
    await widget.controller.completeOnboarding(settings);
  }

  void _nextStep() {
    if (_step < 2) {
      setState(() => _step++);
      _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: List.generate(3, (i) {
                      final active = i == _step;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 6,
                        width: active ? 28 : 10,
                        decoration: BoxDecoration(
                          color: active
                              ? AppColors.mintAccent
                              : AppColors.darkCardBorder,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      );
                    }),
                  ),
                  TextButton(
                    onPressed: _finish,
                    child: const Text('تخطي'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildLanguageStep(theme),
                    _buildLocationStep(theme),
                    _buildNotificationStep(theme),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _nextStep,
                child: Text(_step < 2 ? 'التالي' : 'ابدأ الآن'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageStep(ThemeData theme) {
    final langs = [
      ('ar', 'العربية', 'الواجهة الافتراضية من اليمين إلى اليسار'),
      ('fr', 'Français', 'Interface en français (LTR)'),
      ('en', 'English', 'English interface (LTR)'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Center(
          child: Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: AppColors.primaryGreen.withOpacity(0.18),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.mintAccent.withOpacity(0.4)),
            ),
            child: const Icon(Icons.mosque, size: 42, color: AppColors.mintAccent),
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: Text('مرحباً بك في سكينة', style: theme.textTheme.headlineMedium),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            'مواقيت الصلاة، القرآن الكريم، القبلة والأذكار — دون إعلانات وخصوصيتك أولاً.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
        ),
        const SizedBox(height: 28),
        Text('اختر لغة التطبيق', style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        ...langs.map((item) {
          final selected = _lang == item.$1;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SakinaCard(
              borderColor: selected ? AppColors.mintAccent : null,
              onTap: () => setState(() => _lang = item.$1),
              child: Row(
                children: [
                  Icon(
                    selected ? Icons.radio_button_checked : Icons.radio_button_off,
                    color: selected ? AppColors.mintAccent : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.$2, style: theme.textTheme.titleMedium),
                        Text(item.$3, style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildLocationStep(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('الموقع وطريقة الحساب', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        SakinaCard(
          backgroundColor: AppColors.actionGreen.withOpacity(0.12),
          borderColor: AppColors.primaryGreen,
          child: Row(
            children: [
              const Icon(Icons.shield_outlined, color: AppColors.mintAccent),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'نستخدم الموقع فقط لحساب المواقيت والقبلة داخل هاتفك. لا يُرسَل موقعك إلى أي خادم خارجي.',
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: _locating ? null : _tryGpsLocation,
          icon: _locating
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.my_location),
          label: const Text('تحديد الموقع تلقائياً (محلياً)'),
        ),
        if (_locationFeedback != null) ...[
          const SizedBox(height: 8),
          Text(_locationFeedback!, style: theme.textTheme.bodyMedium),
        ],
        const SizedBox(height: 16),
        Text('أو اختر المدينة يدوياً', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.separated(
            itemCount: CitiesCatalog.all.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final city = CitiesCatalog.all[index];
              final selected = city.nameAr == _selectedCity.nameAr;
              return SakinaCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                borderColor: selected ? AppColors.mintAccent : null,
                onTap: () => setState(() => _selectedCity = city),
                child: Row(
                  children: [
                    Icon(
                      selected ? Icons.check_circle : Icons.location_on_outlined,
                      color: selected ? AppColors.mintAccent : AppColors.primaryGreen,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${city.nameAr} — ${city.countryAr}',
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                    Text(
                      city.recommendedMethodId == 'algeria' ? '18° / 17°' : city.countryCode,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationStep(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Center(
          child: Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: AppColors.actionGreen.withOpacity(0.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_active_outlined,
              size: 42,
              color: AppColors.mintAccent,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: Text('تنبيهات الأذان الدقيقة', style: theme.textTheme.headlineMedium),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            'يجدول التطبيق إشعارات الأذان محلياً للأيام السبعة القادمة لكي تعمل حتى دون اتصال بالإنترنت.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
        ),
        const SizedBox(height: 24),
        SakinaCard(
          child: Column(
            children: [
              ElevatedButton.icon(
                onPressed: () async {
                  await widget.controller.notificationService.requestPermission();
                  await widget.controller.notificationService
                      .sendTestNotification(lang: _lang);
                },
                icon: const Icon(Icons.volume_up),
                label: const Text('منح الإذن وتجربة التنبيه'),
              ),
              const SizedBox(height: 12),
              Text(
                'نصيحة لنظام Android: يمكنك لاحقاً من الإعدادات استثناء التطبيق من قيود البطارية حتى لا يتأخر الأذان.',
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

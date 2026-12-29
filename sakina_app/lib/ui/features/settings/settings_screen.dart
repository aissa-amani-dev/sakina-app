import 'package:flutter/material.dart';
import '../../../core/constants/calculation_methods.dart';
import '../../../core/constants/cities_catalog.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/models/app_settings.dart';
import '../../../l10n/app_strings.dart';
import '../../core/app_controller.dart';
import '../../core/widgets/sakina_card.dart';

/// شاشة الإعدادات والخصوصية وحذف البيانات (التقرير ص19 وص20 وص22).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final settings = controller.settings;

    return Scaffold(
      appBar: AppBar(title: Text(s.settings)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // اللغة والمظهر
          Text('المظهر واللغة', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          SakinaCard(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('اللغة'),
                    DropdownButton<String>(
                      value: settings.lang,
                      items: const [
                        DropdownMenuItem(value: 'ar', child: Text('العربية')),
                        DropdownMenuItem(value: 'fr', child: Text('Français')),
                        DropdownMenuItem(value: 'en', child: Text('English')),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          controller.updateSettings(
                            settings.copyWith(lang: v),
                            reschedule: false,
                          );
                        }
                      },
                    ),
                  ],
                ),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('السمة'),
                    DropdownButton<AppThemeModeOption>(
                      value: settings.themeMode,
                      items: const [
                        DropdownMenuItem(
                          value: AppThemeModeOption.dark,
                          child: Text('داكن هادئ'),
                        ),
                        DropdownMenuItem(
                          value: AppThemeModeOption.paper,
                          child: Text('ورق المصحف'),
                        ),
                        DropdownMenuItem(
                          value: AppThemeModeOption.light,
                          child: Text('عصري فاتح'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          controller.updateSettings(
                            settings.copyWith(themeMode: v),
                            reschedule: false,
                          );
                        }
                      },
                    ),
                  ],
                ),
                const Divider(),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('صيغة 24 ساعة الموحّدة'),
                  value: settings.use24Hour,
                  onChanged: (v) => controller.updateSettings(
                    settings.copyWith(use24Hour: v),
                    reschedule: false,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // المواقيت والمدينة
          Text('الموقع وطريقة الحساب', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          SakinaCard(
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.location_on_outlined,
                      color: AppColors.mintAccent),
                  title: Text('المدينة الحالية: ${settings.cityName}'),
                  subtitle: Text(
                    '(${settings.latitude.toStringAsFixed(3)}, ${settings.longitude.toStringAsFixed(3)})',
                  ),
                  trailing: TextButton(
                    onPressed: () => _pickCity(context),
                    child: const Text('تغيير'),
                  ),
                ),
                const Divider(),
                DropdownButtonFormField<String>(
                  value: settings.methodId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'طريقة الحساب'),
                  items: CalculationMethods.all
                      .map((m) => DropdownMenuItem(
                            value: m.id,
                            child: Text(m.label(settings.lang),
                                overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      controller.updateSettings(settings.copyWith(methodId: v));
                    }
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('مذهب صلاة العصر'),
                    SegmentedButton<AsrMadhab>(
                      segments: const [
                        ButtonSegment(
                          value: AsrMadhab.standard,
                          label: Text('الجمهور'),
                        ),
                        ButtonSegment(
                          value: AsrMadhab.hanafi,
                          label: Text('الحنفي'),
                        ),
                      ],
                      selected: {settings.madhab},
                      onSelectionChanged: (set) => controller.updateSettings(
                        settings.copyWith(madhab: set.first),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // الأذان والإشعارات
          Text('الأذان والتنبيهات', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          SakinaCard(
            child: Column(
              children: [
                ElevatedButton.icon(
                  onPressed: () async {
                    final count = await controller.rescheduleNotifications();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('تمت جدولة $count تنبيه للأيام السبعة القادمة.'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.notifications_active),
                  label: const Text('إعادة جدولة أذان 7 أيام قادمة'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => controller.notificationService
                      .sendTestNotification(lang: settings.lang),
                  icon: const Icon(Icons.volume_up),
                  label: const Text('تجربة إشعار الأذان الآن'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // الخصوصية أولاً وسياسة حذف البيانات (ص19 وص22)
          Text(s.privacyFirst, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          SakinaCard(
            backgroundColor: AppColors.actionGreen.withOpacity(0.1),
            borderColor: AppColors.primaryGreen,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.privacyDesc, style: theme.textTheme.bodyLarge),
                const SizedBox(height: 12),
                Text(
                  'ملاحظة حول المساعد الديني (AI): لم يُضَف مجيب فتاوى آلي في هذه النسخة تطبيقاً لتوصية التقرير (ص22) بأن الإجابات الشرعية الآلية قد تخطئ وتحتاج مراجعة بشرية مختصة.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                  ),
                  onPressed: () => _confirmDelete(context),
                  icon: const Icon(Icons.delete_forever_outlined),
                  label: const Text('حذف جميع بياناتي المحلية'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _pickCity(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: CitiesCatalog.all.length,
        itemBuilder: (_, i) {
          final c = CitiesCatalog.all[i];
          return ListTile(
            leading: const Icon(Icons.location_city),
            title: Text('${c.nameAr} — ${c.countryAr}'),
            subtitle: Text('${c.latitude.toStringAsFixed(2)}, ${c.longitude.toStringAsFixed(2)}'),
            onTap: () async {
              await controller.updateSettings(
                controller.settings.copyWith(
                  cityName: controller.settings.lang == 'ar' ? c.nameAr : c.nameEn,
                  latitude: c.latitude,
                  longitude: c.longitude,
                  methodId: c.recommendedMethodId,
                ),
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
          );
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد حذف البيانات'),
        content: const Text(
          'سيتم مسح جميع الإعدادات، سجلات الصلاة، الإشارات المرجعية، اليوميات، والمسبحة من جهازك نهائياً.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await controller.resetAllData();
            },
            child: const Text('حذف نهائي',
                style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }
}

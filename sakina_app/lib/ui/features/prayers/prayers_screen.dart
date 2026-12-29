import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic_time_formatter.dart';
import '../../../core/utils/hijri_converter.dart';
import '../../../domain/models/app_settings.dart';
import '../../../domain/models/prayer_models.dart';
import '../../../l10n/app_strings.dart';
import '../../core/app_controller.dart';
import '../../core/widgets/progress_ring.dart';
import '../../core/widgets/sakina_card.dart';

/// شاشة الصلوات — مطابقة لتشريح التقرير 5.1 (صفحة 8 و9):
/// - رأس التاريخ الميلادي والهجري مع أسهم التنقل بين الأيام.
/// - بطاقتان متجاورتان: الصلاة الحالية مع العدّ التنازلي بالعربية الطبيعية + حلقة 0/5 «صُلّيت».
/// - 5 صفوف: دائرة اختيار + أيقونة حالة الشمس + الاسم + الوقت الموحّد + زر الصوت/الكتم.
/// - زر كبسولة كبير: «ضع علامة على كل ما تم الصلاة عليه».
class PrayersScreen extends StatefulWidget {
  const PrayersScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<PrayersScreen> createState() => _PrayersScreenState();
}

class _PrayersScreenState extends State<PrayersScreen> {
  DateTime _selectedDate = DateTime.now();
  Map<String, bool> _prayerLog = {
    for (final p in PrayerIdX.obligatory) p.key: false,
  };
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _loadLog();
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _loadLog() async {
    final log = await widget.controller.prayerRepo.getPrayerLog(_selectedDate);
    if (!mounted) return;
    setState(() => _prayerLog = log);
  }

  void _shiftDay(int delta) {
    setState(() {
      _selectedDate = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day + delta,
      );
    });
    _loadLog();
  }

  Future<void> _togglePrayer(PrayerId id) async {
    final next = !(_prayerLog[id.key] ?? false);
    HapticFeedback.lightImpact();
    setState(() => _prayerLog[id.key] = next);
    await widget.controller.prayerRepo.setPrayerDone(_selectedDate, id, next);
  }

  Future<void> _markAll() async {
    HapticFeedback.mediumImpact();
    await widget.controller.prayerRepo.markAllDone(_selectedDate);
    await _loadLog();
  }

  Future<void> _cycleSoundMode(PrayerId id) async {
    final settings = widget.controller.settings;
    final current = settings.prayerSoundModes[id.key] ?? PrayerSoundMode.adhan;
    final modes = PrayerSoundMode.values;
    final next = modes[(modes.indexOf(current) + 1) % modes.length];
    final updatedModes = Map<String, PrayerSoundMode>.from(settings.prayerSoundModes)
      ..[id.key] = next;
    await widget.controller.updateSettings(
      settings.copyWith(prayerSoundModes: updatedModes),
    );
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

  IconData _sunPhaseIcon(PrayerId id) {
    switch (id) {
      case PrayerId.fajr:
        return Icons.auto_awesome; // نجوم الفجر
      case PrayerId.sunrise:
        return Icons.wb_twilight;
      case PrayerId.dhuhr:
        return Icons.wb_sunny; // شمس
      case PrayerId.asr:
        return Icons.wb_cloudy_outlined; // شمس/غيم
      case PrayerId.maghrib:
        return Icons.nights_stay_outlined;
      case PrayerId.isha:
        return Icons.bedtime; // هلال
    }
  }

  IconData _soundIcon(PrayerSoundMode mode) {
    switch (mode) {
      case PrayerSoundMode.adhan:
        return Icons.volume_up;
      case PrayerSoundMode.beep:
        return Icons.notifications_active_outlined;
      case PrayerSoundMode.vibrate:
        return Icons.vibration;
      case PrayerSoundMode.silent:
        return Icons.volume_off;
    }
  }

  void _openPrayerConfigSheet(PrayerId id, AppStrings s) {
    final settings = widget.controller.settings;
    var offset = settings.prayerOffsets[id.key] ?? 0;
    var reminder = settings.prayerReminderMinutes[id.key] ?? 10;
    var soundMode = settings.prayerSoundModes[id.key] ?? PrayerSoundMode.adhan;

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'إعدادات صلاة ${_prayerName(id, s)}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  const Text('وضع التنبيه / الأذان'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: PrayerSoundMode.values.map((m) {
                      final label = switch (m) {
                        PrayerSoundMode.adhan => 'أذان',
                        PrayerSoundMode.beep => 'تنبيه قصير',
                        PrayerSoundMode.vibrate => 'اهتزاز',
                        PrayerSoundMode.silent => 'صامت',
                      };
                      return ChoiceChip(
                        label: Text(label),
                        selected: soundMode == m,
                        onSelected: (_) => setModalState(() => soundMode = m),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('تذكير قبل الصلاة (دقائق)'),
                      DropdownButton<int>(
                        value: reminder,
                        items: const [0, 5, 10, 15, 20, 30]
                            .map((v) => DropdownMenuItem(
                                  value: v,
                                  child: Text(v == 0 ? 'إيقاف' : '$v دقيقة'),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setModalState(() => reminder = v);
                        },
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('تعديل الدقائق يدوياً (مطابقة الرزنامة)'),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => setModalState(() => offset--),
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text(
                            offset >= 0 ? '+$offset د' : '$offset د',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          IconButton(
                            onPressed: () => setModalState(() => offset++),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () async {
                      final newOffsets = Map<String, int>.from(settings.prayerOffsets)
                        ..[id.key] = offset;
                      final newRem =
                          Map<String, int>.from(settings.prayerReminderMinutes)
                            ..[id.key] = reminder;
                      final newSound = Map<String, PrayerSoundMode>.from(
                          settings.prayerSoundModes)
                        ..[id.key] = soundMode;
                      await widget.controller.updateSettings(
                        settings.copyWith(
                          prayerOffsets: newOffsets,
                          prayerReminderMinutes: newRem,
                          prayerSoundModes: newSound,
                        ),
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: Text(s.save),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppStrings.of(context);
    final settings = widget.controller.settings;
    final now = DateTime.now();
    final times = widget.controller.prayerRepo.getTimesForDate(_selectedDate, settings);
    final isToday = _selectedDate.year == now.year &&
        _selectedDate.month == now.month &&
        _selectedDate.day == now.day;
    final current = times.currentPrayer(now);
    final next = times.nextPrayer(now);
    final nextTime = times.nextPrayerTime(now);
    final remaining = nextTime.difference(now);
    final prayedCount = _prayerLog.values.where((v) => v).length;
    final hijri = HijriConverter.fromGregorian(
      _selectedDate,
      dayOffset: settings.hijriDayOffset,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        // شريط إشعار السفر عند تغيّر المدينة (صفحة 18)
        if (widget.controller.travelBannerVisible)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SakinaCard(
              backgroundColor: AppColors.primaryGreen.withOpacity(0.16),
              borderColor: AppColors.mintAccent,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  const Icon(Icons.flight_land, color: AppColors.mintAccent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'تم تحديث المواقيت حسب المدينة الجديدة: ${settings.cityName}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: widget.controller.dismissTravelBanner,
                    icon: const Icon(Icons.close, size: 18),
                  ),
                ],
              ),
            ),
          ),

        // رأس التاريخ الميلادي والهجري مع أسهم التنقل
        SakinaCard(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(
            children: [
              IconButton(
                onPressed: () => _shiftDay(-1),
                tooltip: 'اليوم السابق',
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '${isToday ? '${s.todayWord} ' : ''}${ArabicTimeFormatter.formatGregorianDate(_selectedDate, lang: settings.lang)}',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${hijri.format(lang: settings.lang)} • ${settings.cityName}',
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _shiftDay(1),
                tooltip: 'اليوم التالي',
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // بطاقتان متجاورتان: الصلاة الحالية + حلقة 2/5 صُلّيت
        Row(
          children: [
            Expanded(
              flex: 3,
              child: SakinaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.actionGreen,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        s.nowLabel,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(_sunPhaseIcon(current), color: AppColors.gold, size: 22),
                        const SizedBox(width: 6),
                        Text(_prayerName(current, s), style: theme.textTheme.titleMedium),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ArabicTimeFormatter.formatTime(
                        times.timeFor(current),
                        use24Hour: settings.use24Hour,
                        lang: settings.lang,
                      ),
                      style: theme.textTheme.headlineMedium?.copyWith(fontSize: 30),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_prayerName(next, s)} ${ArabicTimeFormatter.formatCountdown(remaining, lang: settings.lang)}',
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
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                child: Center(
                  child: ProgressRing(
                    current: prayedCount,
                    total: 5,
                    label: s.prayedLabel,
                    size: 112,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // صفوف الصلوات الخمس + شريط خفيف للشروق
        ...PrayerIdX.obligatory.map((prayer) {
          final isDone = _prayerLog[prayer.key] ?? false;
          final isCurrentRow = isToday && prayer == current;
          final isNextRow = isToday && prayer == next;
          final soundMode =
              settings.prayerSoundModes[prayer.key] ?? PrayerSoundMode.adhan;
          final time = times.timeFor(prayer);

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SakinaCard(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              borderColor: isCurrentRow
                  ? AppColors.mintAccent
                  : (isDone ? AppColors.actionGreen.withOpacity(0.6) : null),
              onTap: () => _openPrayerConfigSheet(prayer, s),
              child: Row(
                children: [
                  // دائرة الاختيار (أكبر من 48dp للوصولية)
                  IconButton(
                    onPressed: () => _togglePrayer(prayer),
                    tooltip: 'تسجيل ${_prayerName(prayer, s)}',
                    constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                    icon: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDone ? AppColors.actionGreen : Colors.transparent,
                        border: Border.all(
                          color: isDone
                              ? AppColors.actionGreen
                              : theme.colorScheme.onSurface.withOpacity(0.45),
                          width: 2,
                        ),
                      ),
                      child: isDone
                          ? const Icon(Icons.check, color: Colors.white, size: 17)
                          : null,
                    ),
                  ),
                  Icon(
                    _sunPhaseIcon(prayer),
                    color: isCurrentRow ? AppColors.gold : AppColors.primaryGreen,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Row(
                      children: [
                        Text(
                          _prayerName(prayer, s),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight:
                                isCurrentRow ? FontWeight.w800 : FontWeight.w600,
                          ),
                        ),
                        if (isCurrentRow) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.actionGreen.withOpacity(0.25),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              s.nowLabel,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.mintAccent,
                              ),
                            ),
                          ),
                        ],
                        if (isNextRow) ...[
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              ArabicTimeFormatter.formatCountdown(
                                remaining,
                                lang: settings.lang,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.mintAccent,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Text(
                    ArabicTimeFormatter.formatTime(
                      time,
                      use24Hour: settings.use24Hour,
                      lang: settings.lang,
                    ),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _cycleSoundMode(prayer),
                    tooltip: 'تبديل الصوت',
                    constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                    icon: Icon(
                      _soundIcon(soundMode),
                      color: soundMode == PrayerSoundMode.silent
                          ? theme.colorScheme.onSurface.withOpacity(0.4)
                          : AppColors.mintAccent,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),

        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Center(
            child: Text(
              '${s.sunrise}: ${ArabicTimeFormatter.formatTime(times.sunrise, use24Hour: settings.use24Hour, lang: settings.lang)}',
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ),

        // زر كبسولة كبير لتعليم كل ما تم الصلاة عليه
        ElevatedButton.icon(
          onPressed: _markAll,
          icon: const Icon(Icons.done_all),
          label: Text(s.markAllPrayed),
        ),
        const SizedBox(height: 14),

        // دليل قيود البطارية في Android (صفحة 17 من التقرير)
        SakinaCard(
          onTap: () => _showBatteryGuide(context),
          child: Row(
            children: [
              const Icon(Icons.battery_saver_outlined, color: AppColors.gold),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ضمان عدم تأخر الأذان على Android',
                      style: theme.textTheme.labelLarge,
                    ),
                    Text(
                      'اضغط لقراءة خطوات السماح للتطبيق في الخلفية.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ],
    );
  }

  void _showBatteryGuide(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('قيود البطارية في Android'),
        content: const Text(
          'لضمان عمل الأذان بدقة أثناء سكون الهاتف:\n\n'
          '1. افتح إعدادات الهاتف ← التطبيقات ← سكينة.\n'
          '2. اختر «البطارية» ← «غير مقيّد / Unrestricted».\n'
          '3. تأكد من تفعيل إذن «المنبّهات والتذكيرات الدقيقة».\n'
          '4. فعّل «التشغيل التلقائي» في هواتف Xiaomi / Oppo / Huawei.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('فهمت'),
          ),
        ],
      ),
    );
  }
}

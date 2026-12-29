import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/models/tracking_models.dart';
import '../../../l10n/app_strings.dart';
import '../../core/app_controller.dart';
import '../../core/widgets/sakina_card.dart';

/// شاشة المتابعة والتحفيز — سلسلة الأيام، إحصاءات أسبوعية، الصيام، مهام Quests، ويوميات المزاج.
/// بدون رسائل لوم أو تأنيب (وفق التقرير ص4، ص17، وص22).
class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  Map<String, int> _weekly = const {};
  int _streak = 0;
  List<FastingLogEntry> _fasting = const [];
  List<JournalEntry> _journal = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final weekly = await widget.controller.prayerRepo.getWeeklyCompletionCounts();
    final streak = await widget.controller.prayerRepo.getCurrentStreakDays();
    final fasting = await widget.controller.trackingRepo.getFastingLogs();
    final journal = await widget.controller.trackingRepo.getJournalEntries();
    if (!mounted) return;
    setState(() {
      _weekly = weekly;
      _streak = streak;
      _fasting = fasting;
      _journal = journal;
    });
  }

  void _addJournalDialog() {
    final ctrl = TextEditingController();
    var mood = 'grateful';
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('تدوينة يومية جديدة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 8,
                children: [
                  ('calm', 'طمأنينة'),
                  ('grateful', 'امتنان'),
                  ('hopeful', 'تفاؤل'),
                  ('tired', 'إرهاق'),
                ].map((m) {
                  return ChoiceChip(
                    label: Text(m.$2),
                    selected: mood == m.$1,
                    onSelected: (_) => setD(() => mood = m.$1),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'اكتب خواطرك أو دعاء اليوم...',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () async {
                final note = ctrl.text.trim();
                if (note.isEmpty) return;
                await widget.controller.trackingRepo
                    .addJournalEntry(mood: mood, note: note);
                if (ctx.mounted) Navigator.pop(ctx);
                _load();
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final totalWeek = _weekly.values.fold<int>(0, (a, b) => a + b);

    final quests = [
      QuestItem(
        id: 'q1',
        titleAr: 'سجّل 5 صلوات في يوم واحد',
        titleEn: 'Log 5 prayers in a day',
        rewardStars: 3,
        progress: _weekly.values.isEmpty ? 0 : _weekly.values.last,
        goal: 5,
      ),
      QuestItem(
        id: 'q2',
        titleAr: 'حافظ على وتيرة أسبوعية (20 صلاة مسجلة)',
        titleEn: 'Weekly rhythm (20 logged prayers)',
        rewardStars: 5,
        progress: totalWeek,
        goal: 20,
      ),
      QuestItem(
        id: 'q3',
        titleAr: 'سجّل يوم صيام سنة أو قضاء',
        titleEn: 'Log a fasting day',
        rewardStars: 2,
        progress: _fasting.length,
        goal: 1,
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(s.tracking)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addJournalDialog,
        backgroundColor: AppColors.actionGreen,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.edit_note),
        label: const Text('تدوينة جديدة'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          // السلسلة والإجمالي (بنبرة إيجابية هادئة)
          Row(
            children: [
              Expanded(
                child: SakinaCard(
                  child: Column(
                    children: [
                      const Icon(Icons.local_fire_department,
                          color: AppColors.gold, size: 30),
                      const SizedBox(height: 6),
                      Text('$_streak يوم', style: theme.textTheme.headlineMedium),
                      Text('سلسلة متواصلة', style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SakinaCard(
                  child: Column(
                    children: [
                      const Icon(Icons.nights_stay,
                          color: AppColors.mintAccent, size: 30),
                      const SizedBox(height: 6),
                      Text('${_fasting.length} يوم',
                          style: theme.textTheme.headlineMedium),
                      Text('أيام صيام مسجلة', style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          ElevatedButton.icon(
            onPressed: () async {
              await widget.controller.trackingRepo.toggleFastingToday();
              _load();
            },
            icon: const Icon(Icons.event_available),
            label: const Text('تسجيل / إلغاء صيام اليوم'),
          ),
          const SizedBox(height: 16),

          // مخطط آخر 7 أيام
          Text('إحصاءات آخر 7 أيام', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          SakinaCard(
            child: SizedBox(
              height: 140,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: _weekly.entries.map((e) {
                  final ratio = (e.value / 5.0).clamp(0.08, 1.0);
                  final shortDay = e.key.substring(5); // MM-DD
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('${e.value}', style: const TextStyle(fontSize: 11)),
                      const SizedBox(height: 4),
                      Container(
                        width: 24,
                        height: 88 * ratio,
                        decoration: BoxDecoration(
                          color: e.value >= 5
                              ? AppColors.mintAccent
                              : AppColors.actionGreen,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(shortDay, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 10)),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // مهام تفاعلية Quests بنجوم وأهلة
          Text('المهام التفاعلية (Quests)', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          ...quests.map((q) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SakinaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            q.completed ? Icons.star : Icons.star_border,
                            color: AppColors.gold,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(q.titleAr, style: theme.textTheme.labelLarge)),
                          Text('${q.rewardStars} ★',
                              style: const TextStyle(color: AppColors.gold)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: (q.progress / q.goal).clamp(0.0, 1.0),
                        backgroundColor: Colors.white12,
                        color: AppColors.actionGreen,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ],
                  ),
                ),
              )),
          const SizedBox(height: 16),

          // اليوميات مع تتبع المزاج
          Text('اليوميات والمزاج', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (_journal.isEmpty)
            SakinaCard(
              child: Text(
                'كل خطوة هادئة لها أثر — دوّن خاطرة أو دعاء اليوم متى أحببت.',
                style: theme.textTheme.bodyMedium,
              ),
            )
          else
            ..._journal.map((j) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: SakinaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(j.dateKey, style: theme.textTheme.bodyMedium),
                            Chip(label: Text(_moodLabel(j.mood))),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(j.note, style: theme.textTheme.bodyLarge),
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }

  String _moodLabel(String mood) {
    switch (mood) {
      case 'calm':
        return 'طمأنينة';
      case 'grateful':
        return 'امتنان';
      case 'hopeful':
        return 'تفاؤل';
      default:
        return 'إرهاق';
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/services/adhkar_asset_service.dart';
import '../../../l10n/app_strings.dart';
import '../../core/app_controller.dart';
import '../../core/widgets/sakina_card.dart';

/// شاشة الأذكار والأدعية المصنفة حسب المناسبة مع المرجع (التقرير ص4 وص21).
class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  AdhkarBundle? _bundle;
  String _selectedCatId = 'morning_evening';
  final Map<String, int> _progress = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final b = await widget.controller.dhikrRepo.loadAdhkar();
    if (!mounted) return;
    setState(() {
      _bundle = b;
      if (b.categories.isNotEmpty) _selectedCatId = b.categories.first.id;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final bundle = _bundle;

    if (bundle == null) {
      return Scaffold(
        appBar: AppBar(title: Text(s.adhkar)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final items = bundle.items
        .where((i) => i.categoryId == _selectedCatId)
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(s.adhkar)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: bundle.categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, idx) {
                final cat = bundle.categories[idx];
                return ChoiceChip(
                  label: Text(cat.label(widget.controller.settings.lang)),
                  selected: cat.id == _selectedCatId,
                  onSelected: (_) => setState(() => _selectedCatId = cat.id),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          if (bundle.notice.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(bundle.notice, style: theme.textTheme.bodyMedium),
            ),
          ...items.map((item) {
            final current = _progress[item.id] ?? 0;
            final completed = current >= item.repeat;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SakinaCard(
                borderColor: completed ? AppColors.actionGreen : null,
                onTap: () {
                  if (current < item.repeat) {
                    HapticFeedback.lightImpact();
                    setState(() => _progress[item.id] = current + 1);
                  }
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      item.text,
                      textDirection: TextDirection.rtl,
                      style: theme.textTheme.titleLarge?.copyWith(height: 1.75),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.reference,
                            style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.share_outlined, size: 20),
                          onPressed: () => Share.share(
                            '${item.text}\n(${item.reference})',
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: completed
                                ? AppColors.actionGreen
                                : AppColors.primaryGreen.withOpacity(0.22),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            '$current / ${item.repeat}',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: completed
                                  ? Colors.white
                                  : AppColors.mintAccent,
                            ),
                          ),
                        ),
                      ],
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

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/models/dhikr_models.dart';
import '../../../l10n/app_strings.dart';
import '../../core/app_controller.dart';
import '../../core/widgets/sakina_card.dart';

/// شاشة المسبحة الرقمية — مطابقة لتشريح التقرير 5.8 (صفحة 15):
/// - اللمس في أي مكان للعدّ.
/// - حبات خضراء مرئية على خيط مع حركة محاكاة ملموسة.
/// - عدّاد 25/33 أو 99 أو مخصص + اهتزاز عند 33.
/// - حفظ العدّ والأذكار المخصصة في SQLite.
class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen>
    with SingleTickerProviderStateMixin {
  List<TasbihCounter> _counters = const [];
  int _activeIndex = 0;
  late final AnimationController _animController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await widget.controller.dhikrRepo.getTasbihCounters();
    if (!mounted) return;
    setState(() {
      _counters = list.isNotEmpty
          ? list
          : [
              const TasbihCounter(
                dhikr: 'اللَّهُ أَكْبَرُ',
                count: 0,
                target: 33,
              ),
            ];
    });
  }

  TasbihCounter get _active => _counters[_activeIndex];

  Future<void> _increment() async {
    if (_counters.isEmpty) return;
    final current = _active;
    var nextCount = current.count + 1;
    var nextTotal = current.totalCompleted + 1;

    if (nextCount >= current.target) {
      HapticFeedback.heavyImpact();
      nextCount = 0;
    } else {
      HapticFeedback.lightImpact();
    }

    _animController.forward(from: 0);
    final updated = current.copyWith(
      count: nextCount,
      totalCompleted: nextTotal,
    );
    setState(() {
      _counters = List.of(_counters)..[_activeIndex] = updated;
    });
    await widget.controller.dhikrRepo.saveTasbih(updated);
  }

  Future<void> _reset() async {
    final updated = _active.copyWith(count: 0);
    setState(() {
      _counters = List.of(_counters)..[_activeIndex] = updated;
    });
    await widget.controller.dhikrRepo.saveTasbih(updated);
  }

  void _addCustomDhikr() {
    final textCtrl = TextEditingController();
    var target = 33;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('إضافة ذكر مخصص'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: textCtrl,
                decoration: const InputDecoration(hintText: 'اكتب الذكر...'),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [33, 99, 100].map((t) {
                  return ChoiceChip(
                    label: Text('$t'),
                    selected: target == t,
                    onSelected: (_) => setD(() => target = t),
                  );
                }).toList(),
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
                final text = textCtrl.text.trim();
                if (text.isEmpty) return;
                final newItem = TasbihCounter(
                  dhikr: text,
                  count: 0,
                  target: target,
                );
                await widget.controller.dhikrRepo.saveTasbih(newItem);
                await _load();
                setState(() => _activeIndex = _counters.length - 1);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);

    if (_counters.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final active = _active;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.tasbih),
        actions: [
          IconButton(
            tooltip: 'إضافة ذكر',
            icon: const Icon(Icons.add),
            onPressed: _addCustomDhikr,
          ),
          IconButton(
            tooltip: s.reset,
            icon: const Icon(Icons.refresh),
            onPressed: _reset,
          ),
        ],
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _increment,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // اختيار الذكر
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _counters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, idx) {
                    final item = _counters[idx];
                    return ChoiceChip(
                      label: Text(item.dhikr),
                      selected: idx == _activeIndex,
                      onSelected: (_) => setState(() => _activeIndex = idx),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              Text(
                'خذ لحظة. تنفّس. تذكّر الله.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),

              Text(
                '${active.count} / ${active.target}',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontSize: 46,
                  color: AppColors.mintAccent,
                ),
              ),
              Text(
                'الإجمالي: ${active.totalCompleted}',
                style: theme.textTheme.bodyMedium,
              ),

              // خيط الحبات الخضراء المتحرك
              Expanded(
                child: AnimatedBuilder(
                  animation: _animController,
                  builder: (_, __) {
                    return CustomPaint(
                      size: Size.infinite,
                      painter: _BeadsStringPainter(
                        offsetFraction: _animController.value,
                        count: active.count,
                      ),
                    );
                  },
                ),
              ),

              // بطاقة الذكر + زر الهدف
              SakinaCard(
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.actionGreen.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.graphic_eq,
                          color: AppColors.mintAccent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(active.dhikr, style: theme.textTheme.titleLarge),
                          Text(s.tapToCount, style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    ActionChip(
                      label: Text('${active.target}'),
                      onPressed: () async {
                        final nextTarget = active.target == 33 ? 99 : 33;
                        final updated = active.copyWith(target: nextTarget);
                        setState(() {
                          _counters = List.of(_counters)
                            ..[_activeIndex] = updated;
                        });
                        await widget.controller.dhikrRepo.saveTasbih(updated);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BeadsStringPainter extends CustomPainter {
  _BeadsStringPainter({required this.offsetFraction, required this.count});

  final double offsetFraction;
  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    final p0 = Offset(0, size.height * 0.25);
    final p1 = Offset(size.width * 0.5, size.height * 0.78);
    final p2 = Offset(size.width, size.height * 0.25);

    Offset bezier(double t) {
      final inv = 1 - t;
      return Offset(
        inv * inv * p0.dx + 2 * inv * t * p1.dx + t * t * p2.dx,
        inv * inv * p0.dy + 2 * inv * t * p1.dy + t * t * p2.dy,
      );
    }

    // الخيط
    final path = Path()
      ..moveTo(p0.dx, p0.dy)
      ..quadraticBezierTo(p1.dx, p1.dy, p2.dx, p2.dy);
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white24
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // الحبات الخضراء
    const beadCount = 9;
    for (var i = 0; i < beadCount; i++) {
      final baseT = (i + 0.5) / beadCount;
      final shifted = (baseT + offsetFraction * (1 / beadCount)).clamp(0.05, 0.95);
      final pos = bezier(shifted);
      final radius = i == 4 ? 22.0 : 16.0;
      final shader = RadialGradient(
        center: const Alignment(-0.35, -0.35),
        colors: const [
          AppColors.mintAccent,
          AppColors.actionGreen,
          AppColors.darkBackground,
        ],
      ).createShader(Rect.fromCircle(center: pos, radius: radius));

      canvas.drawCircle(pos, radius, Paint()..shader = shader);
    }

    // علامة دائرية هادئة تشجع على اللمس
    final center = Offset(size.width / 2, size.height * 0.86);
    final pulse = 1 + 0.08 * math.sin(offsetFraction * math.pi);
    canvas.drawCircle(
      center,
      14 * pulse,
      Paint()..color = AppColors.primaryGreen.withOpacity(0.18),
    );
  }

  @override
  bool shouldRepaint(covariant _BeadsStringPainter oldDelegate) =>
      oldDelegate.offsetFraction != offsetFraction || oldDelegate.count != count;
}

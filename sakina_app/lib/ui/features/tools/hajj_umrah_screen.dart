import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import '../../core/widgets/sakina_card.dart';

/// دليل الحج والعمرة التفاعلي (صفحة 5 من التقرير).
class HajjUmrahScreen extends StatefulWidget {
  const HajjUmrahScreen({super.key});

  @override
  State<HajjUmrahScreen> createState() => _HajjUmrahScreenState();
}

class _HajjUmrahScreenState extends State<HajjUmrahScreen> {
  final Set<int> _done = {};

  static const _umrahSteps = [
    ('الإحرام من الميقات', 'الغسل والتطيب ولبس الإحرام وعقد النية والتلبية.'),
    ('الطواف بالبيت الحرام', 'سبعة أشواط بدءاً من الحجر الأسود.'),
    ('صلاة ركعتين خلف المقام', 'أو في أي مكان في المسجد الحرام.'),
    ('السعي بين الصفا والمروة', 'سبعة أشواط بدءاً بالصفا وانتهاءً بالمروة.'),
    ('الحلق أو التقصير', 'وبذلك تتم العمرة ويُحلّ المحرم.'),
  ];

  static const _hajjHighlights = [
    ('اليوم 8 ذو الحجة — التروية', 'الإحرام والمبيت بمنى.'),
    ('اليوم 9 ذو الحجة — عرفة', 'الوقوف بعرفة والدعاء، ثم المبيت بمزدلفة.'),
    ('اليوم 10 ذو الحجة — النحر', 'رمي جمرة العقبة، الهدي، الحلق، وطواف الإفاضة.'),
    ('أيام التشريق 11–13', 'رمي الجمرات الثلاث والمبيت بمنى.'),
    ('طواف الوداع', 'آخر ما يفعله الحاج عند مغادرة مكة.'),
  ];

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(s.hajjUmrah)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Text('مناسك العمرة (قائمة تحقق)', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          ...List.generate(_umrahSteps.length, (i) {
            final step = _umrahSteps[i];
            final checked = _done.contains(i);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SakinaCard(
                onTap: () => setState(() {
                  checked ? _done.remove(i) : _done.add(i);
                }),
                child: Row(
                  children: [
                    Checkbox(
                      value: checked,
                      activeColor: AppColors.actionGreen,
                      onChanged: (_) => setState(() {
                        checked ? _done.remove(i) : _done.add(i);
                      }),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(step.$1, style: theme.textTheme.titleMedium),
                          Text(step.$2, style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
          Text('ملخص أيام الحج', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          ..._hajjHighlights.map((h) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SakinaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(h.$1,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(color: AppColors.mintAccent)),
                      const SizedBox(height: 4),
                      Text(h.$2, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              )),
        ],
      ),
    );
  }
}

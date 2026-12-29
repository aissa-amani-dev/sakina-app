import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import '../../core/widgets/sakina_card.dart';

/// حاسبة الزكاة (صفحة 5 من التقرير).
class ZakatScreen extends StatefulWidget {
  const ZakatScreen({super.key});

  @override
  State<ZakatScreen> createState() => _ZakatScreenState();
}

class _ZakatScreenState extends State<ZakatScreen> {
  final _cashCtrl = TextEditingController();
  final _goldCtrl = TextEditingController();
  final _investCtrl = TextEditingController();
  final _debtCtrl = TextEditingController();
  final _nisabCtrl = TextEditingController(text: '700000'); // قيمة تقديرية قابلة للتعديل

  double _parse(TextEditingController c) =>
      double.tryParse(c.text.replaceAll(',', '').trim()) ?? 0.0;

  @override
  void dispose() {
    _cashCtrl.dispose();
    _goldCtrl.dispose();
    _investCtrl.dispose();
    _debtCtrl.dispose();
    _nisabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final netWealth = (_parse(_cashCtrl) + _parse(_goldCtrl) + _parse(_investCtrl)) -
        _parse(_debtCtrl);
    final nisab = _parse(_nisabCtrl);
    final due = netWealth >= nisab && nisab > 0 ? netWealth * 0.025 : 0.0;

    return Scaffold(
      appBar: AppBar(title: Text(s.zakat)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          SakinaCard(
            backgroundColor: AppColors.actionGreen.withOpacity(0.14),
            borderColor: AppColors.mintAccent,
            child: Column(
              children: [
                Text('الزكاة المستحقة (2.5%)', style: theme.textTheme.bodyMedium),
                const SizedBox(height: 6),
                Text(
                  due.toStringAsFixed(2),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 34,
                    color: AppColors.mintAccent,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  netWealth >= nisab
                      ? 'بلغ صافي المال النصاب (صافي المال: ${netWealth.toStringAsFixed(2)})'
                      : 'لم يبلغ صافي المال النصاب بعد (${netWealth.toStringAsFixed(2)})',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _numField(_cashCtrl, 'النقود والمدخرات البنكية'),
          const SizedBox(height: 10),
          _numField(_goldCtrl, 'قيمة الذهب والفضة'),
          const SizedBox(height: 10),
          _numField(_investCtrl, 'الأسهم وعروض التجارة'),
          const SizedBox(height: 10),
          _numField(_debtCtrl, 'الديون المستحقة عليك (تُخصم)'),
          const SizedBox(height: 10),
          _numField(_nisabCtrl, 'قيمة النصاب الحالية (حسب عملتك وسعر الذهب)'),
          const SizedBox(height: 14),
          Text(
            'ملاحظة: هذه الحاسبة إرشادية فقط؛ راجع أهل العلم أو دار الإفتاء في المسائل التفصيلية.',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _numField(TextEditingController ctrl, String label) {
    return TextField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(labelText: label),
    );
  }
}

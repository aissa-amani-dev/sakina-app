import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import '../../core/app_controller.dart';
import '../../core/widgets/sakina_card.dart';

/// باحث المساجد والمطاعم الحلال بخصوصية كاملة (يفتح OpenStreetMap دون مشاركة بيانات مع وسطاء).
class MosquesFinderScreen extends StatelessWidget {
  const MosquesFinderScreen({super.key, required this.controller});

  final AppController controller;

  Future<void> _openOsmSearch(BuildContext context, String query) async {
    final s = controller.settings;
    final uri = Uri.parse(
      'https://www.openstreetmap.org/search?query=${Uri.encodeComponent(query)}#map=14/${s.latitude}/${s.longitude}',
    );
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذّر فتح الخريطة على هذا الجهاز.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(s.mosquesHalal)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SakinaCard(
            child: Row(
              children: [
                const Icon(Icons.shield_outlined, color: AppColors.mintAccent),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'يفتح هذا البحث خريطة OpenStreetMap خارجياً عند الضغط فقط، دون تتبّع موقعك في الخلفية.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _openOsmSearch(context, 'mosque'),
            icon: const Icon(Icons.mosque),
            label: const Text('البحث عن المساجد القريبة'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _openOsmSearch(context, 'halal restaurant'),
            icon: const Icon(Icons.restaurant),
            label: const Text('البحث عن المطاعم الحلال'),
          ),
        ],
      ),
    );
  }
}

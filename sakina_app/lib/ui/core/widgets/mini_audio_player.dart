import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/services/audio_player_service.dart';
import '../../../domain/models/quran_models.dart';

/// مشغل الصوت السفلي الثابت (صفحة 7 و10 و11 من التقرير).
class MiniAudioPlayer extends StatelessWidget {
  const MiniAudioPlayer({
    super.key,
    required this.audioService,
    required this.surahs,
    required this.onClose,
  });

  final AudioPlayerService audioService;
  final List<SurahMeta> surahs;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: audioService,
      builder: (context, _) {
        final theme = Theme.of(context);
        final surah = surahs.cast<SurahMeta?>().firstWhere(
              (s) => s?.number == audioService.currentSurah,
              orElse: () => null,
            );
        final surahTitle = surah != null
            ? '${surah.nameAr} — آية ${audioService.currentAyah}'
            : 'سورة ${audioService.currentSurah} — آية ${audioService.currentAyah}';
        final reciterName = audioService.currentReciter['nameAr'] ?? '';

        return Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.primaryGreen.withOpacity(0.55),
            ),
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: audioService.togglePlayPause,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.actionGreen,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(44, 44),
                ),
                icon: Icon(
                  audioService.isPlaying ? Icons.pause : Icons.play_arrow,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      surahTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge,
                    ),
                    Text(
                      audioService.statusMessage ?? reciterName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: audioService.cycleSpeed,
                style: TextButton.styleFrom(
                  minimumSize: const Size(44, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                child: Text(
                  '${audioService.speed}x',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.mintAccent,
                  ),
                ),
              ),
              IconButton(
                onPressed: audioService.previousAyah,
                tooltip: 'الآية السابقة',
                icon: const Icon(Icons.skip_previous, size: 22),
              ),
              IconButton(
                onPressed: audioService.nextAyah,
                tooltip: 'الآية التالية',
                icon: const Icon(Icons.skip_next, size: 22),
              ),
              IconButton(
                onPressed: onClose,
                tooltip: 'إغلاق المشغل',
                icon: const Icon(Icons.close, size: 18),
              ),
            ],
          ),
        );
      },
    );
  }
}

class FastingLogEntry {
  const FastingLogEntry({
    required this.dateKey,
    required this.type,
    required this.completed,
  });

  final String dateKey;
  final String type; // ramadan, sunnah, qada
  final bool completed;
}

class JournalEntry {
  const JournalEntry({
    this.id,
    required this.dateKey,
    required this.mood,
    required this.note,
    this.photoPath,
    required this.createdAt,
  });

  final int? id;
  final String dateKey;
  final String mood; // calm, grateful, hopeful, tired
  final String note;
  final String? photoPath;
  final DateTime createdAt;
}

class QuestItem {
  const QuestItem({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.rewardStars,
    required this.progress,
    required this.goal,
  });

  final String id;
  final String titleAr;
  final String titleEn;
  final int rewardStars;
  final int progress;
  final int goal;

  bool get completed => progress >= goal;
}

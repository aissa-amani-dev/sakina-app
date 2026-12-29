class SurahMeta {
  const SurahMeta({
    required this.number,
    required this.nameAr,
    required this.nameEn,
    required this.meaningEn,
    required this.ayahCount,
    required this.revelation,
    required this.startJuz,
    required this.startPage,
    required this.startHizb,
  });

  final int number;
  final String nameAr;
  final String nameEn;
  final String meaningEn;
  final int ayahCount;
  final String revelation;
  final int startJuz;
  final int startPage;
  final int startHizb;

  factory SurahMeta.fromJson(Map<String, dynamic> json) {
    return SurahMeta(
      number: json['number'] as int,
      nameAr: json['nameAr'] as String,
      nameEn: json['nameEn'] as String,
      meaningEn: json['meaningEn'] as String,
      ayahCount: json['ayahCount'] as int,
      revelation: json['revelation'] as String,
      startJuz: json['startJuz'] as int,
      startPage: json['startPage'] as int,
      startHizb: json['startHizb'] as int,
    );
  }
}

class AyahItem {
  const AyahItem({
    required this.surahNumber,
    required this.ayahNumber,
    required this.text,
    this.transliteration,
    this.translation,
  });

  final int surahNumber;
  final int ayahNumber;
  final String text;
  final String? transliteration;
  final String? translation;
}

class QuranBookmark {
  const QuranBookmark({
    this.id,
    required this.surah,
    required this.ayah,
    required this.createdAt,
  });

  final int? id;
  final int surah;
  final int ayah;
  final DateTime createdAt;
}

class RecentReadItem {
  const RecentReadItem({
    required this.surah,
    required this.ayah,
    required this.readAt,
  });

  final int surah;
  final int ayah;
  final DateTime readAt;
}

class ReadingProgressEntry {
  const ReadingProgressEntry({
    required this.dateKey,
    required this.minutes,
    required this.lastSurah,
    required this.lastAyah,
  });

  final String dateKey;
  final int minutes;
  final int lastSurah;
  final int lastAyah;
}

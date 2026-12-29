class AdhkarCategory {
  const AdhkarCategory({
    required this.id,
    required this.titleAr,
    required this.titleFr,
    required this.titleEn,
    required this.iconKey,
  });

  final String id;
  final String titleAr;
  final String titleFr;
  final String titleEn;
  final String iconKey;

  String label(String lang) =>
      lang == 'fr' ? titleFr : (lang == 'en' ? titleEn : titleAr);

  factory AdhkarCategory.fromJson(Map<String, dynamic> json) => AdhkarCategory(
        id: json['id'] as String,
        titleAr: json['titleAr'] as String,
        titleFr: json['titleFr'] as String,
        titleEn: json['titleEn'] as String,
        iconKey: json['icon'] as String? ?? 'auto_awesome',
      );
}

class DhikrItem {
  const DhikrItem({
    required this.id,
    required this.categoryId,
    required this.text,
    required this.repeat,
    required this.reference,
  });

  final String id;
  final String categoryId;
  final String text;
  final int repeat;
  final String reference;

  factory DhikrItem.fromJson(Map<String, dynamic> json) => DhikrItem(
        id: json['id'] as String,
        categoryId: json['categoryId'] as String,
        text: json['text'] as String,
        repeat: json['repeat'] as int? ?? 1,
        reference: json['reference'] as String? ?? '',
      );
}

class TasbihCounter {
  const TasbihCounter({
    required this.dhikr,
    required this.count,
    required this.target,
    this.totalCompleted = 0,
  });

  final String dhikr;
  final int count;
  final int target;
  final int totalCompleted;

  TasbihCounter copyWith({
    String? dhikr,
    int? count,
    int? target,
    int? totalCompleted,
  }) =>
      TasbihCounter(
        dhikr: dhikr ?? this.dhikr,
        count: count ?? this.count,
        target: target ?? this.target,
        totalCompleted: totalCompleted ?? this.totalCompleted,
      );
}

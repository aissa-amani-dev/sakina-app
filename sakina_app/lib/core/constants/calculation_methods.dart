class CalculationMethodConfig {
  const CalculationMethodConfig({
    required this.id,
    required this.nameAr,
    required this.nameFr,
    required this.nameEn,
    required this.fajrAngle,
    required this.ishaAngle,
    this.ishaIntervalMinutes,
    this.countryHint = '',
  });

  final String id;
  final String nameAr;
  final String nameFr;
  final String nameEn;
  final double fajrAngle;
  final double ishaAngle;
  final int? ishaIntervalMinutes;
  final String countryHint;

  String label(String lang) {
    if (lang == 'fr') return nameFr;
    if (lang == 'en') return nameEn;
    return nameAr;
  }
}

/// طرق الحساب المعتمدة، مع وضع الجزائر الافتراضي (الفجر 18°، العشاء 17°) كما في التقرير ص20.
class CalculationMethods {
  CalculationMethods._();

  static const algeria = CalculationMethodConfig(
    id: 'algeria',
    nameAr: 'الجزائر (وزارة الشؤون الدينية — 18° / 17°)',
    nameFr: 'Algérie (18° / 17°)',
    nameEn: 'Algeria (Fajr 18° / Isha 17°)',
    fajrAngle: 18.0,
    ishaAngle: 17.0,
    countryHint: 'DZ',
  );

  static const mwl = CalculationMethodConfig(
    id: 'mwl',
    nameAr: 'رابطة العالم الإسلامي (18° / 17°)',
    nameFr: 'Ligue islamique mondiale (18° / 17°)',
    nameEn: 'Muslim World League (18° / 17°)',
    fajrAngle: 18.0,
    ishaAngle: 17.0,
  );

  static const egypt = CalculationMethodConfig(
    id: 'egypt',
    nameAr: 'الهيئة المصرية العامة للمساحة (19.5° / 17.5°)',
    nameFr: 'Autorité égyptienne (19.5° / 17.5°)',
    nameEn: 'Egyptian General Authority (19.5° / 17.5°)',
    fajrAngle: 19.5,
    ishaAngle: 17.5,
    countryHint: 'EG',
  );

  static const ummAlQura = CalculationMethodConfig(
    id: 'umm_al_qura',
    nameAr: 'أم القرى — مكة المكرمة (18.5° / +90 د)',
    nameFr: 'Umm al-Qura (18.5° / +90 min)',
    nameEn: 'Umm al-Qura (18.5° / +90 min)',
    fajrAngle: 18.5,
    ishaAngle: 0.0,
    ishaIntervalMinutes: 90,
    countryHint: 'SA',
  );

  static const isna = CalculationMethodConfig(
    id: 'isna',
    nameAr: 'أمريكا الشمالية ISNA (15° / 15°)',
    nameFr: 'ISNA (15° / 15°)',
    nameEn: 'ISNA (15° / 15°)',
    fajrAngle: 15.0,
    ishaAngle: 15.0,
    countryHint: 'US',
  );

  static const karachi = CalculationMethodConfig(
    id: 'karachi',
    nameAr: 'جامعة العلوم الإسلامية بكراتشي (18° / 18°)',
    nameFr: 'Karachi (18° / 18°)',
    nameEn: 'Karachi (18° / 18°)',
    fajrAngle: 18.0,
    ishaAngle: 18.0,
    countryHint: 'PK',
  );

  static const uoif = CalculationMethodConfig(
    id: 'uoif',
    nameAr: 'فرنسا UOIF (12° / 12°)',
    nameFr: 'France UOIF (12° / 12°)',
    nameEn: 'France UOIF (12° / 12°)',
    fajrAngle: 12.0,
    ishaAngle: 12.0,
    countryHint: 'FR',
  );

  static const List<CalculationMethodConfig> all = [
    algeria,
    mwl,
    egypt,
    ummAlQura,
    isna,
    karachi,
    uoif,
  ];

  static CalculationMethodConfig byId(String id) {
    return all.firstWhere((m) => m.id == id, orElse: () => algeria);
  }
}

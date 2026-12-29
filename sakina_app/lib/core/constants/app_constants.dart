class AppConstants {
  AppConstants._();

  static const String appNameAr = 'سكينة';
  static const String appNameFr = 'Sakina';
  static const String appNameEn = 'Sakina';
  static const String packageId = 'com.sakina.islamicapp';

  // إحداثيات الكعبة المشرفة (صفحة 20 من التقرير)
  static const double kaabaLatitude = 21.4225;
  static const double kaabaLongitude = 39.8262;

  // المدينة الافتراضية (الجزائر العاصمة)
  static const String defaultCityNameAr = 'الجزائر العاصمة';
  static const String defaultCityNameEn = 'Algiers';
  static const double defaultLatitude = 36.7538;
  static const double defaultLongitude = 3.0588;

  // أقل مساحة لمس للوصولية (صفحة 18)
  static const double minTouchTarget = 48.0;

  // أيام جدولة الإشعارات المحلية
  static const int scheduledNotificationDays = 7;

  // عتبة اكتشاف السفر بالكيلومتر (صفحة 18)
  static const double travelDistanceThresholdKm = 30.0;

  // قائمة القراء (ميتاداتا جاهزة لربط صوت مرخص من EveryAyah / Quran.com)
  static const List<Map<String, String>> reciters = [
    {
      'id': 'alafasy',
      'nameAr': 'مشاري راشد العفاسي',
      'nameEn': 'Mishari Rashid al-Afasy',
      'folder': 'Alafasy_128kbps',
    },
    {
      'id': 'sudais',
      'nameAr': 'عبد الرحمن السديس',
      'nameEn': 'Abdul Rahman As-Sudais',
      'folder': 'Abdurrahmaan_As-Sudais_192kbps',
    },
    {
      'id': 'ghamdi',
      'nameAr': 'سعد الغامدي',
      'nameEn': 'Saad Al-Ghamdi',
      'folder': 'Ghamadi_40kbps',
    },
    {
      'id': 'husary',
      'nameAr': 'محمود خليل الحصري',
      'nameEn': 'Mahmoud Khalil Al-Husary',
      'folder': 'Husary_128kbps',
    },
  ];
}

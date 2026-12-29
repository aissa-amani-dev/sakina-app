class CityEntry {
  const CityEntry({
    required this.nameAr,
    required this.nameEn,
    required this.countryAr,
    required this.countryCode,
    required this.latitude,
    required this.longitude,
    required this.recommendedMethodId,
  });

  final String nameAr;
  final String nameEn;
  final String countryAr;
  final String countryCode;
  final double latitude;
  final double longitude;
  final String recommendedMethodId;
}

/// قائمة مدن محلية للعمل دون إنترنت عند عدم منح إذن الموقع (صفحة 17 من التقرير).
class CitiesCatalog {
  CitiesCatalog._();

  static const List<CityEntry> all = [
    // الجزائر (الأولوية حسب التقرير ص20)
    CityEntry(nameAr: 'الجزائر العاصمة', nameEn: 'Algiers', countryAr: 'الجزائر', countryCode: 'DZ', latitude: 36.7538, longitude: 3.0588, recommendedMethodId: 'algeria'),
    CityEntry(nameAr: 'وهران', nameEn: 'Oran', countryAr: 'الجزائر', countryCode: 'DZ', latitude: 35.6971, longitude: -0.6308, recommendedMethodId: 'algeria'),
    CityEntry(nameAr: 'قسنطينة', nameEn: 'Constantine', countryAr: 'الجزائر', countryCode: 'DZ', latitude: 36.3650, longitude: 6.6147, recommendedMethodId: 'algeria'),
    CityEntry(nameAr: 'عنابة', nameEn: 'Annaba', countryAr: 'الجزائر', countryCode: 'DZ', latitude: 36.9000, longitude: 7.7667, recommendedMethodId: 'algeria'),
    CityEntry(nameAr: 'سطيف', nameEn: 'Sétif', countryAr: 'الجزائر', countryCode: 'DZ', latitude: 36.1898, longitude: 5.4108, recommendedMethodId: 'algeria'),
    CityEntry(nameAr: 'تلمسان', nameEn: 'Tlemcen', countryAr: 'الجزائر', countryCode: 'DZ', latitude: 34.8783, longitude: -1.3150, recommendedMethodId: 'algeria'),
    CityEntry(nameAr: 'بجاية', nameEn: 'Béjaïa', countryAr: 'الجزائر', countryCode: 'DZ', latitude: 36.7509, longitude: 5.0567, recommendedMethodId: 'algeria'),
    CityEntry(nameAr: 'باتنة', nameEn: 'Batna', countryAr: 'الجزائر', countryCode: 'DZ', latitude: 35.5550, longitude: 6.1741, recommendedMethodId: 'algeria'),
    CityEntry(nameAr: 'البليدة', nameEn: 'Blida', countryAr: 'الجزائر', countryCode: 'DZ', latitude: 36.4700, longitude: 2.8300, recommendedMethodId: 'algeria'),
    CityEntry(nameAr: 'غرداية', nameEn: 'Ghardaïa', countryAr: 'الجزائر', countryCode: 'DZ', latitude: 32.4909, longitude: 3.6735, recommendedMethodId: 'algeria'),
    CityEntry(nameAr: 'ورقلة', nameEn: 'Ouargla', countryAr: 'الجزائر', countryCode: 'DZ', latitude: 31.9493, longitude: 5.3250, recommendedMethodId: 'algeria'),
    CityEntry(nameAr: 'تمنراست', nameEn: 'Tamanrasset', countryAr: 'الجزائر', countryCode: 'DZ', latitude: 22.7850, longitude: 5.5228, recommendedMethodId: 'algeria'),
    // مدن عربية وإسلامية وعالمية
    CityEntry(nameAr: 'مكة المكرمة', nameEn: 'Makkah', countryAr: 'السعودية', countryCode: 'SA', latitude: 21.4225, longitude: 39.8262, recommendedMethodId: 'umm_al_qura'),
    CityEntry(nameAr: 'المدينة المنورة', nameEn: 'Madinah', countryAr: 'السعودية', countryCode: 'SA', latitude: 24.4672, longitude: 39.6111, recommendedMethodId: 'umm_al_qura'),
    CityEntry(nameAr: 'الرباط', nameEn: 'Rabat', countryAr: 'المغرب', countryCode: 'MA', latitude: 34.0209, longitude: -6.8416, recommendedMethodId: 'mwl'),
    CityEntry(nameAr: 'الدار البيضاء', nameEn: 'Casablanca', countryAr: 'المغرب', countryCode: 'MA', latitude: 33.5731, longitude: -7.5898, recommendedMethodId: 'mwl'),
    CityEntry(nameAr: 'تونس', nameEn: 'Tunis', countryAr: 'تونس', countryCode: 'TN', latitude: 36.8065, longitude: 10.1815, recommendedMethodId: 'mwl'),
    CityEntry(nameAr: 'القاهرة', nameEn: 'Cairo', countryAr: 'مصر', countryCode: 'EG', latitude: 30.0444, longitude: 31.2357, recommendedMethodId: 'egypt'),
    CityEntry(nameAr: 'عمّان', nameEn: 'Amman', countryAr: 'الأردن', countryCode: 'JO', latitude: 31.9454, longitude: 35.9284, recommendedMethodId: 'mwl'),
    CityEntry(nameAr: 'إسطنبول', nameEn: 'Istanbul', countryAr: 'تركيا', countryCode: 'TR', latitude: 41.0082, longitude: 28.9784, recommendedMethodId: 'mwl'),
    CityEntry(nameAr: 'باريس', nameEn: 'Paris', countryAr: 'فرنسا', countryCode: 'FR', latitude: 48.8566, longitude: 2.3522, recommendedMethodId: 'uoif'),
    CityEntry(nameAr: 'لندن', nameEn: 'London', countryAr: 'المملكة المتحدة', countryCode: 'GB', latitude: 51.5074, longitude: -0.1278, recommendedMethodId: 'mwl'),
    CityEntry(nameAr: 'كوالالمبور', nameEn: 'Kuala Lumpur', countryAr: 'ماليزيا', countryCode: 'MY', latitude: 3.1390, longitude: 101.6869, recommendedMethodId: 'mwl'),
    CityEntry(nameAr: 'جاكرتا', nameEn: 'Jakarta', countryAr: 'إندونيسيا', countryCode: 'ID', latitude: -6.2088, longitude: 106.8456, recommendedMethodId: 'mwl'),
  ];
}

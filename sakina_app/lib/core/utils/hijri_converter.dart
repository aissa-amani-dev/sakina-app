/// تحويل التاريخ الميلادي إلى الهجري (خوارزمية الكويتية/المجدولة مع دعم تعديل ±2 يوم).
class HijriDate {
  const HijriDate({
    required this.year,
    required this.month,
    required this.day,
  });

  final int year;
  final int month;
  final int day;

  static const List<String> monthsAr = [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  static const List<String> monthsEn = [
    'Muharram',
    'Safar',
    'Rabi\' al-Awwal',
    'Rabi\' al-Thani',
    'Jumada al-Ula',
    'Jumada al-Akhira',
    'Rajab',
    'Sha\'ban',
    'Ramadan',
    'Shawwal',
    'Dhu al-Qi\'dah',
    'Dhu al-Hijjah',
  ];

  String monthName({String lang = 'ar'}) {
    final idx = (month - 1).clamp(0, 11);
    return lang == 'ar' ? monthsAr[idx] : monthsEn[idx];
  }

  String format({String lang = 'ar'}) {
    if (lang == 'ar') {
      return '$day ${monthName(lang: 'ar')} $year هـ';
    }
    return '$day ${monthName(lang: 'en')} $year AH';
  }
}

class HijriConverter {
  HijriConverter._();

  static HijriDate fromGregorian(DateTime date, {int dayOffset = 0}) {
    final adjusted = DateTime(date.year, date.month, date.day)
        .add(Duration(days: dayOffset));

    final y = adjusted.year;
    final m = adjusted.month;
    final d = adjusted.day;

    int jd;
    if ((y > 1582) ||
        ((y == 1582) && (m > 10)) ||
        ((y == 1582) && (m == 10) && (d > 14))) {
      jd = ((1461 * (y + 4800 + ((m - 14) / 12).truncate())) / 4).truncate() +
          ((367 * (m - 2 - 12 * ((m - 14) / 12).truncate())) / 12).truncate() -
          ((3 * (((y + 4900 + ((m - 14) / 12).truncate()) / 100).truncate())) /
                  4)
              .truncate() +
          d -
          32075;
    } else {
      jd = 367 * y -
          ((7 * (y + 5001 + ((m - 9) / 7).truncate())) / 4).truncate() +
          ((275 * m) / 9).truncate() +
          d +
          1729777;
    }

    var l = jd - 1948440 + 10632;
    final n = ((l - 1) / 10631).truncate();
    l = l - 10631 * n + 354;
    final j = (((10985 - l) / 5316).truncate()) *
            (((50 * l) / 17719).truncate()) +
        ((l / 5670).truncate()) * (((43 * l) / 15238).truncate());
    l = l -
        (((30 - j) / 15).truncate()) * (((17719 * j) / 50).truncate()) -
        ((j / 16).truncate()) * (((15238 * j) / 43).truncate()) +
        29;
    final hMonth = ((24 * l) / 709).truncate();
    final hDay = l - ((709 * hMonth) / 24).truncate();
    final hYear = 30 * n + j - 30;

    return HijriDate(year: hYear, month: hMonth, day: hDay);
  }

  /// أبرز المناسبات الإسلامية السنوية (صفحة 5 من التقرير).
  static List<Map<String, dynamic>> get occasions => const [
        {'month': 1, 'day': 1, 'titleAr': 'رأس السنة الهجرية', 'titleEn': 'Islamic New Year'},
        {'month': 1, 'day': 10, 'titleAr': 'يوم عاشوراء', 'titleEn': 'Day of Ashura'},
        {'month': 3, 'day': 12, 'titleAr': 'المولد النبوي الشريف', 'titleEn': 'Mawlid an-Nabi'},
        {'month': 7, 'day': 27, 'titleAr': 'ذكرى الإسراء والمعراج', 'titleEn': 'Isra and Mi\'raj'},
        {'month': 8, 'day': 15, 'titleAr': 'ليلة النصف من شعبان', 'titleEn': 'Mid-Sha\'ban'},
        {'month': 9, 'day': 1, 'titleAr': 'أول أيام رمضان', 'titleEn': 'Start of Ramadan'},
        {'month': 9, 'day': 27, 'titleAr': 'ليلة القدر (تُرجى في الوتر)', 'titleEn': 'Laylat al-Qadr (odd nights)'},
        {'month': 10, 'day': 1, 'titleAr': 'عيد الفطر المبارك', 'titleEn': 'Eid al-Fitr'},
        {'month': 12, 'day': 9, 'titleAr': 'يوم عرفة', 'titleEn': 'Day of Arafah'},
        {'month': 12, 'day': 10, 'titleAr': 'عيد الأضحى المبارك', 'titleEn': 'Eid al-Adha'},
      ];
}

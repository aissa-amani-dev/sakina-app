/// تنسيق الوقت والعدّ التنازلي بالعربية الطبيعية (بدلاً من خلط 1h 33m بالعربية — التقرير ص8 وص9).
class ArabicTimeFormatter {
  ArabicTimeFormatter._();

  static String formatCountdown(Duration duration, {String lang = 'ar'}) {
    final safe = duration.isNegative ? Duration.zero : duration;
    final hours = safe.inHours;
    final minutes = safe.inMinutes.remainder(60);

    if (lang == 'fr') {
      if (hours == 0 && minutes == 0) return 'Dans moins d\'une minute';
      if (hours == 0) return 'Dans $minutes min';
      if (minutes == 0) return 'Dans $hours h';
      return 'Dans $hours h et $minutes min';
    }

    if (lang == 'en') {
      if (hours == 0 && minutes == 0) return 'In less than a minute';
      if (hours == 0) return 'In $minutes min';
      if (minutes == 0) return 'In $hours hr';
      return 'In $hours hr $minutes min';
    }

    if (hours == 0 && minutes == 0) {
      return 'بعد أقل من دقيقة';
    }

    final hourPart = _arabicHours(hours);
    final minPart = _arabicMinutes(minutes);

    if (hours > 0 && minutes > 0) return 'بعد $hourPart و$minPart';
    if (hours > 0) return 'بعد $hourPart';
    return 'بعد $minPart';
  }

  static String formatTime(
    DateTime time, {
    required bool use24Hour,
    String lang = 'ar',
  }) {
    final minuteStr = time.minute.toString().padLeft(2, '0');
    if (use24Hour) {
      final hourStr = time.hour.toString().padLeft(2, '0');
      return '$hourStr:$minuteStr';
    }

    final isPm = time.hour >= 12;
    var h = time.hour % 12;
    if (h == 0) h = 12;

    if (lang == 'ar') {
      return '$h:$minuteStr ${isPm ? 'م' : 'ص'}';
    }
    return '$h:$minuteStr ${isPm ? 'PM' : 'AM'}';
  }

  static String _arabicHours(int h) {
    if (h <= 0) return '';
    if (h == 1) return 'ساعة';
    if (h == 2) return 'ساعتين';
    if (h >= 3 && h <= 10) return '$h ساعات';
    return '$h ساعة';
  }

  static String _arabicMinutes(int m) {
    if (m <= 0) return '';
    if (m == 1) return 'دقيقة';
    if (m == 2) return 'دقيقتين';
    if (m >= 3 && m <= 10) return '$m دقائق';
    return '$m دقيقة';
  }

  static String formatGregorianDate(DateTime date, {String lang = 'ar'}) {
    const monthsAr = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
    ];
    const monthsFr = [
      'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
      'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre',
    ];
    const monthsEn = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];

    if (lang == 'fr') return '${date.day} ${monthsFr[date.month - 1]} ${date.year}';
    if (lang == 'en') return '${monthsEn[date.month - 1]} ${date.day}, ${date.year}';
    return '${date.day} ${monthsAr[date.month - 1]} ${date.year}';
  }

  static String relativeTimeLabel(DateTime time, {String lang = 'ar'}) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 2) {
      if (lang == 'fr') return 'À l\'instant';
      if (lang == 'en') return 'Just now';
      return 'الآن';
    }
    if (diff.inHours < 1) {
      if (lang == 'fr') return 'Il y a ${diff.inMinutes} min';
      if (lang == 'en') return '${diff.inMinutes}m ago';
      return 'منذ ${diff.inMinutes} دقيقة';
    }
    if (diff.inDays < 1) {
      if (lang == 'fr') return 'Il y a ${diff.inHours} h';
      if (lang == 'en') return '${diff.inHours}h ago';
      return 'منذ ${diff.inHours} ساعة';
    }
    if (diff.inDays == 1) {
      if (lang == 'fr') return 'Hier';
      if (lang == 'en') return 'Yesterday';
      return 'أمس';
    }
    if (lang == 'fr') return 'Il y a ${diff.inDays} j';
    if (lang == 'en') return '${diff.inDays}d ago';
    return 'منذ ${diff.inDays} أيام';
  }
}

import 'package:flutter/material.dart';

/// نظام ترجمة فوري وآمن دون الاعتماد على ملفات مولّدة مسبقاً (يدعم AR/FR/EN مع RTL تلقائي).
class AppStrings {
  const AppStrings(this.lang);

  final String lang;

  static AppStrings of(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode;
    return AppStrings(code == 'fr' || code == 'en' ? code : 'ar');
  }

  bool get isRtl => lang == 'ar';
  String _t(String ar, String fr, String en) =>
      lang == 'fr' ? fr : (lang == 'en' ? en : ar);

  String get appName => _t('سكينة', 'Sakina', 'Sakina');
  String get tagline => _t(
        'رفيقك اليومي للعبادة والقرآن',
        'Votre compagnon quotidien de prière et Coran',
        'Your daily prayer & Quran companion',
      );

  // Navigation tabs (Report p.7, p.17, p.21)
  String get navToday => _t('اليوم', 'Aujourd\'hui', 'Today');
  String get navPrayers => _t('الصلوات', 'Prières', 'Prayers');
  String get navQuran => _t('القرآن', 'Coran', 'Quran');
  String get navCommunity => _t('أمة', 'Communauté', 'Community');
  String get navMore => _t('المزيد', 'Plus', 'More');

  // Prayers
  String get fajr => _t('الفجر', 'Fajr', 'Fajr');
  String get sunrise => _t('الشروق', 'Lever du soleil', 'Sunrise');
  String get dhuhr => _t('الظهر', 'Dhuhr', 'Dhuhr');
  String get asr => _t('العصر', 'Asr', 'Asr');
  String get maghrib => _t('المغرب', 'Maghrib', 'Maghrib');
  String get isha => _t('العشاء', 'Isha', 'Isha');
  String get nowLabel => _t('الآن', 'Maintenant', 'Now');
  String get prayedLabel => _t('صُلّيت', 'Priées', 'Prayed');
  String get markAllPrayed => _t(
        'ضع علامة على كل ما تم الصلاة عليه',
        'Tout marquer comme prié',
        'Mark all prayers as prayed',
      );
  String get todayWord => _t('اليوم', 'Aujourd\'hui', 'Today');

  // Quran
  String get readTab => _t('القراءة', 'Lire', 'Read');
  String get learnTab => _t('التعلم', 'Apprendre', 'Learn');
  String get progressTab => _t('تقدمي', 'Progrès', 'My Progress');
  String get recents => _t('الأخيرة', 'Récents', 'Recents');
  String get surahList => _t('قائمة السور', 'Liste des sourates', 'Surah List');
  String get searchQuran => _t(
        'ابحث عن سورة أو رقم...',
        'Rechercher une sourate...',
        'Search surah name or number...',
      );
  String get viewSurah => _t('السورة', 'Sourate', 'Surah');
  String get viewJuz => _t('الجزء', 'Juz', 'Juz');
  String get viewHizb => _t('الحزب', 'Hizb', 'Hizb');
  String get viewPage => _t('الصفحة', 'Page', 'Page');
  String get themes => _t('السمات', 'Thèmes', 'Themes');
  String get themeModern => _t('عصري', 'Moderne', 'Modern');
  String get themePaper => _t('ورق', 'Papier', 'Paper');
  String get themeDark => _t('داكن', 'Sombre', 'Dark');
  String get dailyReadingGoal => _t('هدف القراءة اليومي', 'Objectif quotidien', 'Daily reading goal');
  String get tajweedGuide => _t('مفتاح التجويد', 'Guide Tajwid', 'Tajweed legend');
  String get toggleTranslation => _t('الترجمة والنطق', 'Traduction & phonétique', 'Translation & transliteration');
  String get bookmarks => _t('الإشارات المرجعية', 'Signets', 'Bookmarks');

  // Qibla
  String get qibla => _t('القبلة', 'Qibla', 'Qibla');
  String get facingMakkah => _t('أنت الآن تواجه مكة', 'Vous faites face à La Mecque', 'You are now facing Makkah');
  String get turnRight => _t('أدر يميناً', 'Tournez à droite', 'Turn right');
  String get turnLeft => _t('أدر يساراً', 'Tournez à gauche', 'Turn left');
  String get calibrateHint => _t(
        'حرّك الهاتف على شكل الرقم 8 للمعايرة وابتعد عن المعادن.',
        'Faites un 8 avec le téléphone pour calibrer la boussole.',
        'Move your phone in a figure-8 to calibrate the compass.',
      );
  String get noCompassSensor => _t(
        'لا يوجد حساس بوصلة في هذا الجهاز — استخدم الزاوية والخريطة.',
        'Pas de boussole détectée — utilisez l\'angle et la carte.',
        'No compass sensor detected — use the bearing angle and map.',
      );

  // Tasbih & Adhkar
  String get tasbih => _t('المسبحة', 'Tasbih', 'Tasbih');
  String get adhkar => _t('الأذكار والأدعية', 'Adhkar & Douas', 'Adhkar & Duas');
  String get tapToCount => _t('المس في أي مكان للعدّ', 'Touchez n\'importe où', 'Tap anywhere to count');
  String get reset => _t('تصفير', 'Réinitialiser', 'Reset');

  // Tracking & Tools
  String get tracking => _t('المتابعة والإحصاءات', 'Suivi & statistiques', 'Tracking & Stats');
  String get calendar => _t('التقويم الهجري', 'Calendrier hégirien', 'Hijri Calendar');
  String get zakat => _t('حاسبة الزكاة', 'Calculateur de Zakat', 'Zakat Calculator');
  String get hajjUmrah => _t('دليل الحج والعمرة', 'Guide Hajj & Omra', 'Hajj & Umrah Guide');
  String get mosquesHalal => _t('المساجد والحلال', 'Mosquées & Halal', 'Mosques & Halal');
  String get settings => _t('الإعدادات', 'Paramètres', 'Settings');
  String get privacyFirst => _t('خصوصيتك أولاً', 'Confidentialité d\'abord', 'Privacy First');
  String get privacyDesc => _t(
        'تُحسَب مواقيت الصلاة والقبلة محلياً داخل جهازك. لا يُرسَل موقعك إلى أي خادم ولا توجد إعلانات أو أدوات تتبّع.',
        'Les horaires et la Qibla sont calculés localement. Votre position ne quitte jamais votre appareil.',
        'Prayer times and Qibla are calculated on-device. Your location never leaves your phone, with zero ads or trackers.',
      );

  // Community
  String get madeDuaForYou => _t('دعوت لك', 'J\'ai invoqué pour toi', 'Made dua for you');
  String get report => _t('إبلاغ', 'Signaler', 'Report');
  String get block => _t('حظر', 'Bloquer', 'Block');
  String get newPost => _t('منشور جديد', 'Nouvelle publication', 'New post');
  String get save => _t('حفظ', 'Enregistrer', 'Save');
  String get cancel => _t('إلغاء', 'Annuler', 'Cancel');
  String get skip => _t('تخطي', 'Passer', 'Skip');
  String get next => _t('التالي', 'Suivant', 'Next');
  String get start => _t('ابدأ الآن', 'Commencer', 'Get Started');
}

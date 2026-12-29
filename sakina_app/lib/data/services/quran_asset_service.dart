import 'dart:convert';
import 'package:flutter/services.dart';
import '../../domain/models/quran_models.dart';

/// محمّل آمن لملفات القرآن الكريم الموثّقة (Tanzil Project).
/// لا يقوم بتوليد أو تعديل أي نص قرآني أبداً (وفق التقرير ص20 وص21).
class QuranAssetService {
  List<SurahMeta>? _cachedMeta;
  Map<int, List<AyahItem>>? _cachedHafsText;
  Map<int, List<AyahItem>>? _cachedWarshText;
  bool _tanzilLoaded = false;

  bool get isTanzilTextAvailable => _tanzilLoaded;

  Future<List<SurahMeta>> loadSurahMetadata() async {
    if (_cachedMeta != null) return _cachedMeta!;
    final raw = await rootBundle.loadString('assets/quran/surahs_meta.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _cachedMeta = list
        .map((e) => SurahMeta.fromJson(e as Map<String, dynamic>))
        .toList();
    return _cachedMeta!;
  }

  /// يحاول تحميل نص Tanzil الموثّق إن أضافه المستخدم في assets/quran/quran_tanzil.json
  /// أو assets/quran/quran_warsh.json لرواية ورش المغاربية.
  Future<List<AyahItem>> loadSurahAyahs(
    int surahNumber, {
    String riwaya = 'hafs',
  }) async {
    if (riwaya == 'warsh') {
      _cachedWarshText ??= await _tryLoadTextAsset('assets/quran/quran_warsh.json');
      final warsh = _cachedWarshText?[surahNumber];
      if (warsh != null && warsh.isNotEmpty) return warsh;
    }

    _cachedHafsText ??= await _tryLoadTextAsset('assets/quran/quran_tanzil.json');
    return _cachedHafsText?[surahNumber] ?? const [];
  }

  Future<Map<int, List<AyahItem>>> _tryLoadTextAsset(String assetPath) async {
    try {
      final raw = await rootBundle.loadString(assetPath);
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final surahs = map['surahs'] as List<dynamic>? ?? const [];
      final result = <int, List<AyahItem>>{};

      for (final s in surahs) {
        final sMap = s as Map<String, dynamic>;
        final sNum = sMap['number'] as int;
        final ayahsJson = sMap['ayahs'] as List<dynamic>? ?? const [];
        result[sNum] = ayahsJson.map((a) {
          final aMap = a as Map<String, dynamic>;
          return AyahItem(
            surahNumber: sNum,
            ayahNumber: aMap['number'] as int,
            text: aMap['text'] as String,
            transliteration: aMap['transliteration'] as String?,
            translation: aMap['translation'] as String?,
          );
        }).toList();
      }

      if (result.isNotEmpty) _tanzilLoaded = true;
      return result;
    } catch (_) {
      return const {};
    }
  }
}

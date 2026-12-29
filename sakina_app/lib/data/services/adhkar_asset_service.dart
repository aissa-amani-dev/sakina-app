import 'dart:convert';
import 'package:flutter/services.dart';
import '../../domain/models/dhikr_models.dart';

class AdhkarBundle {
  const AdhkarBundle({
    required this.notice,
    required this.categories,
    required this.items,
  });

  final String notice;
  final List<AdhkarCategory> categories;
  final List<DhikrItem> items;
}

class AdhkarAssetService {
  AdhkarBundle? _cached;

  Future<AdhkarBundle> load() async {
    if (_cached != null) return _cached!;
    final raw = await rootBundle.loadString('assets/adhkar/adhkar.json');
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final categories = (map['categories'] as List<dynamic>)
        .map((e) => AdhkarCategory.fromJson(e as Map<String, dynamic>))
        .toList();
    final items = (map['items'] as List<dynamic>)
        .map((e) => DhikrItem.fromJson(e as Map<String, dynamic>))
        .toList();
    _cached = AdhkarBundle(
      notice: map['notice'] as String? ?? '',
      categories: categories,
      items: items,
    );
    return _cached!;
  }
}

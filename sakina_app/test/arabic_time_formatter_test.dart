import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_app/core/utils/arabic_time_formatter.dart';

void main() {
  test('Formats natural Arabic countdown without mixing English letters', () {
    expect(
      ArabicTimeFormatter.formatCountdown(
        const Duration(hours: 1, minutes: 33),
        lang: 'ar',
      ),
      'بعد ساعة و33 دقيقة',
    );
    expect(
      ArabicTimeFormatter.formatCountdown(
        const Duration(hours: 2, minutes: 5),
        lang: 'ar',
      ),
      'بعد ساعتين و5 دقائق',
    );
  });

  test('Formats 24h and 12h times consistently', () {
    final dt = DateTime(2026, 9, 24, 16, 36);
    expect(ArabicTimeFormatter.formatTime(dt, use24Hour: true, lang: 'ar'), '16:36');
    expect(ArabicTimeFormatter.formatTime(dt, use24Hour: false, lang: 'ar'), '4:36 م');
  });
}

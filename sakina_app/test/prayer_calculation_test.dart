import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_app/core/constants/calculation_methods.dart';
import 'package:sakina_app/data/services/prayer_calculation_service.dart';
import 'package:sakina_app/domain/models/app_settings.dart';

void main() {
  test('Algeria prayer times are strictly ordered Fajr < Sunrise < Dhuhr < Asr < Maghrib < Isha', () {
    const calc = OfflineAstronomicalPrayerCalculator();
    final times = calc.calculateForDate(
      date: DateTime(2026, 9, 24),
      latitude: 36.7538,
      longitude: 3.0588,
      method: CalculationMethods.algeria,
      madhab: AsrMadhab.standard,
      offsets: const {},
    );

    expect(times.fajr.isBefore(times.sunrise), isTrue);
    expect(times.sunrise.isBefore(times.dhuhr), isTrue);
    expect(times.dhuhr.isBefore(times.asr), isTrue);
    expect(times.asr.isBefore(times.maghrib), isTrue);
    expect(times.maghrib.isBefore(times.isha), isTrue);
  });
}

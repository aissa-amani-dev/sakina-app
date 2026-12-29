enum PrayerId { fajr, sunrise, dhuhr, asr, maghrib, isha }

extension PrayerIdX on PrayerId {
  String get key => name;
  bool get isObligatory => this != PrayerId.sunrise;

  static const List<PrayerId> obligatory = [
    PrayerId.fajr,
    PrayerId.dhuhr,
    PrayerId.asr,
    PrayerId.maghrib,
    PrayerId.isha,
  ];
}

class DailyPrayerTimes {
  const DailyPrayerTimes({
    required this.date,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  final DateTime date;
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;

  DateTime timeFor(PrayerId id) {
    switch (id) {
      case PrayerId.fajr:
        return fajr;
      case PrayerId.sunrise:
        return sunrise;
      case PrayerId.dhuhr:
        return dhuhr;
      case PrayerId.asr:
        return asr;
      case PrayerId.maghrib:
        return maghrib;
      case PrayerId.isha:
        return isha;
    }
  }

  PrayerId currentPrayer(DateTime now) {
    if (now.isBefore(fajr)) return PrayerId.isha;
    if (now.isBefore(dhuhr)) return PrayerId.fajr;
    if (now.isBefore(asr)) return PrayerId.dhuhr;
    if (now.isBefore(maghrib)) return PrayerId.asr;
    if (now.isBefore(isha)) return PrayerId.maghrib;
    return PrayerId.isha;
  }

  PrayerId nextPrayer(DateTime now) {
    if (now.isBefore(fajr)) return PrayerId.fajr;
    if (now.isBefore(dhuhr)) return PrayerId.dhuhr;
    if (now.isBefore(asr)) return PrayerId.asr;
    if (now.isBefore(maghrib)) return PrayerId.maghrib;
    if (now.isBefore(isha)) return PrayerId.isha;
    return PrayerId.fajr; // next day's Fajr
  }

  DateTime nextPrayerTime(DateTime now) {
    final next = nextPrayer(now);
    if (next == PrayerId.fajr && now.isAfter(isha)) {
      return fajr.add(const Duration(days: 1));
    }
    return timeFor(next);
  }
}

class PrayerLogEntry {
  const PrayerLogEntry({
    required this.dateKey,
    required this.prayerKey,
    required this.done,
  });

  final String dateKey; // YYYY-MM-DD
  final String prayerKey;
  final bool done;
}

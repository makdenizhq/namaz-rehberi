import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';

class PrayerService {
  /// Calculates prayer times for a given position
  static PrayerTimes getPrayerTimes(Position position) {
    final coordinates = Coordinates(position.latitude, position.longitude);
    final params = CalculationMethod.turkey.getParameters();
    params.madhab = Madhab.hanafi;

    final date = DateTime.now();
    final prayerTimes = PrayerTimes.today(coordinates, params);

    return prayerTimes;
  }

  /// Formats the prayer name for display
  static String getPrayerName(Prayer prayer) {
    switch (prayer) {
      case Prayer.fajr:
        return 'İmsak';
      case Prayer.sunrise:
        return 'Güneş';
      case Prayer.dhuhr:
        return 'Öğle';
      case Prayer.asr:
        return 'İkindi';
      case Prayer.maghrib:
        return 'Akşam';
      case Prayer.isha:
        return 'Yatsı';
      default:
        return '';
    }
  }

  /// Gets all relevant prayer times for the day
  static Map<String, DateTime> getAllPrayerTimes(Position position) {
    final times = getPrayerTimes(position);
    return {
      'İmsak': times.fajr,
      'Güneş': times.sunrise,
      'Öğle': times.dhuhr,
      'İkindi': times.asr,
      'Akşam': times.maghrib,
      'Yatsı': times.isha,
    };
  }
}

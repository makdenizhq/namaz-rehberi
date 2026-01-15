import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'alarm_service.dart';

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

  static Future<void> scheduleDailyAlarms(Position position) async {
    final prayerTimes = getPrayerTimes(position);
    final prefs = await SharedPreferences.getInstance();
    final preReminder = prefs.getBool('pre_reminder') ?? false;

    final prayers = [Prayer.fajr, Prayer.dhuhr, Prayer.asr, Prayer.maghrib, Prayer.isha];

    for (var i = 0; i < prayers.length; i++) {
      final prayer = prayers[i];
      final time = prayerTimes.timeForPrayer(prayer);
      if (time == null) continue;

      // Schedule main Ezan
      await AlarmService.scheduleAlarm(i, time);

      // Schedule pre-reminder (15 mins before)
      if (preReminder) {
        final preTime = time.subtract(const Duration(minutes: 15));
        if (preTime.isAfter(DateTime.now())) {
          await AlarmService.scheduleAlarm(i + 100, preTime);
        }
      }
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

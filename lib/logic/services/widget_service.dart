import 'package:home_widget/home_widget.dart';
import 'package:adhan/adhan.dart';
import 'prayer_service.dart';

class WidgetService {
  static const String _groupId = 'group.com.namazrehberi.widget';
  static const String _androidWidgetName = 'PrayerWidget';

  static Future<void> updateWidget(PrayerTimes prayerTimes) async {
    final next = prayerTimes.nextPrayer();
    final nextName = PrayerService.getPrayerName(next);
    final nextTime = prayerTimes.timeForPrayer(next);

    if (nextTime != null) {
      final timeStr = "${nextTime.hour.toString().padLeft(2, '0')}:${nextTime.minute.toString().padLeft(2, '0')}";
      
      await HomeWidget.saveWidgetData<String>('next_prayer_name', nextName);
      await HomeWidget.saveWidgetData<String>('next_prayer_time', timeStr);
      
      await HomeWidget.updateWidget(
        name: _androidWidgetName,
        iOSName: 'PrayerWidget',
      );
    }
  }
}

import 'dart:isolate';
import 'dart:ui';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_service.dart';

class AlarmService {
  static const String _alarmName = 'ezan_alarm';
  static const int _alarmId = 0X123;

  /// Initializes the Alarm Manager
  static Future<void> init() async {
    await AndroidAlarmManager.initialize();
  }

  /// Callback function that runs in a background isolate
  @pragma('vm:entry-point')
  static Future<void> playEzan(int id) async {
    final player = AudioPlayer();
    final prefs = await SharedPreferences.getInstance();
    final makam = prefs.getString('ezan_makam') ?? 'Rast';
    
    // Show motivational notification
    await NotificationService.showPrayerNotification(
      id: id,
      title: 'Vakit Geldi',
      body: 'Huzura davetlisiniz ($makam Makamı). Namaz uykudan hayırlıdır.',
      payload: 'Günün Vakti', 
    );

    // Play Ezan with selected makam
    // Assuming assets/audio/ezan_rast.mp3 etc. exist
    String audioPath = 'audio/ezan_${makam.toLowerCase()}.mp3';
    await player.play(AssetSource(audioPath));

    // Wait for Ezan to finish, then play Ezan Duası
    player.onPlayerComplete.listen((event) async {
      await player.play(AssetSource('audio/ezan_duasi.mp3'));
      
      // Delay 2 minutes...
      await Future.delayed(const Duration(minutes: 2));
      await player.play(AssetSource('audio/invitation.mp3'));
    });
  }

  /// Schedules the next ezan alarm
  static Future<void> scheduleAlarm(int id, DateTime time) async {
    await AndroidAlarmManager.oneShotAt(
      time,
      id,
      playEzan,
      exact: true,
      wakeup: true,
      allowWhileIdle: true,
    );
  }

  /// Cancels any existing alarms
  static Future<void> cancelAlarms() async {
    await AndroidAlarmManager.cancel(_alarmId);
  }
}

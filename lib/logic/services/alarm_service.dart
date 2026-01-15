import 'dart:isolate';
import 'dart:ui';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:audioplayers/audioplayers.dart';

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
    
    // Show motivational notification
    await NotificationService.showPrayerNotification(
      id: id,
      title: 'Vakit Geldi',
      body: 'Huzura davetlisiniz. Namaz uykudan hayırlıdır.',
      payload: 'Öğle', // Payload for navigation
    );

    // Play Ezan
    await player.play(AssetSource('audio/ezan.mp3'));

    // Wait for Ezan to finish, then play Ezan Duası
    player.onPlayerComplete.listen((event) async {
      await player.play(AssetSource('audio/ezan_duasi.mp3'));
      
      // Delay 2 minutes after Ezan Duası
      await Future.delayed(const Duration(minutes: 2));
      
      // Play Invitation Message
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

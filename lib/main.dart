import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/namaz_guidance_screen.dart';
import 'logic/services/notification_service.dart';
import 'logic/services/alarm_service.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:provider/provider.dart';
import 'logic/providers/quiz_provider.dart';
import 'logic/providers/settings_provider.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('tr_TR', null);
  
  await NotificationService.init();
  await AlarmService.init();

  NotificationService.onNotificationClick = (payload) {
    navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (context) => NamazGuidanceScreen(prayerName: payload),
      ),
    );
  };

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => QuizProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: const SmartImamApp(),
    ),
  );
}

class SmartImamApp extends StatelessWidget {
  const SmartImamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'NAMAZ REHBERİ',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const HomeScreen(),
    );
  }
}

import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import 'qibla_screen.dart';
import 'prayer_times_screen.dart';
import 'ar_qibla_screen.dart';
import 'achievements_screen.dart';
import 'dashboard_screen.dart';
import '../widgets/prayer_times_widget.dart';
import 'calendar_screen.dart';
import 'surah_list_screen.dart';
import 'quiz_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SMART IMAM'),
      ),
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24.0),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.darkGreen, AppColors.background],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const PrayerTimesWidget(),
            const SizedBox(height: 32),
            gridMenu(context),
          ],
        ),
      ),
    );
  }

  Widget gridMenu(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      children: [
        menuItem(context, Icons.explore, 'Pusula'),
        menuItem(context, Icons.bar_chart, 'İstatistikler'),
        menuItem(context, Icons.emoji_events, 'Başarılar'),
        menuItem(context, Icons.view_in_ar, 'AR Kıble'),
        menuItem(context, Icons.calendar_month, 'Takvim'),
        menuItem(context, Icons.menu_book, 'Sureler'),
        menuItem(context, Icons.quiz, 'Yarışma'),
      ],
    );
  }

  Widget menuItem(BuildContext context, IconData icon, String label) {
    return InkWell(
      onTap: () {
        if (label == 'Pusula') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const QiblaScreen()),
          );
        } else if (label == 'İstatistikler') {
           Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const DashboardScreen()),
          );
        } else if (label == 'Başarılar') {
           Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AchievementsScreen()),
          );
        } else if (label == 'AR Kıble') {
           Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ArQiblaScreen()),
          );
        } else if (label == 'Takvim') {
           Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CalendarScreen()),
          );
        } else if (label == 'Sureler') {
           Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const SurahListScreen()),
          );
        } else if (label == 'Yarışma') {
           Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const QuizScreen()),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primaryGold.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.primaryGold, size: 32),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.primaryGold,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../logic/services/streak_service.dart';
import '../../data/datasources/database_service.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  int currentStreak = 0;
  int totalScore = 0;
  List<Achievement>? achievements;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final streak = await StreakService.calculateCurrentStreak();
    final badges = await StreakService.getAchievements();
    final score = await DatabaseService.getTotalScore();
    setState(() {
      currentStreak = streak;
      achievements = badges;
      totalScore = score;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('BAŞARILAR'),
        backgroundColor: Colors.transparent,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
          : _buildContent(),
    );
  }

  Widget _buildContent() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.darkGreen, AppColors.background],
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildStreakCard(),
          const SizedBox(height: 32),
          Text(
            'Rozetlerin',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          _buildAchievementList(),
        ],
      ),
    );
  }

  Widget _buildStreakCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryGold.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          const Icon(Icons.fireplace, color: Colors.orange, size: 64),
          const SizedBox(height: 8),
          Text(
            '$currentStreak GÜN',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryGold,
            ),
          ),
          const Text(
            'Kesintisiz Namaz Zinciri',
            style: TextStyle(color: Colors.white70),
          ),
          const Divider(color: Colors.white12, height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.stars, color: AppColors.primaryGold, size: 24),
              const SizedBox(width: 8),
              Text(
                '$totalScore Toplam Puan',
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementList() {
    return Column(
      children: achievements!.map((a) {
        return Card(
          color: a.isUnlocked ? AppColors.primaryGreen.withOpacity(0.3) : AppColors.surface.withOpacity(0.5),
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Text(a.icon, style: const TextStyle(fontSize: 32)),
            title: Text(
              a.title,
              style: TextStyle(
                color: a.isUnlocked ? Colors.white : Colors.white38,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              a.description,
              style: TextStyle(color: a.isUnlocked ? Colors.white70 : Colors.white24),
            ),
            trailing: Icon(
              a.isUnlocked ? Icons.check_circle : Icons.lock_outline,
              color: a.isUnlocked ? AppColors.primaryGold : Colors.white24,
            ),
          ),
        );
      }).toList(),
    );
  }
}

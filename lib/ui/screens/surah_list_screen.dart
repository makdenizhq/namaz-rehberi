import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/surah.dart';
import 'surah_detail_screen.dart';

class SurahListScreen extends StatelessWidget {
  const SurahListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final surahs = SurahData.getSurahs();
    
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('SURELER VE MUCİZELER'),
        backgroundColor: Colors.transparent,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.darkGreen, AppColors.background],
          ),
        ),
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: surahs.length,
          itemBuilder: (context, index) {
            final surah = surahs[index];
            return Card(
              color: AppColors.surface,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primaryGold,
                  child: Text(surah.order, style: const TextStyle(color: AppColors.darkGreen, fontWeight: FontWeight.bold)),
                ),
                title: Text(surah.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                subtitle: Text(surah.meaning, style: const TextStyle(color: Colors.white70)),
                trailing: const Icon(Icons.chevron_right, color: AppColors.primaryGold),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SurahDetailScreen(surah: surah),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

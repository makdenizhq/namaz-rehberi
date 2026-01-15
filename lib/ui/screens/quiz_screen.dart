import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../logic/providers/quiz_provider.dart';

class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('HAFTALIK YARIŞMA'),
        backgroundColor: Colors.transparent,
      ),
      body: Consumer<QuizProvider>(
        builder: (context, provider, child) {
          if (provider.isFinished) {
            return _buildResultScreen(context, provider);
          }

          final question = provider.questions[provider.currentIndex];
          
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LinearProgressIndicator(
                  value: (provider.currentIndex + 1) / provider.questions.length,
                  backgroundColor: Colors.white24,
                  color: AppColors.primaryGold,
                ),
                const SizedBox(height: 32),
                Text(
                  'Soru ${provider.currentIndex + 1}/${provider.questions.length}',
                  style: const TextStyle(color: AppColors.primaryGold, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Text(
                  question.question,
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 32),
                ...List.generate(question.options.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: ElevatedButton(
                      onPressed: () => _handleAnswer(context, provider, index),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.surface,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(20),
                        alignment: Alignment.centerLeft,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: Border.all(color: AppColors.primaryGold.withOpacity(0.3)),
                        ),
                      ),
                      child: Text(question.options[index], style: const TextStyle(fontSize: 18)),
                    ),
                  );
                }),
                const Spacer(),
                _buildHintButton(context, question.hint),
              ],
            ),
          );
        },
      ),
    );
  }

  void _handleAnswer(BuildContext context, QuizProvider provider, int index) {
    final question = provider.questions[provider.currentIndex];
    final isCorrect = index == question.correctIndex;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      builder: (context) => Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: isCorrect ? Colors.green.shade900 : Colors.red.shade900,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isCorrect ? Icons.check_circle : Icons.cancel,
              color: Colors.white,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              isCorrect ? 'DOĞRU CEVAP!' : 'YANLIŞ CEVAP',
              style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              'Biliyor muydunuz?\n${question.rationale}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                provider.answerQuestion(index);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: isCorrect ? Colors.green.shade900 : Colors.red.shade900,
                padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 12),
              ),
              child: const Text('SIRADAKİ', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHintButton(BuildContext context, String hint) {
    return Center(
      child: TextButton.icon(
        icon: const Icon(Icons.lightbulb_outline, color: AppColors.primaryGold),
        label: const Text('İpucu Al', style: TextStyle(color: AppColors.primaryGold)),
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(hint),
              backgroundColor: AppColors.primaryGreen,
            ),
          );
        },
      ),
    );
  }

  Widget _buildResultScreen(BuildContext context, QuizProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.emoji_events, color: AppColors.primaryGold, size: 100),
          const SizedBox(height: 32),
          const Text(
            'Yarışma Bitti!',
            style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Text(
            'Toplam Puan: ${provider.score}',
            style: const TextStyle(color: AppColors.primaryGold, fontSize: 24),
          ),
          const SizedBox(height: 8),
          const Text(
            'Puanların Namaz Zinciri sistemine eklendi.',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 48),
          ElevatedButton(
            onPressed: () {
              provider.reset();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGold,
              foregroundColor: AppColors.darkGreen,
              padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
            ),
            child: const Text('ANA SAYFAYA DÖN', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

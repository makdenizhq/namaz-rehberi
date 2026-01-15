import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_colors.dart';
import '../../data/datasources/database_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, int> weeklyStats = {};
  Map<String, int> monthlyStats = {};
  bool isLoading = true;
  bool showMonthly = false;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final week = await DatabaseService.getStats(const Duration(days: 7));
    final month = await DatabaseService.getStats(const Duration(days: 30));
    setState(() {
      weeklyStats = week;
      monthlyStats = month;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('İSTATİSTİKLER'),
        backgroundColor: Colors.transparent,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
          : _buildContent(),
    );
  }

  Widget _buildContent() {
    final stats = showMonthly ? monthlyStats : weeklyStats;
    
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.darkGreen, AppColors.background],
        ),
      ),
      child: Column(
        children: [
          _buildToggle(),
          const SizedBox(height: 32),
          _buildChart(stats),
          const SizedBox(height: 32),
          _buildSummary(stats),
        ],
      ),
    );
  }

  Widget _buildToggle() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ChoiceChip(
            label: const Text('Haftalık'),
            selected: !showMonthly,
            onSelected: (val) => setState(() => showMonthly = !val),
            selectedColor: AppColors.primaryGold,
            labelStyle: TextStyle(color: !showMonthly ? AppColors.darkGreen : Colors.white),
          ),
          const SizedBox(width: 16),
          ChoiceChip(
            label: const Text('Aylık'),
            selected: showMonthly,
            onSelected: (val) => setState(() => showMonthly = val),
            selectedColor: AppColors.primaryGold,
            labelStyle: TextStyle(color: showMonthly ? AppColors.darkGreen : Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(Map<String, int> stats) {
    if (stats.isEmpty) {
      return const Expanded(child: Center(child: Text('Henüz veri yok.', style: TextStyle(color: Colors.white70))));
    }

    final prayerNames = ['Sabah', 'Öğle', 'İkindi', 'Akşam', 'Yatsı'];
    
    return Container(
      height: 300,
      padding: const EdgeInsets.all(24),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: (stats.values.isEmpty ? 0 : stats.values.reduce((a, b) => a > b ? a : b) + 2).toDouble(),
          barTouchData: BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  int index = value.toInt();
                  if (index >= 0 && index < prayerNames.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        prayerNames[index].substring(0, 1),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(prayerNames.length, (i) {
            String name = prayerNames[i];
            int count = stats.entries
                .where((e) => e.key.contains(name))
                .map((e) => e.value)
                .fold(0, (a, b) => a + b);
                
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: count.toDouble(),
                  color: AppColors.primaryGold,
                  width: 22,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildSummary(Map<String, int> stats) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Özet Veriler',
              style: TextStyle(fontSize: 20, color: AppColors.primaryGold, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...stats.entries.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(e.key, style: const TextStyle(color: Colors.white, fontSize: 16)),
                      Text('${e.value} Vakit', style: const TextStyle(color: Colors.white70, fontSize: 16)),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

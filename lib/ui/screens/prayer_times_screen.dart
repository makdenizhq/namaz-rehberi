import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import '../../logic/services/prayer_service.dart';
import '../../core/theme/app_colors.dart';

class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  Map<String, DateTime>? prayerTimes;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadPrayerTimes();
  }

  Future<void> _loadPrayerTimes() async {
    try {
      Position position = await Geolocator.getCurrentPosition();
      setState(() {
        prayerTimes = PrayerService.getAllPrayerTimes(position);
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Konum alınamadı: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('NAMAZ VAKİTLERİ'),
        backgroundColor: Colors.transparent,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
          : errorMessage != null
              ? Center(child: Text(errorMessage!, style: const TextStyle(color: Colors.white)))
              : _buildTimesList(),
    );
  }

  Widget _buildTimesList() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.darkGreen, AppColors.background],
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: prayerTimes!.entries.map((entry) {
          final isNext = _isNextPrayer(entry.value);
          return Card(
            color: isNext ? AppColors.primaryGreen.withOpacity(0.5) : AppColors.surface,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: isNext ? AppColors.primaryGold : Colors.transparent,
                width: 1,
              ),
            ),
            child: ListTile(
              leading: Icon(
                _getPrayerIcon(entry.key),
                color: AppColors.primaryGold,
              ),
              title: Text(
                entry.key,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              trailing: Text(
                DateFormat('HH:mm').format(entry.value),
                style: TextStyle(
                  color: AppColors.primaryGold,
                  fontSize: 18,
                  fontWeight: isNext ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  bool _isNextPrayer(DateTime prayerTime) {
    final now = DateTime.now();
    // Simplified logic: find the first prayer after now
    return prayerTime.isAfter(now);
  }

  IconData _getPrayerIcon(String name) {
    switch (name) {
      case 'İmsak': return Icons.nightlight_round;
      case 'Güneş': return Icons.wb_sunny_outlined;
      case 'Öğle': return Icons.wb_sunny;
      case 'İkindi': return Icons.wb_twilight;
      case 'Akşam': return Icons.nights_stay_outlined;
      case 'Yatsı': return Icons.nights_stay;
      default: return Icons.access_time;
    }
  }
}

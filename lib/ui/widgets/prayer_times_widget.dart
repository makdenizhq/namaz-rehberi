import 'dart:async';
import 'package:flutter/material.dart';
import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/theme/app_colors.dart';
import '../../logic/services/prayer_service.dart';
import '../../logic/services/qibla_service.dart';

class PrayerTimesWidget extends StatefulWidget {
  const PrayerTimesWidget({super.key});

  @override
  State<PrayerTimesWidget> createState() => _PrayerTimesWidgetState();
}

class _PrayerTimesWidgetState extends State<PrayerTimesWidget> {
  Position? _position;
  PrayerTimes? _prayerTimes;
  Timer? _timer;
  double _progress = 0.0;
  String _timeRemaining = "";

  @override
  void initState() {
    super.initState();
    _initLocation();
    _startTimer();
  }

import '../../logic/services/widget_service.dart';

// Inside _PrayerTimesWidgetState
  Future<void> _initLocation() async {
    try {
      final pos = await QiblaService.getCurrentLocation();
      setState(() {
        _position = pos;
        _prayerTimes = PrayerService.getPrayerTimes(pos);
      });
      if (_prayerTimes != null) {
        WidgetService.updateWidget(_prayerTimes!);
      }
      _calculateProgress();
    } catch (e) {
      debugPrint("Widget location error: $e");
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (_prayerTimes != null) {
        _calculateProgress();
      }
    });
  }

  void _calculateProgress() {
    if (_prayerTimes == null) return;
    final now = DateTime.now();
    final next = _prayerTimes!.nextPrayer();
    final current = _prayerTimes!.currentPrayer();
    
    DateTime nextTime = _prayerTimes!.timeForPrayer(next) ?? now;
    DateTime currentTime = _prayerTimes!.timeForPrayer(current) ?? now;

    if (nextTime.isAfter(currentTime)) {
      final total = nextTime.difference(currentTime).inSeconds;
      final elapsed = now.difference(currentTime).inSeconds;
      setState(() {
        _progress = (elapsed / total).clamp(0.0, 1.0);
        final remaining = nextTime.difference(now);
        _timeRemaining = "${remaining.inHours}sa ${remaining.inMinutes.remainder(60)}dk";
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_prayerTimes == null) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primaryGold));
    }

    final current = _prayerTimes!.currentPrayer();
    final next = _prayerTimes!.nextPrayer();
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: _getDynamicGradient(current),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sıradaki: ${PrayerService.getPrayerName(next)}',
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Kalan Süre: $_timeRemaining',
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
              const Icon(Icons.access_time, color: Colors.white, size: 28),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: _progress,
              backgroundColor: Colors.white24,
              color: AppColors.primaryGold,
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 20),
          _buildPrayerRow(),
        ],
      ),
    );
  }

  Widget _buildPrayerRow() {
    final prayers = [Prayer.fajr, Prayer.sunrise, Prayer.dhuhr, Prayer.asr, Prayer.maghrib, Prayer.isha];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: prayers.map((p) {
        final isCurrent = _prayerTimes!.currentPrayer() == p;
        return Column(
          children: [
            Text(
              PrayerService.getPrayerName(p).substring(0, 1),
              style: TextStyle(
                color: isCurrent ? AppColors.primaryGold : Colors.white60,
                fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCurrent ? AppColors.primaryGold : Colors.transparent,
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  LinearGradient _getDynamicGradient(Prayer current) {
    switch (current) {
      case Prayer.fajr:
        return const LinearGradient(
          colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case Prayer.sunrise:
      case Prayer.dhuhr:
        return const LinearGradient(
          colors: [Color(0xFF2980B9), Color(0xFF6DD5FA), Color(0xFFFFFFFF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case Prayer.asr:
        return const LinearGradient(
          colors: [Color(0xFFFDC830), Color(0xFFF37335)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case Prayer.maghrib:
        return const LinearGradient(
          colors: [Color(0xFF4B0082), Color(0xFF8B0000), Color(0xFFFF4500)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case Prayer.isha:
      default:
        return const LinearGradient(
          colors: [Color(0xFF000000), Color(0xFF434343)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
    }
  }
}

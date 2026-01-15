import 'dart:async';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../logic/services/hijri_service.dart';
import '../../logic/services/prayer_service.dart';
import '../../logic/services/qibla_service.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Position? _currentPosition;

  // Imsakiye data
  DateTime? sahurTime;
  DateTime? iftarTime;
  String sahurCountdown = "";
  String iftarCountdown = "";
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _selectedDay = _focusedDay;
    _initLocationAndTimes();
    _startTimer();
  }

  Future<void> _initLocationAndTimes() async {
    try {
      Position position = await QiblaService.getCurrentLocation();
      setState(() {
        _currentPosition = position;
      });
      _updateImsakiye();
    } catch (e) {
      debugPrint("Konum alınamadı: $e");
    }
  }

  void _updateImsakiye() {
    if (_currentPosition == null) return;
    
    final times = PrayerService.getPrayerTimes(_currentPosition!);
    setState(() {
      sahurTime = times.fajr;
      iftarTime = times.maghrib;
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (sahurTime != null && iftarTime != null) {
        _calculateCountdowns();
      }
    });
  }

  void _calculateCountdowns() {
    final now = DateTime.now();
    
    // Sahur Countdown
    Duration sahurDiff = sahurTime!.difference(now);
    if (sahurDiff.isNegative) {
      // If past today's sahur, we realistically mean tomorrow's, 
      // but for demo we just show empty or "Geçti"
      sahurCountdown = "Başladı";
    } else {
      sahurCountdown = _formatDuration(sahurDiff);
    }

    // Iftar Countdown
    Duration iftarDiff = iftarTime!.difference(now);
    if (iftarDiff.isNegative) {
      iftarCountdown = "İftar Vakti";
    } else {
      iftarCountdown = _formatDuration(iftarDiff);
    }

    if (mounted) setState(() {});
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    return "${twoDigits(d.inHours)}:${twoDigits(d.inMinutes.remainder(60))}:${twoDigits(d.inSeconds.remainder(60))}";
  }

  @override
  void dispose() {
    _tabController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('TAKTAK & İMSAKİYE'),
        backgroundColor: Colors.transparent,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primaryGold,
          labelColor: AppColors.primaryGold,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: "Dini Günler"),
            Tab(text: "İmsakiye"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCalendarTab(),
          _buildImsakiyeTab(),
        ],
      ),
    );
  }

  Widget _buildCalendarTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
              _showReligiousInfo(selectedDay);
            },
            calendarStyle: const CalendarStyle(
              todayDecoration: BoxDecoration(color: AppColors.primaryGreen, shape: BoxShape.circle),
              selectedDecoration: BoxDecoration(color: AppColors.primaryGold, shape: BoxShape.circle),
              selectedTextStyle: TextStyle(color: AppColors.darkGreen, fontWeight: FontWeight.bold),
              defaultTextStyle: TextStyle(color: Colors.white),
              weekendTextStyle: TextStyle(color: Colors.redAccent),
            ),
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
              titleTextStyle: TextStyle(color: AppColors.primaryGold, fontSize: 18),
              leftChevronIcon: Icon(Icons.chevron_left, color: AppColors.primaryGold),
              rightChevronIcon: Icon(Icons.chevron_right, color: AppColors.primaryGold),
            ),
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, date, events) {
                final relDay = HijriService.getReligiousDay(date);
                if (relDay != null) {
                  return Positioned(
                    right: 1,
                    bottom: 1,
                    child: Text(relDay.icon, style: const TextStyle(fontSize: 12)),
                  );
                }
                return null;
              },
              defaultBuilder: (context, day, focusedDay) {
                return _buildDayCell(day, Colors.white);
              },
               weekendBuilder: (context, day, focusedDay) {
                return _buildDayCell(day, Colors.redAccent);
              },
            ),
          ),
          const SizedBox(height: 24),
          _buildSelectedDayInfo(),
        ],
      ),
    );
  }

  Widget _buildDayCell(DateTime day, Color textColor) {
    return Container(
      margin: const EdgeInsets.all(4),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("${day.day}", style: TextStyle(color: textColor)),
          const SizedBox(height: 2),
          // Hijri day indicator
          // (Requires a smaller font)
        ],
      ),
    );
  }

  Widget _buildSelectedDayInfo() {
    if (_selectedDay == null) return const SizedBox();
    final hijriStr = HijriService.getHijriDate(_selectedDay!);
    final relDay = HijriService.getReligiousDay(_selectedDay!);

    return Container(
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryGold.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            DateFormat('d MMMM yyyy', 'tr_TR').format(_selectedDay!),
            style: const TextStyle(color: AppColors.primaryGold, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(hijriStr, style: const TextStyle(color: Colors.white70, fontSize: 16)),
          if (relDay != null) ...[
            const Divider(color: Colors.white24, height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(relDay.icon, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 12),
                Text(relDay.name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showReligiousInfo(DateTime date) {
    final relDay = HijriService.getReligiousDay(date);
    if (relDay != null) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(relDay.name, style: const TextStyle(color: AppColors.primaryGold)),
          content: Text(relDay.description, style: const TextStyle(color: Colors.white)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('KAPAT', style: TextStyle(color: AppColors.primaryGold)),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildImsakiyeTab() {
    if (_currentPosition == null) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primaryGold));
    }

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _buildCountdownCard("İFTAR", iftarCountdown, Icons.wb_twilight, Colors.orange),
          const SizedBox(height: 24),
          _buildCountdownCard("SAHUR", sahurCountdown, Icons.nights_stay, Colors.blueAccent),
          const spacer(),
          _buildImsakiyeList(),
        ],
      ),
    );
  }

  Widget _buildCountdownCard(String title, String time, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              Text(time, style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 2)),
            ],
          ),
          Icon(icon, color: color, size: 48),
        ],
      ),
    );
  }

  Widget _buildImsakiyeList() {
    // Show a simplified list of prayer times for today
    final times = PrayerService.getAllPrayerTimes(_currentPosition!);
    return Expanded(
      child: ListView(
        shrinkWrap: true,
        children: times.entries.map((e) {
          return ListTile(
            title: Text(e.key, style: const TextStyle(color: Colors.white)),
            trailing: Text(
              DateFormat('HH:mm').format(e.value),
              style: const TextStyle(color: AppColors.primaryGold, fontWeight: FontWeight.bold),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class spacer extends StatelessWidget {
  const spacer({super.key});
  @override
  Widget build(BuildContext context) => const SizedBox(height: 32);
}

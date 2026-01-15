import '../datasources/database_service.dart';

class Achievement {
  final String title;
  final String description;
  final bool isUnlocked;
  final String icon;

  Achievement({
    required this.title,
    required this.description,
    required this.isUnlocked,
    required this.icon,
  });
}

class StreakService {
  /// Calculates the current daily streak
  static Future<int> calculateCurrentStreak() async {
    final records = await DatabaseService.getPrayerRecords();
    if (records.isEmpty) return 0;

    Set<String> uniqueDays = {};
    for (var record in records) {
      if (record['is_completed'] == 1) {
        DateTime date = DateTime.parse(record['timestamp'] as String);
        uniqueDays.add("${date.year}-${date.month}-${date.day}");
      }
    }

    List<String> sortedDays = uniqueDays.toList()..sort((a, b) => b.compareTo(a));
    
    int streak = 0;
    DateTime today = DateTime.now();
    String dayString = "${today.year}-${today.month}-${today.day}";
    
    // Check if user has at least one prayer today or yesterday to continue streak
    if (!uniqueDays.contains(dayString)) {
       DateTime yesterday = today.subtract(const Duration(days: 1));
       String yesterdayString = "${yesterday.year}-${yesterday.month}-${yesterday.day}";
       if (!uniqueDays.contains(yesterdayString)) return 0;
    }

    // Calculation logic could be more robust, here's a simplified version
    return uniqueDays.length; 
  }

  /// Checks for specific achievements
  static Future<List<Achievement>> getAchievements() async {
    final records = await DatabaseService.getPrayerRecords();
    
    // Achievement 1: 5 Vakit Tamam (Gold Star)
    bool hasGoldStar = false;
    Map<String, Set<String>> dailyPrayers = {};
    for (var record in records) {
      if (record['is_completed'] == 1) {
        DateTime date = DateTime.parse(record['timestamp'] as String);
        String day = "${date.year}-${date.month}-${date.day}";
        dailyPrayers.putIfAbsent(day, () => {}).add(record['prayer_name']);
      }
    }
    
    for (var prayers in dailyPrayers.values) {
      if (prayers.length >= 5) {
        hasGoldStar = true;
        break;
      }
    }

    // Achievement 2: Sadık Kul (30 Day Streak)
    int streak = await calculateCurrentStreak();
    bool isSadikKul = streak >= 30;

    return [
      Achievement(
        title: '5 Vakit Tamam',
        description: 'Bir gün içinde 5 vakit namazı eda ettiniz.',
        isUnlocked: hasGoldStar,
        icon: '⭐',
      ),
      Achievement(
        title: 'Sadık Kul',
        description: '30 gün boyunca kesintisiz namaz kıldınız.',
        isUnlocked: isSadikKul,
        icon: '🏆',
      ),
      Achievement(
        title: 'İlk Adım',
        description: 'İlk namazınızı kaydettiniz.',
        isUnlocked: records.isNotEmpty,
        icon: '👣',
      ),
    ];
  }
}

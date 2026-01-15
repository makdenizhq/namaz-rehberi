import 'package:hijri/hijri_calendar.dart';

class ReligiousDay {
  final String name;
  final String description;
  final String icon;

  ReligiousDay({required this.name, required this.description, required this.icon});
}

class HijriService {
  static String getHijriDate(DateTime date) {
    var hDate = HijriCalendar.fromDate(date);
    return "${hDate.hDay} ${hDate.longMonthName} ${hDate.hYear}";
  }

  static ReligiousDay? getReligiousDay(DateTime date) {
    var hDate = HijriCalendar.fromDate(date);
    
    // Ramadan
    if (hDate.hMonth == 9 && hDate.hDay == 1) {
      return ReligiousDay(
        name: "Ramazan Başlangıcı",
        description: "Mübarek Ramazan ayının ilk günü.",
        icon: "🌙",
      );
    }
    
    // Kadir Gecesi (Approx 27th Ramadan)
    if (hDate.hMonth == 9 && hDate.hDay == 27) {
      return ReligiousDay(
        name: "Kadir Gecesi",
        description: "Bin aydan daha hayırlı olan Kadir Gecesi.",
        icon: "✨",
      );
    }

    // Ramadan Feast (1st Shawwal)
    if (hDate.hMonth == 10 && hDate.hDay == 1) {
      return ReligiousDay(
        name: "Ramazan Bayramı 1. Gün",
        description: "Mübarek Ramazan Bayramı.",
        icon: "🍬",
      );
    }

    // Sacrifice Feast (10th Dhu al-Hijjah)
    if (hDate.hMonth == 12 && hDate.hDay == 10) {
      return ReligiousDay(
        name: "Kurban Bayramı 1. Gün",
        description: "Mübarek Kurban Bayramı.",
        icon: "🐑",
      );
    }

    // Mevlid Kandili (12th Rabi' al-awwal)
    if (hDate.hMonth == 3 && hDate.hDay == 12) {
      return ReligiousDay(
        name: "Mevlid Kandili",
        description: "Peygamber Efendimiz'in (SAV) dünyaya teşrifleri.",
        icon: "🌸",
      );
    }

    // Friday check
    if (date.weekday == DateTime.friday) {
      return ReligiousDay(
        name: "Cuma Günü",
        description: "Müminlerin bayramı olan Cuma günü.",
        icon: "🕌",
      );
    }

    return null;
  }
}

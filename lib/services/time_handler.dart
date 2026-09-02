import 'package:intl/intl.dart';

class TimeHandler {
  final String date;
  TimeHandler({required this.date});
  String get regularFormat {
    final DateTime parsed = DateTime.parse(date);
    final year = parsed.year;
    final month = parsed.month;
    final day = parsed.day;
    final hour = (parsed.hour - 12).abs().toString().padLeft(2, "0");
    final minute = parsed.minute.toString().padLeft(2, "0");
    final tod = parsed.hour > 12 ? "م" : "ص";
    return "$tod $hour:$minute $year/$month/$day";
  }

  String get shortFormat {
    final DateTime parsed = DateTime.parse(date);
    final year = parsed.year;
    final month = parsed.month;
    final day = parsed.day;
    return "$year/$month/$day";
  }

  String get arabicDayFormat {
    final target = DateTime.tryParse(date.split(' ')[0]);
    if (target == null) {
      return 'غ/م';
    } // الثلاثاء 7 يونيو 2025
    final formatter = DateFormat('EEEE d MMMM y', 'ar_EG');
    return formatter.format(target);
  }
}

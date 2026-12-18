import 'package:intl/intl.dart';

class Formatters {
  static String rupee(num amount) {
    final intVal = amount.round();
    return amount == intVal ? '₹$intVal' : '₹${amount.toStringAsFixed(2)}';
  }

  static String duration(int mins) {
    if (mins < 60) return '$mins min';
    final hours = mins ~/ 60;
    final rem = mins % 60;
    return rem == 0 ? '${hours}h' : '${hours}h ${rem}m';
  }

  static String apiDate(DateTime dt) => DateFormat('yyyy-MM-dd').format(dt);
  static String shortDayLabel(DateTime dt) => DateFormat('EEE').format(dt);
  static String shortDateLabel(DateTime dt) => DateFormat('d MMM').format(dt);

  static String displayDate(String yyyyMmDd) {
    try {
      final dt = DateFormat('yyyy-MM-dd').parse(yyyyMmDd);
      return DateFormat('EEE, d MMM yyyy').format(dt);
    } catch (_) {
      return yyyyMmDd;
    }
  }
}

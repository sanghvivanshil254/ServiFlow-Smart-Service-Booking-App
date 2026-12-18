import 'package:intl/intl.dart';

class Formatters {
  /// Current date and time in IST (`Asia/Kolkata`) to match backend validation.
  static DateTime istNow() =>
      DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 30));

  /// Current calendar date in IST (`Asia/Kolkata`) to match backend validation.
  static DateTime istToday() {
    final ist = istNow();
    return DateTime(ist.year, ist.month, ist.day);
  }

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

  static String shortDayLabel(DateTime dt, [String? locale]) =>
      DateFormat('EEE', locale).format(dt);

  static String shortDateLabel(DateTime dt, [String? locale]) =>
      DateFormat('d MMM', locale).format(dt);

  static String monthYearLabel(DateTime dt, [String? locale]) =>
      DateFormat('MMM yyyy', locale).format(dt).toUpperCase();

  static String displayDate(String yyyyMmDd, [String? locale]) {
    try {
      final dt = DateFormat('yyyy-MM-dd').parse(yyyyMmDd);
      return DateFormat('EEE, d MMM yyyy', locale).format(dt);
    } catch (_) {
      return yyyyMmDd;
    }
  }
}

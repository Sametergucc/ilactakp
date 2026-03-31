import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy', 'tr_TR');
  static final DateFormat _timeFormat = DateFormat('HH:mm', 'tr_TR');
  static final DateFormat _dateTimeFormat =
      DateFormat('dd MMM yyyy, HH:mm', 'tr_TR');
  static final DateFormat _shortDateFormat = DateFormat('dd MMM', 'tr_TR');
  static final DateFormat _dayNameFormat = DateFormat('EEEE', 'tr_TR');
  static final DateFormat _monthFormat = DateFormat('MMMM yyyy', 'tr_TR');

  static String formatDate(DateTime date) => _dateFormat.format(date);
  static String formatTime(DateTime date) => _timeFormat.format(date);
  static String formatDateTime(DateTime date) => _dateTimeFormat.format(date);
  static String formatShortDate(DateTime date) => _shortDateFormat.format(date);
  static String formatDayName(DateTime date) => _dayNameFormat.format(date);
  static String formatMonth(DateTime date) => _monthFormat.format(date);

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static bool isToday(DateTime date) => isSameDay(date, DateTime.now());

  static bool isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return isSameDay(date, yesterday);
  }

  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static DateTime endOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
  }

  static List<DateTime> getLast7Days() {
    return List.generate(7, (i) {
      final d = DateTime.now().subtract(Duration(days: 6 - i));
      return startOfDay(d);
    });
  }

  static List<DateTime> getLast30Days() {
    return List.generate(30, (i) {
      final d = DateTime.now().subtract(Duration(days: 29 - i));
      return startOfDay(d);
    });
  }

  static String formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0) {
      return '${hours}s ${minutes}dk';
    }
    return '${minutes}dk';
  }

  static String formatSleepDuration(double hours) {
    final h = hours.floor();
    final m = ((hours - h) * 60).round();
    return '${h}s ${m}dk';
  }

  static String getRelativeDate(DateTime date) {
    if (isToday(date)) return 'Bugün';
    if (isYesterday(date)) return 'Dün';
    return formatDate(date);
  }
}

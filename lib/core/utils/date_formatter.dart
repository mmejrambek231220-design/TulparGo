import 'package:intl/intl.dart';

class DateFormatter {
  static String greeting(String name) {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'Қайырлы таң, $name!';
    if (hour >= 12 && hour < 18) return 'Қайырлы күн, $name!';
    if (hour >= 18 && hour < 22) return 'Қайырлы кеш, $name!';
    return 'Қайырлы түн, $name!';
  }

  static String formatDate(DateTime date) {
    return DateFormat('dd.MM.yyyy').format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('dd.MM.yyyy HH:mm').format(date);
  }

  static String formatTime(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }

  static String timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'Жаңа ғана';
    if (diff.inMinutes < 60) return '${diff.inMinutes} мин бұрын';
    if (diff.inHours < 24) return '${diff.inHours} сағ бұрын';
    if (diff.inDays < 7) return '${diff.inDays} күн бұрын';
    return formatDate(date);
  }

  static String formatDuration(int minutes) {
    if (minutes < 60) return '$minutes мин';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m == 0 ? '$h сағ' : '$h сағ $m мин';
  }
}

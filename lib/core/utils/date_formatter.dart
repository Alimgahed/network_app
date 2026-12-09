import 'package:intl/intl.dart';

/// Formats dates and durations for display.
class DateFormatter {
  DateFormatter._();

  static String formatDateTime(DateTime dateTime, {String? locale}) {
    try {
      return DateFormat('yyyy-MM-dd HH:mm:ss', locale).format(dateTime);
    } catch (_) {
      return DateFormat('yyyy-MM-dd HH:mm:ss', 'en').format(dateTime);
    }
  }

  static String formatTime(DateTime dateTime, {String? locale}) {
    try {
      return DateFormat('HH:mm:ss', locale).format(dateTime);
    } catch (_) {
      return DateFormat('HH:mm:ss', 'en').format(dateTime);
    }
  }

  static String formatRelative(DateTime dateTime, {String locale = 'en'}) {
    final seconds = DateTime.now()
        .difference(dateTime)
        .inSeconds
        .clamp(0, 2147483647);
    final diff = Duration(seconds: seconds);
    if (locale == 'ar') {
      if (diff.inSeconds < 60) return 'منذ ${diff.inSeconds} ثانية';
      if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
      if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
      return 'منذ ${diff.inDays} يوم';
    }
    if (diff.inSeconds < 60) return '${diff.inSeconds}s ago';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  static String formatDuration(Duration duration) {
    if (duration.inDays > 0) {
      return '${duration.inDays}d ${duration.inHours.remainder(24)}h';
    }
    if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes.remainder(60)}m';
    }
    if (duration.inMinutes > 0) {
      return '${duration.inMinutes}m ${duration.inSeconds.remainder(60)}s';
    }
    return '${duration.inSeconds}s';
  }

  static String formatUptime(double percentage) =>
      percentage.isNaN ? '—' : '${percentage.toStringAsFixed(2)}%';
}

import 'package:intl/intl.dart';

/// Clean date and timestamp formatting for note cards and editor.
abstract final class DateFormatter {
  static final DateFormat _timeFormat = DateFormat('h:mm a');
  static final DateFormat _dayMonthFormat = DateFormat('MMM d');
  static final DateFormat _fullDateFormat = DateFormat('MMM d, yyyy');

  /// Formats note timestamp relative to current date.
  static String formatNoteDate(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final noteDay = DateTime(dateTime.year, dateTime.month, dateTime.day);

    final difference = today.difference(noteDay).inDays;

    if (difference == 0) {
      return _timeFormat.format(dateTime);
    } else if (difference == 1) {
      return 'Yesterday ${_timeFormat.format(dateTime)}';
    } else if (now.year == dateTime.year) {
      return _dayMonthFormat.format(dateTime);
    } else {
      return _fullDateFormat.format(dateTime);
    }
  }

  /// Formats timestamp with relevant relative text:
  /// e.g. "Just now", "5 mins ago", "Yesterday 9:24 PM", "Oct 15 9:24 PM"
  static String formatRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.isNegative || difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      final mins = difference.inMinutes;
      return '$mins ${mins == 1 ? 'min' : 'mins'} ago';
    } else if (difference.inHours < 6 && now.day == dateTime.day && now.month == dateTime.month && now.year == dateTime.year) {
      final hours = difference.inHours;
      return '$hours ${hours == 1 ? 'hour' : 'hours'} ago';
    }

    final today = DateTime(now.year, now.month, now.day);
    final noteDay = DateTime(dateTime.year, dateTime.month, dateTime.day);
    final dayDiff = today.difference(noteDay).inDays;

    if (dayDiff == 0) {
      return 'Today ${_timeFormat.format(dateTime)}';
    } else if (dayDiff == 1) {
      return 'Yesterday ${_timeFormat.format(dateTime)}';
    } else if (now.year == dateTime.year) {
      return '${_dayMonthFormat.format(dateTime)} ${_timeFormat.format(dateTime)}';
    } else {
      return '${_fullDateFormat.format(dateTime)} ${_timeFormat.format(dateTime)}';
    }
  }

  /// Detailed timestamp for editor footer: "Oct 15, 2026, 10:15 PM"
  static String formatFullDateTime(DateTime dateTime) {
    return DateFormat('MMM d, yyyy  h:mm a').format(dateTime);
  }

  /// Formatted note detail timestamp: "October 15 9:24 PM"
  static String formatDetailDateTime(DateTime dateTime) {
    return DateFormat('MMMM d h:mm a').format(dateTime);
  }
}

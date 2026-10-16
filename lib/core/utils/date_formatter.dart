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
      return 'Yesterday';
    } else if (now.year == dateTime.year) {
      return _dayMonthFormat.format(dateTime);
    } else {
      return _fullDateFormat.format(dateTime);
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

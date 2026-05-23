import 'package:intl/intl.dart';

/// Utility functions for date formatting and manipulation.
class DateHelpers {
  DateHelpers._(); // Non-instantiable utility class

  // ── Formatters ─────────────────────────────────────────────────────────────
  static final DateFormat _shortDate = DateFormat('MMM d');
  static final DateFormat _fullDate = DateFormat('MMMM d, yyyy');
  static final DateFormat _monthYear = DateFormat('MMMM yyyy');
  static final DateFormat _dayMonth = DateFormat('dd MMM');
  static final DateFormat _isoDate = DateFormat('yyyy-MM-dd');
  static final DateFormat _time = DateFormat('h:mm a');

  // ── Formatting ─────────────────────────────────────────────────────────────

  /// Returns a relative label: "Today", "Yesterday", or a formatted date.
  static String relativeLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = today.difference(target).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return _fullDate.format(date);
  }

  /// Formats date as short: "May 23"
  static String formatShort(DateTime date) => _shortDate.format(date);

  /// Formats date as full: "May 23, 2026"
  static String formatFull(DateTime date) => _fullDate.format(date);

  /// Formats as "May 2026"
  static String formatMonthYear(DateTime date) => _monthYear.format(date);

  /// Formats as "23 May"
  static String formatDayMonth(DateTime date) => _dayMonth.format(date);

  /// Formats as ISO "2026-05-23"
  static String formatISO(DateTime date) => _isoDate.format(date);

  /// Formats time: "3:45 PM"
  static String formatTime(DateTime date) => _time.format(date);

  // ── Date Math ──────────────────────────────────────────────────────────────

  /// Returns the first day of the given month.
  static DateTime firstDayOfMonth(DateTime date) =>
      DateTime(date.year, date.month, 1);

  /// Returns the last day of the given month.
  static DateTime lastDayOfMonth(DateTime date) =>
      DateTime(date.year, date.month + 1, 0, 23, 59, 59);

  /// Returns true if [date] is in the same month as [reference].
  static bool isSameMonth(DateTime date, DateTime reference) =>
      date.year == reference.year && date.month == reference.month;

  /// Returns true if [date] is today.
  static bool isToday(DateTime date) => isSameDay(date, DateTime.now());

  /// Returns true if [date] and [other] share the same calendar day.
  static bool isSameDay(DateTime date, DateTime other) =>
      date.year == other.year &&
      date.month == other.month &&
      date.day == other.day;

  /// Returns the start of the current week (Monday).
  static DateTime startOfCurrentWeek() {
    final now = DateTime.now();
    final weekday = now.weekday; // 1 = Monday, 7 = Sunday
    return DateTime(now.year, now.month, now.day - (weekday - 1));
  }

  /// Generates a list of [DateTime] objects for every day of [month].
  static List<DateTime> daysInMonth(DateTime month) {
    final first = firstDayOfMonth(month);
    final last = lastDayOfMonth(month);
    return List.generate(
      last.day,
      (i) => DateTime(first.year, first.month, i + 1),
    );
  }
}

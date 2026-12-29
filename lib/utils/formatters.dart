import 'package:flutter/material.dart';

/// Shared formatting, date/time parsing, and schedule math utilities.
class HeerFormatters {
  HeerFormatters._();

  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String formatPrice(num amount) {
    final rounded = amount.round();
    final isNeg = rounded < 0;
    final digits = rounded.abs().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return isNeg ? '-Rs. $buffer' : 'Rs. $buffer';
  }

  static int parsePrice(String text) {
    return int.tryParse(text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
  }

  static String longDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1]} ${d.year}';

  static String shortDate(DateTime d) => '${d.day}/${d.month}/${d.year}';

  static String dayMonth(DateTime d) => '${d.day} ${_shortMonths[d.month - 1]}';

  static String dateKey(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static DateTime today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  static String durationText(int minutes) {
    if (minutes <= 0) return '0 min';
    if (minutes % 60 == 0) {
      final h = minutes ~/ 60;
      return h == 1 ? '1 hour' : '$h hours';
    }
    return '$minutes min';
  }

  static String formatTime(TimeOfDay t) {
    final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final m = t.minute.toString().padLeft(2, '0');
    final p = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $p';
  }

  static TimeOfDay parseTime(String raw) {
    final match = RegExp(r'(\d+):(\d+)\s*(AM|PM)?', caseSensitive: false)
        .firstMatch(raw.trim());
    if (match == null) return const TimeOfDay(hour: 10, minute: 0);
    var hour = int.tryParse(match.group(1) ?? '10') ?? 10;
    final minute = int.tryParse(match.group(2) ?? '0') ?? 0;
    final period = (match.group(3) ?? '').toUpperCase();
    if (period == 'PM' && hour < 12) hour += 12;
    if (period == 'AM' && hour == 12) hour = 0;
    return TimeOfDay(hour: hour.clamp(0, 23), minute: minute.clamp(0, 59));
  }

  static int minutesFromTime(TimeOfDay t) => t.hour * 60 + t.minute;

  static int minutesFromString(String raw) => minutesFromTime(parseTime(raw));

  /// Returns true if two intervals [startA, startA+durA) and [startB, startB+durB) overlap.
  static bool intervalsOverlap({
    required int startA,
    required int durationA,
    required int startB,
    required int durationB,
  }) {
    final endA = startA + (durationA <= 0 ? 30 : durationA);
    final endB = startB + (durationB <= 0 ? 30 : durationB);
    return startA < endB && startB < endA;
  }

  static String timeAgo(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes} min ago';
    if (diff.inDays < 1) return '${diff.inHours} h ago';
    if (diff.inDays == 1) return 'Yesterday';
    return longDate(d);
  }
}

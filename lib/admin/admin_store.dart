import 'package:flutter/material.dart';

import '../utils/formatters.dart';

/// Stateless formatting and calendar helper for the admin module.
/// Zero hardcoded or in-memory business records are stored here;
/// Firestore is the single source of truth for all salon data.
class AdminStore {
  AdminStore._();

  static const List<String> weekDays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static String money(num amount) => HeerFormatters.formatPrice(amount);
  static String date(DateTime d) => HeerFormatters.longDate(d);
  static String shortDate(DateTime d) => HeerFormatters.shortDate(d);
  static String dayMonth(DateTime d) => HeerFormatters.dayMonth(d);
  static bool sameDay(DateTime a, DateTime b) => HeerFormatters.sameDay(a, b);
  static DateTime today() => HeerFormatters.today();
  static String formatTime(TimeOfDay t) => HeerFormatters.formatTime(t);
  static TimeOfDay parseTime(String s) => HeerFormatters.parseTime(s);
  static String durationText(int minutes) => HeerFormatters.durationText(minutes);
}

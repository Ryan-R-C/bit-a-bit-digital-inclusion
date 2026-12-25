import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The clock the class dates are counted from.
final classClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The school calendar day of [instant], as the database counts it
/// (`private.today()`): the date in São Paulo, which has been UTC-3 all year
/// since Brazil dropped daylight saving time in 2019.
DateTime saoPauloDay(DateTime instant) {
  final local = instant.toUtc().subtract(const Duration(hours: 3));
  return DateTime(local.year, local.month, local.day);
}

/// The last end date a class created on [today] may have: 13 months later
/// (RN-41). As in the database, a day the month does not have becomes its
/// last day.
DateTime lastEndDate(DateTime today) {
  // Day 0 of the month after is the last day of the month.
  final end = DateTime(today.year, today.month + 14, 0);
  return today.day < end.day ? DateTime(end.year, end.month, today.day) : end;
}

/// A time of day as people in Brazil write it: hh:mm.
String formatTime(DateTime time) =>
    '${time.hour.toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')}';

/// A date as people in Brazil write it: dd/mm/aaaa.
String formatDay(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/'
    '${date.month.toString().padLeft(2, '0')}/${date.year}';

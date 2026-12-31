import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateFormatter {
  const DateFormatter._();

  /// Contoh: "Kamis, 31 Desember 2026"
  static String fullDayDate(DateTime dateTime) {
    return DateFormat('EEEE, d MMMM y', 'id_ID').format(dateTime);
  }

  /// Contoh: "31 Des 2026"
  static String shortDate(DateTime dateTime) {
    return DateFormat('d MMM y', 'id_ID').format(dateTime);
  }

  /// Contoh: "31 Desember 2026"
  static String longDate(DateTime dateTime) {
    return DateFormat('d MMMM y', 'id_ID').format(dateTime);
  }

  /// Contoh: "09.15"
  static String timeOnly(DateTime dateTime) {
    final String h = dateTime.hour.toString().padLeft(2, '0');
    final String m = dateTime.minute.toString().padLeft(2, '0');
    return '$h.$m';
  }

  /// Contoh: "20.00"
  static String timeOfDay(TimeOfDay time) {
    final String h = time.hour.toString().padLeft(2, '0');
    final String m = time.minute.toString().padLeft(2, '0');
    return '$h.$m';
  }

  /// Contoh: "31 Desember 2026, 09.15"
  static String dateAndTime(DateTime dateTime) {
    return '${longDate(dateTime)}, ${timeOnly(dateTime)}';
  }

  /// Contoh: "31" dan "DES" untuk lencana tanggal pada kartu
  static String dayNumber(DateTime dateTime) {
    return dateTime.day.toString().padLeft(2, '0');
  }

  static String shortMonthUpper(DateTime dateTime) {
    return DateFormat('MMM', 'id_ID').format(dateTime).toUpperCase();
  }

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static bool isSameWeek(DateTime date, DateTime reference) {
    final DateTime startOfWeek = DateTime(
      reference.year,
      reference.month,
      reference.day,
    ).subtract(Duration(days: reference.weekday - 1));
    final DateTime endOfWeek = startOfWeek.add(const Duration(days: 7));
    final DateTime target = DateTime(date.year, date.month, date.day);
    return !target.isBefore(startOfWeek) && target.isBefore(endOfWeek);
  }
}

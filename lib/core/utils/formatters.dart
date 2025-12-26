import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final NumberFormat _currencyFormat = NumberFormat.currency(
    symbol: '\$',
    decimalDigits: 2,
  );

  static final NumberFormat _compactFormat = NumberFormat.compact();

  static String format(double amount) {
    return _currencyFormat.format(amount);
  }

  static String formatCompact(double amount) {
    if (amount.abs() >= 1000) {
      return _compactFormat.format(amount);
    }
    return format(amount);
  }

  static String formatWithSign(double amount, {bool isExpense = false}) {
    final sign = isExpense ? '-' : '+';
    return '$sign${format(amount.abs())}';
  }
}

class DateFormatter {
  static final DateFormat _fullFormat = DateFormat('MMM dd, yyyy');
  static final DateFormat _shortFormat = DateFormat('MMM dd');
  static final DateFormat _monthYearFormat = DateFormat('MMMM yyyy');
  static final DateFormat _dayFormat = DateFormat('EEEE');
  static final DateFormat _timeFormat = DateFormat('HH:mm');

  static String formatFull(DateTime date) {
    return _fullFormat.format(date);
  }

  static String formatShort(DateTime date) {
    return _shortFormat.format(date);
  }

  static String formatMonthYear(DateTime date) {
    return _monthYearFormat.format(date);
  }

  static String formatDay(DateTime date) {
    return _dayFormat.format(date);
  }

  static String formatTime(DateTime date) {
    return _timeFormat.format(date);
  }

  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) {
      return 'Today';
    } else if (dateOnly == yesterday) {
      return 'Yesterday';
    } else if (now.difference(date).inDays < 7) {
      return formatDay(date);
    } else {
      return formatFull(date);
    }
  }
}

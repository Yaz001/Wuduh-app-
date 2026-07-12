import '../../domain/models/transaction_entry.dart';
import 'currencies.dart';

const _monthNames = [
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

const _shortMonths = [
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

String formatMoney(
  double amount, {
  String currency = 'OMR',
  bool showSign = false,
  TransactionType? type,
}) {
  final decimals = currencyDecimals(currency);
  final option = currencyByCode(currency);
  final sign = showSign ? (type == TransactionType.income ? '+' : '−') : '';
  return '$sign${option.symbol} ${amount.toStringAsFixed(decimals)}';
}

String monthYear(DateTime date) =>
    '${_monthNames[date.month - 1]} ${date.year}';

String shortDate(DateTime date) =>
    '${date.day} ${_shortMonths[date.month - 1]}';

String fullDate(DateTime date) =>
    '${_shortMonths[date.month - 1]} ${date.day}, ${date.year}';

String timeOfDay(DateTime date) {
  final hour = date.hour == 0
      ? 12
      : (date.hour > 12 ? date.hour - 12 : date.hour);
  final minute = date.minute.toString().padLeft(2, '0');
  return '$hour:$minute ${date.hour >= 12 ? 'PM' : 'AM'}';
}

String relativeDay(DateTime date, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final today = DateTime(current.year, current.month, current.day);
  final target = DateTime(date.year, date.month, date.day);
  final difference = today.difference(target).inDays;
  if (difference == 0) return 'Today';
  if (difference == 1) return 'Yesterday';
  return fullDate(date);
}

bool isSameMonth(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month;

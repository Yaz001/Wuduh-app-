import 'dart:convert';
import 'dart:typed_data';
import 'package:intl/intl.dart';

typedef Json = Map<String, dynamic>;
String dayKey(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
DateTime muscatToday() {
  final n = DateTime.now().toUtc().add(const Duration(hours: 4));
  return DateTime(n.year, n.month, n.day);
}

String monthKey(DateTime date) => dayKey(date).substring(0, 7);
String displayDate(String date) =>
    DateFormat('d MMMM', 'ar').format(DateTime.parse(date));
String money(int baisa) {
  final negative = baisa < 0;
  final v = baisa.abs();
  final whole = NumberFormat('#,##0', 'en').format(v ~/ 1000);
  final fraction = (v % 1000)
      .toString()
      .padLeft(3, '0')
      .replaceFirst(RegExp(r'0+$'), '');
  return '${negative ? '-' : ''}$whole${fraction.isEmpty ? '' : '.$fraction'}';
}

String normalizeDigits(String input) {
  const ar = '٠١٢٣٤٥٦٧٨٩', fa = '۰۱۲۳۴۵۶۷۸۹';
  return input
      .split('')
      .map(
        (c) => ar.contains(c)
            ? ar.indexOf(c).toString()
            : fa.contains(c)
            ? fa.indexOf(c).toString()
            : c,
      )
      .join()
      .replaceAll('٫', '.')
      .replaceAll('٬', '')
      .trim();
}

int? parseBaisa(String value) {
  final s = normalizeDigits(value);
  if (!RegExp(r'^\d+(\.\d{1,3})?$').hasMatch(s)) return null;
  final parts = s.split('.');
  final whole = int.tryParse(parts.first);
  if (whole == null || whole > 1000000) return null;
  final result =
      whole * 1000 +
      (parts.length == 2 ? int.parse(parts[1].padRight(3, '0')) : 0);
  return result <= 1000000000 ? result : null;
}

const expenseCategories = [
  'العامل والتنظيف',
  'الماء',
  'الكهرباء',
  'الإنترنت',
  'الصيانة',
  'مستلزمات',
  'أخرى',
];

class Property {
  final String id, name, location;
  final int weekday, weekend;
  final Uint8List? photo;
  Property.fromJson(Json j)
    : id = j['id'],
      name = j['name'],
      location = j['location'],
      weekday = j['weekday_baisa'],
      weekend = j['weekend_baisa'],
      photo = j['photo_data'] == null ? null : base64Decode(j['photo_data']);
}

class Booking {
  final String id, propertyId, guest, phone, start, end, status, kind, notes;
  final int amount;
  Booking.fromJson(Json j)
    : id = j['id'],
      propertyId = j['property_id'],
      guest = j['guest'],
      phone = j['phone'] ?? '',
      start = j['start'],
      end = j['end'],
      status = j['status'],
      kind = j['kind'],
      notes = j['notes'] ?? '',
      amount = j['amount_baisa'];
  bool get active => status == 'confirmed';
  bool get maintenance => kind == 'maintenance';
  bool covers(String day) =>
      active && start.compareTo(day) <= 0 && end.compareTo(day) > 0;
}

class Expense {
  final String id, propertyId, name, category, date;
  final int amount;
  Expense.fromJson(Json j)
    : id = j['id'],
      propertyId = j['property_id'],
      name = j['name'],
      category = j['category'],
      date = j['date'],
      amount = j['amount_baisa'];
}

class PriceRule {
  final String id, propertyId, name, start, end;
  final int amount;
  PriceRule.fromJson(Json j)
    : id = j['id'],
      propertyId = j['property_id'],
      name = j['name'],
      start = j['start'],
      end = j['end'],
      amount = j['nightly_baisa'];
}

class AppNotice {
  final String id, title, body, createdAt;
  final bool read;
  AppNotice.fromJson(Json j)
    : id = j['id'],
      title = j['title'],
      body = j['body'],
      createdAt = j['created_at'],
      read = j['is_read'] == 1;
}

class Report {
  final String month;
  final Json totals;
  final List<Json> properties;
  Report.fromJson(Json j)
    : month = j['month'],
      totals = Json.from(j['totals']),
      properties = (j['properties'] as List).map((p) => Json.from(p)).toList();
  int value(String key) => (totals[key] as num?)?.toInt() ?? 0;
}

String csvCell(Object? value) {
  var s = '$value';
  if (RegExp(r'^[=+\-@\t\r]').hasMatch(s)) s = "'$s";
  return '"${s.replaceAll('"', '""')}"';
}

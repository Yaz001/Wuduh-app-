import 'dart:convert';
import 'models.dart';

/// A separate local sandbox. It never sends demo data to the real API.
class DemoException implements Exception {
  final String message;
  DemoException(this.message);
}

class DemoBackend {
  final Future<void> Function(String) save;
  final DateTime Function() clock;
  late Json _data;
  int _sequence = 0;
  DemoBackend({required this.save, DateTime Function()? clock})
    : clock = clock ?? muscatToday;
  String get today => dayKey(clock());
  List<Json> rows(String key) => (_data[key] as List).cast<Json>();
  Future<void> open(String? saved) async {
    if (saved != null) {
      _data = Json.from(jsonDecode(saved));
      return;
    }
    final day = clock();
    String offset(int n) => dayKey(day.add(Duration(days: n)));
    _data = {
      'user': {
        'id': 'demo-owner',
        'name': 'حساب التجربة',
        'email': 'demo@rawq.app',
      },
      'properties': [
        {
          'id': 'demo-p1',
          'name': 'شاليه السكينة',
          'location': 'بركاء',
          'weekday_baisa': 65000,
          'weekend_baisa': 85000,
          'photo_data': null,
        },
        {
          'id': 'demo-p2',
          'name': 'مزرعة النخيل',
          'location': 'السيب',
          'weekday_baisa': 75000,
          'weekend_baisa': 100000,
          'photo_data': null,
        },
      ],
      'bookings': [
        {
          'id': 'demo-b1',
          'property_id': 'demo-p1',
          'guest': 'ضيف تجريبي',
          'phone': '',
          'start': offset(-4),
          'end': offset(-1),
          'amount_baisa': 195000,
          'status': 'confirmed',
          'kind': 'booking',
          'notes': 'حجز توضيحي',
        },
        {
          'id': 'demo-b2',
          'property_id': 'demo-p1',
          'guest': 'حجز قادم',
          'phone': '',
          'start': offset(2),
          'end': offset(4),
          'amount_baisa': 170000,
          'status': 'confirmed',
          'kind': 'booking',
          'notes': '',
        },
        {
          'id': 'demo-b3',
          'property_id': 'demo-p2',
          'guest': 'ضيف المزرعة',
          'phone': '',
          'start': offset(5),
          'end': offset(6),
          'amount_baisa': 100000,
          'status': 'confirmed',
          'kind': 'booking',
          'notes': '',
        },
      ],
      'expenses': [
        {
          'id': 'demo-e1',
          'property_id': 'demo-p1',
          'name': 'تنظيف الشاليه',
          'category': 'العامل والتنظيف',
          'amount_baisa': 12000,
          'date': today,
        },
        {
          'id': 'demo-e2',
          'property_id': 'demo-p2',
          'name': 'فاتورة الماء',
          'category': 'الماء',
          'amount_baisa': 8500,
          'date': today,
        },
      ],
      'price_rules': <Json>[],
      'notifications': [
        {
          'id': 'demo-n1',
          'title': 'أهلاً بتجربة رَوق',
          'body': 'كل البيانات هنا تجريبية ومحفوظة على جهازك فقط.',
          'is_read': 0,
          'created_at': DateTime.now().toIso8601String(),
        },
      ],
    };
    _data = Json.from(jsonDecode(jsonEncode(_data)));
    await save(jsonEncode(_data));
  }

  Json property(String id) => rows('properties').firstWhere(
    (p) => p['id'] == id,
    orElse: () => throw DemoException('اختر الشاليه'),
  );
  int days(String start, String end) =>
      DateTime.parse(end).difference(DateTime.parse(start)).inDays;
  bool overlaps(Json a, Json b) =>
      a['start'].compareTo(b['end']) < 0 && a['end'].compareTo(b['start']) > 0;
  void dates(Json b) {
    final start = DateTime.tryParse('${b['start']}');
    final end = DateTime.tryParse('${b['end']}');
    if (start == null ||
        end == null ||
        !end.isAfter(start) ||
        end.difference(start).inDays > 366) {
      throw DemoException('اختر فترة صحيحة');
    }
  }

  Json quote(Json b) {
    dates(b);
    final p = property(b['property_id']);
    final nights = <Json>[];
    var total = 0;
    for (
      var d = DateTime.parse(b['start']);
      d.isBefore(DateTime.parse(b['end']));
      d = d.add(const Duration(days: 1))
    ) {
      final date = dayKey(d);
      final rule = rows('price_rules')
          .where(
            (r) =>
                r['property_id'] == p['id'] &&
                r['start'].compareTo(date) <= 0 &&
                r['end'].compareTo(date) > 0,
          )
          .firstOrNull;
      final amount =
          (rule?['nightly_baisa'] ??
                  ((d.weekday == DateTime.friday ||
                          d.weekday == DateTime.saturday)
                      ? p['weekend_baisa']
                      : p['weekday_baisa']))
              as int;
      nights.add({'date': date, 'amount_baisa': amount});
      total += amount;
    }
    return {'amount_baisa': total, 'nights': nights};
  }

  Json report(String month) {
    final start = '$month-01';
    final parsed = DateTime.parse(start);
    final end = dayKey(DateTime(parsed.year, parsed.month + 1));
    final monthDays = days(start, end);
    final properties = rows('properties').map((p) {
      final bs = rows('bookings').where(
        (b) =>
            b['property_id'] == p['id'] &&
            b['status'] == 'confirmed' &&
            b['kind'] == 'booking',
      );
      int sum(Iterable<Json> records) =>
          records.fold(0, (n, b) => n + (b['amount_baisa'] as int));
      final revenue = sum(
        bs.where(
          (b) =>
              b['end'].compareTo(start) >= 0 &&
              b['end'].compareTo(end) < 0 &&
              b['end'].compareTo(today) <= 0,
        ),
      );
      final expected = sum(
        bs.where(
          (b) =>
              b['start'].compareTo(start) >= 0 &&
              b['start'].compareTo(end) < 0 &&
              b['end'].compareTo(today) > 0,
        ),
      );
      final expenses = sum(
        rows('expenses').where(
          (e) =>
              e['property_id'] == p['id'] &&
              e['date'].compareTo(start) >= 0 &&
              e['date'].compareTo(end) < 0,
        ),
      );
      final occupied = bs.fold<int>(0, (n, b) {
        final count = days(
          b['start'].compareTo(start) > 0 ? b['start'] : start,
          b['end'].compareTo(end) < 0 ? b['end'] : end,
        );
        return n + (count > 0 ? count : 0);
      });
      return <String, dynamic>{
        'property_id': p['id'],
        'name': p['name'],
        'revenue_baisa': revenue,
        'expected_baisa': expected,
        'expenses_baisa': expenses,
        'profit_baisa': revenue - expenses,
        'bookings': bs
            .where(
              (b) =>
                  b['start'].compareTo(start) >= 0 &&
                  b['start'].compareTo(end) < 0,
            )
            .length,
        'occupied_nights': occupied,
        'available_nights': monthDays,
        'occupancy_percent': (occupied / monthDays * 100).round(),
      };
    }).toList();
    final totals = <String, dynamic>{
      for (final key in [
        'revenue_baisa',
        'expected_baisa',
        'expenses_baisa',
        'profit_baisa',
        'bookings',
        'occupied_nights',
        'available_nights',
      ])
        key: properties.fold<int>(0, (n, p) => n + (p[key] as int)),
    };
    totals['occupancy_percent'] = totals['available_nights'] == 0
        ? 0
        : ((totals['occupied_nights'] as int) /
                  (totals['available_nights'] as int) *
                  100)
              .round();
    return {
      'month': month,
      'today': today,
      'totals': totals,
      'properties': properties,
    };
  }

  Future<Json> request(String path, {String method = 'GET', Json? body}) async {
    final uri = Uri.parse(path);
    final b = body ?? {};
    if (uri.path == '/sync' && method == 'GET') {
      return Json.from(jsonDecode(jsonEncode({..._data, 'today': today})));
    }
    if (uri.path == '/reports' && method == 'GET') {
      return report(uri.queryParameters['month'] ?? today.substring(0, 7));
    }
    if (uri.path == '/quote' && method == 'POST') return quote(b);
    if (uri.path == '/auth/logout' && method == 'POST') return {'ok': true};
    if (uri.path == '/account' && method == 'DELETE') {
      if (b['password'] != 'RawqDemo123') {
        throw DemoException('كلمة مرور التجربة: RawqDemo123');
      }
      await open(null);
      return {'ok': true};
    }
    final before = jsonEncode(_data);
    try {
      if (uri.path == '/notifications/read' && method == 'POST') {
        for (final n in rows('notifications')) {
          n['is_read'] = 1;
        }
        await save(jsonEncode(_data));
        return {'ok': true};
      }
      final parts = uri.path.split('/').where((s) => s.isNotEmpty).toList();
      const tables = {
        'properties': 'properties',
        'bookings': 'bookings',
        'expenses': 'expenses',
        'price-rules': 'price_rules',
      };
      if (parts.isEmpty || !tables.containsKey(parts[0])) {
        throw DemoException('هذه العملية غير متاحة في التجربة');
      }
      final table = tables[parts[0]]!;
      final records = rows(table);
      final old = parts.length > 1
          ? records.where((r) => r['id'] == parts[1]).firstOrNull
          : null;
      if (parts.length > 1 && old == null) {
        throw DemoException('العنصر غير موجود');
      }
      if (method == 'DELETE' && old != null) {
        if (table == 'properties' &&
            ['bookings', 'expenses', 'price_rules'].any(
              (key) => rows(key).any((r) => r['property_id'] == old['id']),
            )) {
          throw DemoException(
            'لا يمكن حذف شاليه مرتبط بحجوزات أو مصاريف أو مواسم',
          );
        }
        records.remove(old);
        await save(jsonEncode(_data));
        return {'ok': true};
      }
      if (method != 'POST' && method != 'PATCH') {
        throw DemoException('هذه العملية غير متاحة في التجربة');
      }
      final record = <String, dynamic>{
        if (table == 'properties') 'photo_data': null,
        if (table == 'bookings') ...{
          'status': 'confirmed',
          'kind': 'booking',
          'notes': '',
          'phone': '',
        },
        ...?old,
        ...b,
        'id':
            old?['id'] ??
            'local-${DateTime.now().microsecondsSinceEpoch}-${_sequence++}',
      };
      if (table != 'properties') property(record['property_id']);
      for (final key in [
        'amount_baisa',
        'weekday_baisa',
        'weekend_baisa',
        'nightly_baisa',
      ]) {
        if (record.containsKey(key) &&
            (record[key] is! int || (record[key] as int) < 0)) {
          throw DemoException('أدخل مبلغاً صحيحاً');
        }
      }
      if (table == 'bookings' || table == 'price_rules') {
        dates(record);
        if ((table == 'price_rules' || record['status'] == 'confirmed') &&
            records.any(
              (r) =>
                  r['id'] != record['id'] &&
                  r['property_id'] == record['property_id'] &&
                  (table == 'price_rules' || r['status'] == 'confirmed') &&
                  overlaps(r, record),
            )) {
          throw DemoException(
            table == 'bookings'
                ? 'الشاليه محجوز أو محجوب في هذه الفترة'
                : 'هناك موسم مسجّل يتداخل مع هذه الفترة',
          );
        }
      }
      if (old == null) {
        records.add(record);
      } else {
        records[records.indexOf(old)] = record;
      }
      // The cast view mutates the stored list, including after a restored JSON snapshot.
      if (table == 'bookings') {
        rows('notifications').insert(0, {
          'id': 'notice-${record['id']}-${_sequence++}',
          'title': old == null ? 'حجز جديد' : 'تحديث الحجز',
          'body':
              '${property(record['property_id'])['name']} · ${record['guest']}',
          'is_read': 0,
          'created_at': DateTime.now().toIso8601String(),
        });
      }
      await save(jsonEncode(_data));
      return Json.from(jsonDecode(jsonEncode(record)));
    } catch (_) {
      _data = Json.from(jsonDecode(before));
      rethrow;
    }
  }
}

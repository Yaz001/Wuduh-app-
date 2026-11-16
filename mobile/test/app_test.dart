import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rawq/api.dart';
import 'package:rawq/controller.dart';
import 'package:rawq/main.dart';
import 'package:rawq/models.dart';

class MemoryStore extends SessionStore {
  String? value;
  MemoryStore([this.value]);
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String token) async {
    value = token;
  }

  @override
  Future<void> clear() async {
    value = null;
  }
}

class Fixture {
  final store = MemoryStore('test-session');
  final expenses = <Json>[];
  final requests = <http.Request>[];
  bool unauthorized = false;
  bool offline = false;
  late final RawqController controller;
  final properties = <Json>[
    {
      'id': 'p1',
      'name': 'شاليه السكينة',
      'location': 'بركاء',
      'weekday_baisa': 65000,
      'weekend_baisa': 85000,
      'photo_data': null,
    },
  ];
  Fixture({bool multipleProperties = false}) {
    if (multipleProperties) {
      properties.add({
        'id': 'p2',
        'name': 'مزرعة النخيل',
        'location': 'السيب',
        'weekday_baisa': 75000,
        'weekend_baisa': 100000,
        'photo_data': null,
      });
    }
    controller = RawqController(
      Api(
        baseUrl: 'http://localhost/v1',
        store: store,
        client: MockClient((request) async {
          requests.add(request);
          if (offline) throw http.ClientException("offline");
          final path = request.url.path;
          if (unauthorized) {
            return http.Response(
              jsonEncode({
                'error': {'message': 'انتهت الجلسة', 'code': 'UNAUTHORIZED'},
              }),
              401,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }
          Json result = {};
          switch (path) {
            case '/v1/auth/login':
            case '/v1/auth/register':
              result = {
                'token': 'test-session',
                'user': {'id': 'u1', 'name': 'علي', 'email': 'ali@example.com'},
              };
            case '/v1/sync':
              result = {
                'user': {'id': 'u1', 'name': 'علي', 'email': 'ali@example.com'},
                'today': dayKey(muscatToday()),
                'properties': properties,
                'bookings': [],
                'expenses': expenses,
                'price_rules': [],
                'notifications': [],
              };
            case '/v1/reports':
              result = {
                'month': request.url.queryParameters['month'],
                'totals': {
                  'revenue_baisa': 0,
                  'expenses_baisa': expenses.fold<int>(
                    0,
                    (a, e) => a + (e['amount_baisa'] as int),
                  ),
                  'expected_baisa': 0,
                  'profit_baisa': 0,
                  'bookings': 0,
                  'occupancy_percent': 0,
                },
                'properties': properties
                    .map(
                      (p) => {
                        'name': p['name'],
                        'property_id': p['id'],
                        'revenue_baisa': 0,
                        'expenses_baisa': 0,
                        'profit_baisa': 0,
                        'bookings': 0,
                        'occupancy_percent': 0,
                      },
                    )
                    .toList(),
              };
            case '/v1/expenses':
              final body = Json.from(jsonDecode(request.body));
              final expense = {...body, 'id': 'e${expenses.length}'};
              expenses.insert(0, expense);
              result = expense;
            case '/v1/quote':
              result = {'amount_baisa': 65000, 'nights': []};
            default:
              result = {'ok': true};
          }
          return http.Response(
            jsonEncode(result),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      ),
    );
  }
}

void main() {
  test(
    'OMR input accepts Arabic and Persian digits without floating point rounding',
    () {
      expect(parseBaisa('١٢٫٣٤٥'), 12345);
      expect(parseBaisa('۱۲.۳'), 12300);
      expect(parseBaisa('0.001'), 1);
      expect(parseBaisa('1000000'), 1000000000);
      for (final value in [
        '1.2345',
        '-1',
        'NaN',
        'Infinity',
        '1000000.001',
        '12x',
      ]) {
        expect(parseBaisa(value), isNull);
      }
      expect(money(12345), '12.345');
      expect(money(-1500), '-1.5');
    },
  );
  test('CSV neutralises spreadsheet formula input', () {
    expect(csvCell('=1+1'), '"\'=1+1"');
    expect(csvCell('normal'), '"normal"');
  });
  test('expired sessions clear account data and notify listeners', () async {
    final f = Fixture();
    await f.controller.initialize();
    expect(f.controller.properties.length, 1);
    int updates = 0;
    f.controller.addListener(() => updates++);
    f.unauthorized = true;
    await f.controller.refresh();
    expect(f.controller.signedIn, false);
    expect(f.store.value, isNull);
    expect(f.controller.properties, isEmpty);
    expect(updates, greaterThan(1));
    f.controller.dispose();
  });
  test('network failures preserve the last loaded records', () async {
    final f = Fixture();
    await f.controller.initialize();
    f.offline = true;
    await f.controller.refresh();
    expect(f.controller.properties.length, 1);
    expect(f.controller.error, isNotNull);
    expect(f.controller.signedIn, isTrue);
    f.controller.dispose();
  });

  testWidgets('owner can navigate and save an expense with exact baisa', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final f = Fixture();
    await tester.pumpWidget(RawqApp(controller: f.controller));
    await tester.pumpAndSettle();
    expect(find.text('صباح الراحة'), findsOneWidget);
    await tester.tap(find.text('الحجوزات').last);
    await tester.pumpAndSettle();
    expect(find.text('المتاح والمحجوز، بنظرة واحدة.'), findsOneWidget);
    await tester.tap(find.text('شاليهاتي').last);
    await tester.pumpAndSettle();
    expect(find.text('شاليه السكينة'), findsOneWidget);
    await tester.tap(find.text('المصاريف').last);
    await tester.pumpAndSettle();
    expect(find.text('إجمالي هذا الشهر'), findsOneWidget);
    await tester.tap(find.text('إضافة مصروف'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'وصف المصروف'),
      'فاتورة ماء',
    );
    await tester.enterText(
      find.byKey(const ValueKey('expense-amount')),
      '١٢٫٣٤٥',
    );
    await tester.ensureVisible(find.text('حفظ'));
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(find.text('فاتورة ماء'), findsOneWidget);
    expect(f.expenses.single['amount_baisa'], 12345);
    expect(find.text('12.345'), findsWidgets);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('التقارير').last);
    await tester.pumpAndSettle();
    expect(find.text('أداء الشاليهات'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    f.controller.dispose();
  });
  testWidgets('expense page and editor support enlarged system text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final f = Fixture();
    await tester.pumpWidget(RawqApp(controller: f.controller));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المصاريف').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('إضافة مصروف'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    f.controller.dispose();
  });
  for (final config in [
    (const Size(360, 640), 1.0),
    (const Size(390, 844), 1.6),
  ]) {
    testWidgets(
      'properties and reports fit without scrolling at ${config.$1} scale ${config.$2}',
      (tester) async {
        tester.view.physicalSize = config.$1;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = config.$2;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final f = Fixture();
        await tester.pumpWidget(RawqApp(controller: f.controller));
        await tester.pumpAndSettle();
        f.controller.properties.add(
          Property.fromJson({
            'id': 'p2',
            'name': 'شاليه النخيل',
            'location': 'السيب',
            'weekday_baisa': 90000,
            'weekend_baisa': 100000,
            'photo_data': null,
          }),
        );
        f.controller.report = Report.fromJson({
          'month': '2026-11',
          'totals': {'profit_baisa': -12345000},
          'properties': [
            {'name': 'شاليه السكينة', 'profit_baisa': -12345000},
            {'name': 'شاليه النخيل', 'profit_baisa': 90000},
          ],
        });
        await tester.tap(find.text('شاليهاتي').last);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(Scrollable), findsNothing);
        expect(find.text('إضافة حجز').hitTestable(), findsOneWidget);
        await tester.tap(find.byTooltip('شاليه التالي'));
        await tester.pumpAndSettle();
        expect(find.text('شاليه النخيل'), findsOneWidget);
        await tester.tap(find.text('التقارير').last);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(Scrollable), findsNothing);
        expect(find.text('تصدير كل السجلات CSV').hitTestable(), findsOneWidget);
        await tester.tap(find.text('أداء الشاليهات'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.byTooltip('شاليه التالي'));
        await tester.pumpAndSettle();
        expect(find.text('شاليه النخيل'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        f.controller.dispose();
      },
    );
  }
  testWidgets('login validates input before contacting the server', (
    tester,
  ) async {
    final f = Fixture();
    f.store.value = null;
    await tester.pumpWidget(RawqApp(controller: f.controller));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('دخول'));
    await tester.tap(find.text('دخول'));
    await tester.pumpAndSettle();
    expect(find.text('أدخل بريدك أو اسم المستخدم'), findsOneWidget);
    expect(f.requests, isEmpty);
    await tester.pumpWidget(const SizedBox());
    f.controller.dispose();
  });
}

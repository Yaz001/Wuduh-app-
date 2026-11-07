import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rawq/api.dart';
import 'package:rawq/controller.dart';
import 'package:rawq/main.dart';
import 'app_test.dart' show MemoryStore;

void main() {
  test(
    'offline demo CRUD, pricing, conflicts and reports persist without network',
    () async {
      var requests = 0;
      final store = MemoryStore();
      RawqController create() => RawqController(
        Api(
          baseUrl: 'http://unreachable/v1',
          store: store,
          client: MockClient((r) async {
            requests++;
            throw http.ClientException('No network');
          }),
        ),
      );
      final c = create();
      await c.initialize();
      await c.authenticate(
        register: false,
        name: '',
        email: 'demo@rawq.app',
        password: 'RawqDemo123',
      );
      expect(c.api.isDemo, isTrue);
      expect(c.properties.length, 2);
      expect(c.report, isNotNull);
      final p = await c.api.request(
        '/properties',
        method: 'POST',
        body: {
          'name': 'تجربة جديدة',
          'location': 'مسقط',
          'weekday_baisa': 65000,
          'weekend_baisa': 85000,
        },
      );
      await c.mutate(
        '/price-rules',
        body: {
          'property_id': p['id'],
          'name': 'موسم',
          'start': '2026-12-01',
          'end': '2026-12-04',
          'nightly_baisa': 100000,
        },
      );
      final quote = await c.api.request(
        '/quote',
        method: 'POST',
        body: {
          'property_id': p['id'],
          'start': '2026-12-01',
          'end': '2026-12-03',
        },
      );
      expect(quote['amount_baisa'], 200000);
      final booking = await c.api.request(
        '/bookings',
        method: 'POST',
        body: {
          'property_id': p['id'],
          'guest': 'ضيف',
          'start': '2026-12-01',
          'end': '2026-12-03',
          'amount_baisa': 200000,
        },
      );
      final snapshot = store.demoSnapshot;
      await expectLater(
        c.mutate(
          '/bookings',
          body: {
            'property_id': p['id'],
            'guest': 'تعارض',
            'start': '2026-12-02',
            'end': '2026-12-04',
            'amount_baisa': 50000,
          },
        ),
        throwsA(isA<ApiException>()),
      );
      expect(store.demoSnapshot, snapshot);
      await c.mutate(
        '/bookings/${booking['id']}',
        method: 'PATCH',
        body: {'status': 'cancelled'},
      );
      await c.mutate(
        '/expenses',
        body: {
          'property_id': p['id'],
          'name': 'ماء',
          'category': 'الماء',
          'date': c.today,
          'amount_baisa': 12345,
        },
      );
      expect(c.expenses.any((e) => e.amount == 12345), isTrue);
      expect(c.report!.value('expenses_baisa'), 32845);
      expect(requests, 0);
      c.dispose();
      final reopened = create();
      await reopened.initialize();
      expect(reopened.api.isDemo, isTrue);
      expect(reopened.properties.any((v) => v.name == 'تجربة جديدة'), isTrue);
      expect(reopened.expenses.any((e) => e.amount == 12345), isTrue);
      expect(
        reopened.bookings.firstWhere((b) => b.id == booking['id']).active,
        isFalse,
      );
      await reopened.logout();
      expect(reopened.signedIn, isFalse);
      await reopened.enterDemo();
      expect(reopened.expenses.any((e) => e.amount == 12345), isTrue);
      expect(requests, 0);
      expect(jsonDecode(store.demoSnapshot!)['properties'].length, 3);
      reopened.dispose();
    },
  );

  testWidgets('one tap demo opens offline and both fixed pages fit', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var requests = 0;
    final c = RawqController(
      Api(
        baseUrl: 'http://unreachable/v1',
        store: MemoryStore(),
        client: MockClient((r) async {
          requests++;
          throw http.ClientException('Offline');
        }),
      ),
    );
    await tester.pumpWidget(RawqApp(controller: c));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('تجربة بدون إنترنت'));
    await tester.tap(find.text('تجربة بدون إنترنت'));
    await tester.pumpAndSettle();
    expect(c.signedIn, isTrue);
    expect(
      find.text('حساب تجريبي · البيانات على هذا الجهاز فقط'),
      findsOneWidget,
    );
    await tester.tap(find.text('شاليهاتي').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(Scrollable), findsNothing);
    await tester.tap(find.text('التقارير').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(Scrollable), findsNothing);
    expect(find.text('الإيراد المنفّذ'), findsOneWidget);
    await tester.tap(find.text('أداء الشاليهات'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('شاليه السكينة'), findsOneWidget);
    await tester.tap(find.byTooltip('شاليه التالي'));
    await tester.pumpAndSettle();
    expect(find.text('مزرعة النخيل'), findsOneWidget);
    expect(requests, 0);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });
}

import 'support/sample_auth.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rawq/api.dart';
import 'package:rawq/controller.dart';
import 'package:rawq/main.dart';

import 'local_test_account_test.dart' show SnapshotStore;

void main() {
  testWidgets(
    'owner signs in and edits local JSON data through the real UI offline',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final c = RawqController(
        Api(
          baseUrl: 'https://unused.example.test/v1',
          store: SnapshotStore(),
          localTestAccountEnabled: true,
          localTestPassword: sampleTestPassword,
          client: MockClient(
            (_) async => throw http.ClientException('offline'),
          ),
        ),
      );
      await tester.pumpWidget(RawqApp(controller: c));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), 'Yazan1');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        sampleTestPassword,
      );
      await tester.ensureVisible(find.text('دخول'));
      await tester.tap(find.text('دخول'));
      await tester.pumpAndSettle();
      expect(find.byType(AppShell), findsOneWidget);
      expect(c.properties.length, 2);
      for (final tab in ['الحجوزات', 'شاليهاتي', 'التقارير', 'المصاريف']) {
        await tester.tap(find.text(tab).last);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      await tester.tap(find.text('إضافة مصروف'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('expense-description')),
        'فاتورة اختبار محلية',
      );
      await tester.enterText(
        find.byKey(const ValueKey('expense-amount')),
        '١٢٫٣٤٥',
      );
      await tester.tap(find.text('حفظ'));
      await tester.pumpAndSettle();
      expect(c.expenses.length, 6);
      expect(c.expenses.last.amount, 12345);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      c.dispose();
    },
  );
}

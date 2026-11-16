import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rawq/api.dart';
import 'package:rawq/controller.dart';
import 'package:rawq/main.dart';
import 'app_test.dart' show Fixture, MemoryStore;

void main() {
  test(
    'old demo credentials are sent to real authentication and cannot bypass it',
    () async {
      final requests = <http.Request>[];
      final c = RawqController(
        Api(
          baseUrl: 'https://api.example.test/v1',
          store: MemoryStore(),
          client: MockClient((r) async {
            requests.add(r);
            return http.Response(
              jsonEncode({
                'error': {
                  'code': 'BAD_CREDENTIALS',
                  'message': 'البريد أو كلمة المرور غير صحيح',
                },
              }),
              401,
              headers: {'content-type': 'application/json'},
            );
          }),
        ),
      );
      await c.initialize();
      await expectLater(
        c.authenticate(
          register: false,
          name: '',
          email: 'demo@rawq.app',
          password: 'RawqDemo123',
        ),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 401)),
      );
      expect(requests.single.url.path, '/v1/auth/login');
      expect(jsonDecode(requests.single.body)['email'], 'demo@rawq.app');
      expect(c.signedIn, isFalse);
      expect(c.properties, isEmpty);
      c.dispose();
    },
  );
  test(
    'legacy local demo session is cleared without making real API requests',
    () async {
      final store = MemoryStore('rawq-demo-local-session');
      var requests = 0;
      final c = RawqController(
        Api(
          baseUrl: 'https://api.example.test/v1',
          store: store,
          client: MockClient((r) async {
            requests++;
            throw http.ClientException('unexpected request');
          }),
        ),
      );
      await c.initialize();
      expect(c.signedIn, isFalse);
      expect(store.value, isNull);
      expect(requests, 0);
      expect(c.properties, isEmpty);
      c.dispose();
    },
  );
  test(
    'real saved sessions still load account data using bearer authentication',
    () async {
      final f = Fixture();
      await f.controller.initialize();
      expect(f.controller.signedIn, isTrue);
      expect(f.requests.first.headers['Authorization'], 'Bearer test-session');
      expect(
        f.requests.map((r) => r.url.path),
        containsAll(['/v1/sync', '/v1/reports']),
      );
      f.controller.dispose();
    },
  );
  testWidgets(
    'sign-in accepts username with an existing nine-character password via the API',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final f = Fixture();
      f.store.value = null;
      await tester.pumpWidget(RawqApp(controller: f.controller));
      await tester.pumpAndSettle();
      expect(find.text('تجربة بدون إنترنت'), findsNothing);
      expect(find.text('حساب تجريبي'), findsNothing);
      await tester.enterText(find.byType(TextFormField).at(0), 'CaseUser1');
      await tester.enterText(find.byType(TextFormField).at(1), 'Nine12345');
      await tester.ensureVisible(find.text('دخول'));
      await tester.tap(find.text('دخول'));
      await tester.pumpAndSettle();
      expect(find.byType(AppShell), findsOneWidget);
      final login = f.requests.firstWhere(
        (r) => r.url.path == '/v1/auth/login',
      );
      expect(login.method, 'POST');
      expect(jsonDecode(login.body)['email'], 'CaseUser1');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      f.controller.dispose();
    },
  );
}

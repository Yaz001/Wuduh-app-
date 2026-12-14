import 'support/sample_auth.dart';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rawq/api.dart';
import 'package:rawq/controller.dart';
import 'package:rawq/local_test_backend.dart';
import 'app_test.dart' show MemoryStore;

class SnapshotStore extends MemoryStore {
  String? snapshot;
  @override
  Future<String?> readTestSnapshot() async => snapshot;
  @override
  Future<void> writeTestSnapshot(String value) async => snapshot = value;
}

void main() {
  test('local sample login requires explicit demo configuration', () async {
    var networkCalls = 0;
    final api = Api(
      baseUrl: 'https://api.example.test/v1',
      store: SnapshotStore(),
      localTestAccountEnabled: true,
      localTestPassword: '',
      client: MockClient((request) async {
        networkCalls++;
        throw StateError('The local sample must not reach the network.');
      }),
    );
    await expectLater(
      api.request('/auth/login', method: 'POST',
        body: {'email': 'Yazan1', 'password': sampleTestPassword}),
      throwsA(isA<ApiException>().having((error) => error.status, 'status', 401)),
    );
    expect(networkCalls, 0);
  });

  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'requested account loads JSON offline, persists CRUD and restores its own session',
    () async {
      final store = SnapshotStore();
      var networkCalls = 0;
      Api api() => Api(
        baseUrl: 'https://api.example.test/v1',
        store: store,
        localTestAccountEnabled: true,
        localTestPassword: sampleTestPassword,
        client: MockClient((r) async {
          networkCalls++;
          throw http.ClientException(
            'No network allowed for local test account',
          );
        }),
      );
      var c = RawqController(api());
      await c.initialize();
      await c.authenticate(
        register: false,
        name: '',
        email: 'Yazan1',
        password: sampleTestPassword,
      );
      expect(c.error, isNull);
      expect(c.properties.length, 2);
      expect(c.bookings.length, 6);
      expect(c.expenses.length, 5);
      expect(c.priceRules.length, 1);
      expect(c.unread, 3);
      expect(c.report!.value('expected_baisa'), greaterThan(0));
      final previous = c.expenses.fold<int>(0, (a, e) => a + e.amount);
      await c.mutate(
        '/expenses',
        body: {
          'property_id': c.properties.first.id,
          'name': 'شراء مستلزمات — اختبار',
          'category': 'مستلزمات',
          'amount_baisa': 12345,
          'date': c.today,
        },
      );
      final saved = c.expenses.last;
      expect(c.expenses.fold<int>(0, (a, e) => a + e.amount), previous + 12345);
      await c.mutate(
        '/expenses/${saved.id}',
        method: 'PATCH',
        body: {'amount_baisa': 54321},
      );
      expect(c.expenses.last.amount, 54321);
      await c.logout();
      expect(store.snapshot, isNotNull);
      expect(c.signedIn, isFalse);
      await c.authenticate(
        register: false,
        name: '',
        email: 'yazan1',
        password: sampleTestPassword,
      );
      c.dispose();
      c = RawqController(api());
      await c.initialize();
      expect(c.error, isNull);
      expect(c.expenses.last.amount, 54321);
      await c.mutate('/expenses/${saved.id}', method: 'DELETE');
      expect(c.expenses.length, 5);
      await c.mutate('/notifications/read', body: {});
      expect(c.unread, 0);
      expect(networkCalls, 0);
      c.dispose();
    },
  );

  test(
    'wrong test password never authenticates, and regular accounts still use HTTP',
    () async {
      final paths = <String>[];
      final api = Api(
        baseUrl: 'https://api.example.test/v1',
        store: SnapshotStore(),
        localTestAccountEnabled: true,
        localTestPassword: sampleTestPassword,
        client: MockClient((r) async {
          paths.add(r.url.path);
          return http.Response(
            jsonEncode({
              'token': 'real-session',
              'user': {'id': 'real-user'},
            }),
            200,
          );
        }),
      );
      await expectLater(
        api.request(
          '/auth/login',
          method: 'POST',
          body: {'email': 'Yazan1', 'password': 'wrong-password'},
        ),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 401)),
      );
      expect(api.token, isNull);
      expect(paths, isEmpty);
      final result = await api.request(
        '/auth/login',
        method: 'POST',
        body: {'email': 'real@example.test', 'password': 'real-password'},
      );
      expect(result['token'], 'real-session');
      expect(paths, ['/v1/auth/login']);
      api.close();
    },
  );

  test(
    'normal build sends requested username to server; local tokens never escape as bearer tokens',
    () async {
      final store = SnapshotStore()..value = localTestToken;
      final paths = <String>[];
      final api = Api(
        baseUrl: 'https://api.example.test/v1',
        store: store,
        localTestAccountEnabled: false,
        client: MockClient((r) async {
          paths.add(r.url.path);
          expect(r.headers['Authorization'], isNull);
          return http.Response('{}', 200);
        }),
      );
      final c = RawqController(api);
      await c.initialize();
      expect(c.signedIn, isFalse);
      expect(paths, isEmpty);
      await api.request(
        '/auth/login',
        method: 'POST',
        body: {'email': 'Yazan1', 'password': sampleTestPassword},
      );
      expect(paths, ['/v1/auth/login']);
      c.dispose();
    },
  );

  test(
    'local quote, overlaps, cancellations, season and report calculations stay functional',
    () async {
      String? saved;
      final b = LocalTestBackend(
        save: (s) async => saved = s,
        clock: () => DateTime(2026, 11, 16),
      );
      await b.open(null);
      final sync = await b.request('/sync');
      expect(sync['today'], '2026-11-16');
      final quote = await b.request(
        '/quote',
        method: 'POST',
        body: {
          'property_id': 'sample-p1',
          'start': '2026-11-26',
          'end': '2026-11-28',
        },
      );
      expect(quote['amount_baisa'], 190000);
      final report = await b.request('/reports?month=2026-11');
      expect(report['totals']['expenses_baisa'], 77500);
      expect(report['totals']['revenue_baisa'], 130000);
      expect(report['totals']['profit_baisa'], 52500);
      await expectLater(
        b.request(
          '/bookings',
          method: 'POST',
          body: {
            'property_id': 'sample-p1',
            'guest': 'Overlap',
            'start': '2026-11-18',
            'end': '2026-11-19',
            'amount_baisa': 65000,
          },
        ),
        throwsA(isA<LocalTestException>()),
      );
      await b.request(
        '/bookings/sample-b3',
        method: 'PATCH',
        body: {'status': 'cancelled'},
      );
      final booking = await b.request(
        '/bookings',
        method: 'POST',
        body: {
          'property_id': 'sample-p1',
          'guest': 'Replacement',
          'start': '2026-11-18',
          'end': '2026-11-19',
          'amount_baisa': 65000,
        },
      );
      expect(booking['status'], 'confirmed');
      await b.request(
        '/properties',
        method: 'POST',
        body: {
          'name': 'اختبار',
          'location': 'نزوى',
          'weekday_baisa': 40000,
          'weekend_baisa': 55000,
        },
      );
      final restored = LocalTestBackend(
        save: (_) async {},
        clock: () => DateTime(2026, 11, 16),
      );
      await restored.open(saved);
      final restoredSync = await restored.request('/sync');
      expect((restoredSync['properties'] as List).length, 3);
      expect(
        (restoredSync['bookings'] as List).any(
          (row) => row['guest'] == 'Replacement',
        ),
        isTrue,
      );
      expect(jsonDecode(saved!)['schema_version'], 1);
    },
  );
}

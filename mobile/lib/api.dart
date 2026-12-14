import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'models.dart';
import 'local_test_backend.dart';
import 'local_test_config.dart';

const localTestToken = 'rawq-local-test-session-v1';
const localTestBuild = bool.fromEnvironment('RAWQ_LOCAL_TEST_ACCOUNT');

class ApiException implements Exception {
  final String message, code;
  final int status;
  ApiException(this.message, {this.code = '', this.status = 0});
  @override
  String toString() => message;
}

abstract class SessionStore {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> clear();
  Future<String?> readEndpoint() async => null;
  Future<void> writeEndpoint(String value) async {}
  Future<String?> readTestSnapshot() async => null;
  Future<void> writeTestSnapshot(String value) async {}
}

class SecureSessionStore implements SessionStore {
  final FlutterSecureStorage storage;
  SecureSessionStore({FlutterSecureStorage? storage})
    : storage = storage ?? const FlutterSecureStorage();
  @override
  Future<String?> read() => storage.read(key: 'rawq_session');
  @override
  Future<void> write(String token) =>
      storage.write(key: 'rawq_session', value: token);
  @override
  Future<void> clear() => storage.delete(key: 'rawq_session');
  @override
  Future<String?> readEndpoint() => storage.read(key: 'rawq_dev_endpoint');
  @override
  Future<void> writeEndpoint(String value) =>
      storage.write(key: 'rawq_dev_endpoint', value: value);
  @override
  Future<String?> readTestSnapshot() => storage.read(key: 'rawq_test_data_v1');
  @override
  Future<void> writeTestSnapshot(String value) =>
      storage.write(key: 'rawq_test_data_v1', value: value);
}

class Api {
  String baseUrl;
  final http.Client client;
  final SessionStore store;
  final bool localTestAccountEnabled;
  final String localTestPassword;
  LocalTestBackend? _localTest;
  String? token;
  Api({
    required this.baseUrl,
    http.Client? client,
    SessionStore? store,
    this.localTestAccountEnabled = localTestBuild,
    this.localTestPassword = configuredLocalTestPassword,
  }) : client = client ?? http.Client(),
       store = store ?? SecureSessionStore();
  Future<LocalTestBackend> _testBackend() async {
    if (_localTest != null) return _localTest!;
    final backend = LocalTestBackend(
      save: store.writeTestSnapshot,
      password: localTestPassword,
    );
    await backend.open(await store.readTestSnapshot());
    return _localTest = backend;
  }

  Future<Json> request(String path, {String method = 'GET', Json? body}) async {
    if (localTestAccountEnabled &&
        method == 'POST' &&
        path == '/auth/login' &&
        (body?['email'] as String? ?? '').trim().toLowerCase() == 'yazan1') {
      if (localTestPassword.isEmpty || body?['password'] != localTestPassword) {
        throw ApiException(
          'البريد أو كلمة المرور غير صحيح',
          code: 'BAD_CREDENTIALS',
          status: 401,
        );
      }
      final backend = await _testBackend();
      final data = await backend.request('/sync');
      return {'token': localTestToken, 'user': data['user']};
    }
    if (token == localTestToken) {
      if (!localTestAccountEnabled || localTestPassword.isEmpty) {
        throw ApiException('انتهت الجلسة. سجّل الدخول مجدداً', status: 401);
      }
      try {
        return await (await _testBackend()).request(
          path,
          method: method,
          body: body,
        );
      } on LocalTestException catch (e) {
        throw ApiException(
          e.message,
          code: 'LOCAL_TEST_VALIDATION',
          status: 422,
        );
      }
    }
    final uri = Uri.parse('$baseUrl$path');
    if (kReleaseMode && uri.scheme != 'https') {
      throw ApiException('يحتاج إصدار التطبيق إلى اتصال HTTPS آمن');
    }
    try {
      final req = http.Request(method, uri)
        ..headers['Accept'] = 'application/json';
      if (token != null) req.headers['Authorization'] = 'Bearer $token';
      if (body != null) {
        req.headers['Content-Type'] = 'application/json';
        req.body = jsonEncode(body);
      }
      final response = await http.Response.fromStream(
        await client.send(req).timeout(const Duration(seconds: 20)),
      ).timeout(const Duration(seconds: 20));
      Json data;
      try {
        data = Json.from(jsonDecode(response.body));
      } catch (_) {
        throw ApiException(
          'استجابة الخادم غير متوقعة. حاول لاحقاً',
          status: response.statusCode,
        );
      }
      if (response.statusCode >= 400) {
        final error = data['error'] as Map?;
        throw ApiException(
          error?['message'] ?? 'تعذر إكمال الطلب',
          code: error?['code'] ?? '',
          status: response.statusCode,
        );
      }
      return data;
    } on TimeoutException {
      throw ApiException('الاتصال أخذ وقتاً طويلاً. تحقق من الإنترنت');
    } on http.ClientException {
      throw ApiException(
        'تعذر الاتصال بالخادم. تحقق من الإنترنت وعنوان الخدمة',
      );
    }
  }

  void close() => client.close();
}

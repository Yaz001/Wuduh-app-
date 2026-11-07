import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'models.dart';
import 'demo.dart';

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
  Future<String?> readDemo() async => null;
  Future<void> writeDemo(String value) async {}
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
  Future<String?> readDemo() => storage.read(key: 'rawq_demo_data');
  @override
  Future<void> writeDemo(String value) =>
      storage.write(key: 'rawq_demo_data', value: value);
  @override
  Future<String?> readEndpoint() => storage.read(key: 'rawq_dev_endpoint');
  @override
  Future<void> writeEndpoint(String value) =>
      storage.write(key: 'rawq_dev_endpoint', value: value);
}

class Api {
  String baseUrl;
  final http.Client client;
  final SessionStore store;
  String? token;
  late final DemoBackend demo;
  bool get isDemo => token == 'rawq-demo-local-session';
  Api({required this.baseUrl, http.Client? client, SessionStore? store})
    : client = client ?? http.Client(),
      store = store ?? SecureSessionStore() {
    demo = DemoBackend(save: this.store.writeDemo);
  }
  Future<Json> request(String path, {String method = 'GET', Json? body}) async {
    if (isDemo) {
      try {
        return await demo.request(path, method: method, body: body);
      } on DemoException catch (e) {
        throw ApiException(e.message);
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

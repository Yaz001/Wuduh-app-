import 'package:flutter/foundation.dart';
import 'api.dart';
import 'models.dart';

class RawqController extends ChangeNotifier {
  final Api api;
  RawqController(this.api);
  bool starting = true, loading = false;
  String? error;
  Json? user;
  List<Property> properties = [];
  List<Booking> bookings = [];
  List<Expense> expenses = [];
  List<PriceRule> priceRules = [];
  List<AppNotice> notices = [];
  Report? report;
  DateTime reportMonth = muscatToday();
  String today = dayKey(muscatToday());
  Future<void>? _refreshTask;
  int _generation = 0;
  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  bool get signedIn => api.token != null;
  int get unread => notices.where((n) => !n.read).length;
  String propertyName(String id) =>
      properties.where((p) => p.id == id).firstOrNull?.name ?? 'شاليه';
  Future<void> initialize() async {
    try {
      if (!kReleaseMode) {
        final endpoint = await api.store.readEndpoint();
        if (endpoint != null && endpoint.isNotEmpty) api.baseUrl = endpoint;
      }
      api.token = await api.store.read();
      if (api.isDemo) await api.demo.open(await api.store.readDemo());
      if (signedIn) await refresh();
    } catch (_) {
      error = 'تعذر فتح الجلسة المحفوظة. حاول مجدداً';
    } finally {
      starting = false;
      notifyListeners();
    }
  }

  Future<void> authenticate({
    required bool register,
    required String name,
    required String email,
    required String password,
  }) async {
    if (email.toLowerCase() == 'demo@rawq.app') {
      if (password != 'RawqDemo123') {
        throw ApiException('كلمة مرور التجربة: RawqDemo123');
      }
      await enterDemo();
      return;
    }
    final result = await api.request(
      '/auth/${register ? 'register' : 'login'}',
      method: 'POST',
      body: {'name': name, 'email': email, 'password': password},
    );
    final token = result['token'] as String;
    await api.store.write(token);
    api.token = token;
    user = Json.from(result['user']);
    _generation++;
    await refresh();
    notifyListeners();
  }

  Future<void> enterDemo() async {
    if (api.token != null && !api.isDemo) {
      throw ApiException('سجّل الخروج من حسابك أولاً لفتح التجربة');
    }
    await api.demo.open(await api.store.readDemo());
    await api.store.write('rawq-demo-local-session');
    api.token = 'rawq-demo-local-session';
    _generation++;
    await refresh();
    notifyListeners();
  }

  Future<void> refresh() {
    return _refreshTask ??= _refresh().whenComplete(() => _refreshTask = null);
  }

  Future<void> _refresh() async {
    if (!signedIn) return;
    final generation = _generation;
    loading = true;
    notifyListeners();
    try {
      final data = await api.request('/sync');
      final reportData = await api.request(
        '/reports?month=${monthKey(reportMonth)}',
      );
      if (generation != _generation) return;
      user = Json.from(data['user']);
      today = data['today'];
      properties = (data['properties'] as List)
          .map((j) => Property.fromJson(Json.from(j)))
          .toList();
      bookings = (data['bookings'] as List)
          .map((j) => Booking.fromJson(Json.from(j)))
          .toList();
      expenses = (data['expenses'] as List)
          .map((j) => Expense.fromJson(Json.from(j)))
          .toList();
      priceRules = (data['price_rules'] as List)
          .map((j) => PriceRule.fromJson(Json.from(j)))
          .toList();
      notices = (data['notifications'] as List)
          .map((j) => AppNotice.fromJson(Json.from(j)))
          .toList();
      report = Report.fromJson(reportData);
      error = null;
    } on ApiException catch (e) {
      if (generation == _generation) {
        if (e.status == 401) {
          await _clear();
          error = 'انتهت الجلسة. سجّل الدخول مجدداً';
          notifyListeners();
        } else {
          error = e.message;
        }
      }
    } catch (_) {
      if (generation == _generation) {
        error = 'تعذر تحميل البيانات. اسحب الصفحة للمحاولة';
      }
    } finally {
      if (generation == _generation) {
        loading = false;
        notifyListeners();
      }
    }
  }

  Future<void> mutate(String path, {String method = 'POST', Json? body}) async {
    await api.request(path, method: method, body: body);
    await refresh();
  }

  Future<void> selectReportMonth(DateTime date) async {
    reportMonth = DateTime(date.year, date.month, 1);
    await refresh();
  }

  Future<void> logout() async {
    await api.request('/auth/logout', method: 'POST', body: {});
    await _clear();
    notifyListeners();
  }

  Future<void> forgetLocalSession() async {
    await _clear();
    notifyListeners();
  }

  Future<void> deleteAccount(String password) async {
    await api.request(
      '/account',
      method: 'DELETE',
      body: {'password': password},
    );
    await _clear();
    notifyListeners();
  }

  Future<void> _clear() async {
    _generation++;
    api.token = null;
    await api.store.clear();
    user = null;
    properties = [];
    bookings = [];
    expenses = [];
    priceRules = [];
    notices = [];
    report = null;
    loading = false;
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    api.close();
    super.dispose();
  }
}

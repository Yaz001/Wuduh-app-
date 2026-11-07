import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'api.dart';
import 'controller.dart';
import 'models.dart';
import 'ui.dart';
import 'screens/pages.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RawqApp());
}

String apiBase() {
  const configured = String.fromEnvironment('API_BASE_URL');
  if (configured.isNotEmpty) return configured.replaceFirst(RegExp(r'/$'), '');
  return !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? 'http://10.0.2.2:8080/v1'
      : 'http://127.0.0.1:8080/v1';
}

class RawqApp extends StatefulWidget {
  final RawqController? controller;
  const RawqApp({super.key, this.controller});
  @override
  State<RawqApp> createState() => _RawqAppState();
}

class _RawqAppState extends State<RawqApp> {
  late final RawqController data;
  @override
  void initState() {
    super.initState();
    data = widget.controller ?? RawqController(Api(baseUrl: apiBase()));
    data.initialize();
  }

  @override
  void dispose() {
    if (widget.controller == null) data.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => MaterialApp(
    title: 'رَوق',
    debugShowCheckedModeBanner: false,
    theme: rawqTheme(),
    locale: const Locale('ar', 'OM'),
    supportedLocales: const [Locale('ar', 'OM'), Locale('ar'), Locale('en')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: AnimatedBuilder(
      animation: data,
      builder: (c, _) {
        if (data.starting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return data.signedIn ? AppShell(data) : AuthPage(data);
      },
    ),
  );
}

class AuthPage extends StatefulWidget {
  final RawqController data;
  const AuthPage(this.data, {super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final form = GlobalKey<FormState>(),
      name = TextEditingController(),
      email = TextEditingController(),
      password = TextEditingController();
  bool register = false, busy = false, obscure = true;
  String? error;
  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.data.authenticate(
        register: register,
        name: name.text.trim(),
        email: email.text.trim(),
        password: password.text,
      );
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> connectionSettings() async {
    final field = TextEditingController(text: widget.data.api.baseUrl);
    String? validation;
    await showDialog<void>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => AlertDialog(
          title: const Text('اتصال نسخة التجربة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'أدخل عنوان الخادم الذي شغّلته، وينتهي بـ /v1. يجب أن يكون الهاتف والخادم متصلين بالشبكة المناسبة.',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: field,
                textDirection: TextDirection.ltr,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: 'API URL',
                  errorText: validation,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('رجوع'),
            ),
            FilledButton(
              onPressed: () async {
                final value = field.text.trim().replaceFirst(RegExp(r'/$'), '');
                final uri = Uri.tryParse(value);
                if (uri == null ||
                    !['http', 'https'].contains(uri.scheme) ||
                    uri.host.isEmpty ||
                    !uri.path.endsWith('/v1') ||
                    uri.userInfo.isNotEmpty) {
                  set(
                    () => validation = 'اكتب عنوان http أو https ينتهي بـ /v1',
                  );
                  return;
                }
                await widget.data.api.store.writeEndpoint(value);
                widget.data.api.baseUrl = value;
                if (c.mounted) Navigator.pop(c);
              },
              child: const Text('حفظ الاتصال'),
            ),
          ],
        ),
      ),
    );
    field.dispose();
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: AutofillGroup(
              child: Form(
                key: form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 28),
                    const Align(
                      alignment: Alignment.centerRight,
                      child: Icon(CupertinoIcons.house, size: 38, color: green),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'رَوق',
                      style: TextStyle(
                        fontSize: 47,
                        fontWeight: FontWeight.w700,
                        color: green,
                      ),
                    ),
                    const Text(
                      'شاليهاتك، بكل هدوء.',
                      style: TextStyle(color: muted, fontSize: 15),
                    ),
                    const SizedBox(height: 20),
                    OutlinedButton.icon(
                      onPressed: busy
                          ? null
                          : () async {
                              setState(() {
                                busy = true;
                                error = null;
                              });
                              try {
                                await widget.data.enterDemo();
                              } catch (e) {
                                if (mounted) {
                                  setState(() => error = e.toString());
                                }
                              } finally {
                                if (mounted) setState(() => busy = false);
                              }
                            },
                      icon: const Icon(CupertinoIcons.play_circle, size: 19),
                      label: const Text('تجربة بدون إنترنت'),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'حساب جاهز ببيانات تجريبية محفوظة على جهازك',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11, color: muted),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      register ? 'نبدأ مساحتك الخاصة' : 'أهلاً بعودتك',
                      style: Theme.of(c).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 9),
                    const Text(
                      'حجوزاتك وأسعارك ومصاريفك، في مكان واحد.',
                      style: TextStyle(color: muted, fontSize: 13),
                    ),
                    const SizedBox(height: 25),
                    if (register) ...[
                      TextFormField(
                        controller: name,
                        enabled: !busy,
                        autofillHints: const [AutofillHints.name],
                        maxLength: 70,
                        decoration: const InputDecoration(
                          labelText: 'اسمك',
                          counterText: '',
                        ),
                        validator: (v) => register && (v ?? '').trim().isEmpty
                            ? 'اكتب اسمك'
                            : null,
                      ),
                      const SizedBox(height: 15),
                    ],
                    TextFormField(
                      controller: email,
                      enabled: !busy,
                      autofillHints: const [AutofillHints.email],
                      keyboardType: TextInputType.emailAddress,
                      textDirection: TextDirection.ltr,
                      maxLength: 254,
                      decoration: const InputDecoration(
                        labelText: 'البريد الإلكتروني',
                        counterText: '',
                      ),
                      validator: (v) =>
                          RegExp(
                            r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                          ).hasMatch((v ?? '').trim())
                          ? null
                          : 'اكتب بريداً إلكترونياً صحيحاً',
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: password,
                      enabled: !busy,
                      obscureText: obscure,
                      autofillHints: [
                        register
                            ? AutofillHints.newPassword
                            : AutofillHints.password,
                      ],
                      maxLength: 128,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) {
                        if (!busy) submit();
                      },
                      decoration: InputDecoration(
                        labelText: 'كلمة المرور',
                        counterText: '',
                        helperText: register ? '١٠ أحرف على الأقل' : null,
                        suffixIcon: IconButton(
                          tooltip: obscure
                              ? 'إظهار كلمة المرور'
                              : 'إخفاء كلمة المرور',
                          onPressed: () => setState(() => obscure = !obscure),
                          icon: Icon(
                            obscure
                                ? CupertinoIcons.eye
                                : CupertinoIcons.eye_slash,
                            size: 19,
                          ),
                        ),
                      ),
                      validator: (v) => (v ?? '').length < 10
                          ? 'كلمة المرور ١٠ أحرف على الأقل'
                          : null,
                    ),
                    if (error ?? widget.data.error
                        case final String message) ...[
                      const SizedBox(height: 14),
                      Text(
                        message,
                        style: const TextStyle(color: Color(0xffa44636)),
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: busy ? null : submit,
                      child: busy
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(register ? 'إنشاء حساب' : 'دخول'),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: busy
                          ? null
                          : () => setState(() {
                              register = !register;
                              error = null;
                              form.currentState?.reset();
                            }),
                      child: Text(
                        register
                            ? 'عندك حساب؟ سجّل الدخول'
                            : 'أول زيارة؟ أنشئ حسابك',
                      ),
                    ),
                    const SizedBox(height: 30),
                    if (!kReleaseMode)
                      TextButton(
                        onPressed: busy ? null : connectionSettings,
                        child: const Text(
                          'إعداد اتصال التجربة',
                          style: TextStyle(fontSize: 11, color: muted),
                        ),
                      ),
                    const Text(
                      'بيانات شاليهاتك خاصة بحسابك.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: muted, fontSize: 11, height: 1.8),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class AppShell extends StatefulWidget {
  final RawqController data;
  const AppShell(this.data, {super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  int tab = 0;
  Timer? timer;
  bool foreground = true;
  RawqController get data => widget.data;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (foreground && data.signedIn) data.refresh();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    foreground = state == AppLifecycleState.resumed;
    if (foreground) data.refresh();
  }

  @override
  void dispose() {
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void navigate(int index) {
    setState(() => tab = index);
    if (index == 0 &&
        monthKey(data.reportMonth) != data.today.substring(0, 7)) {
      data.selectReportMonth(DateTime.parse(data.today));
    }
  }

  Future<void> account() async {
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (c) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                data.user?['name'] ?? 'حسابي',
                style: Theme.of(c).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                data.user?['email'] ?? '',
                style: const TextStyle(color: muted),
              ),
              const SizedBox(height: 20),
              const Text(
                'الإشعارات داخل التطبيق تتحدّث عند فتحه وأثناء استخدامه. لا يتم إرسال إشعارات نظام عندما يكون التطبيق مغلقاً.',
                style: TextStyle(color: muted, fontSize: 12),
              ),
              const SizedBox(height: 20),
              if (!data.api.isDemo)
                OutlinedButton(
                  onPressed: () async {
                    try {
                      await data.forgetLocalSession();
                      await data.enterDemo();
                      if (c.mounted) Navigator.pop(c);
                    } catch (e) {
                      if (c.mounted) showError(c, e);
                    }
                  },
                  child: const Text('فتح حساب التجربة بدون إنترنت'),
                ),
              OutlinedButton(
                onPressed: () async {
                  try {
                    await data.logout();
                    if (c.mounted) Navigator.pop(c);
                  } catch (e) {
                    if (c.mounted) showError(c, e);
                  }
                },
                child: const Text('تسجيل الخروج'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(c);
                  deleteAccount();
                },
                child: const Text(
                  'حذف الحساب وبياناته',
                  style: TextStyle(color: Color(0xffa45f4b)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> deleteAccount() async {
    final controller = TextEditingController();
    bool busy = false;
    String? error;
    await showDialog<void>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => AlertDialog(
          title: const Text('حذف الحساب؟'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'سيتم حذف كل الشاليهات والحجوزات والمصاريف نهائياً. صدّر سجلاتك أولاً إذا كنت تحتاجها.',
              ),
              const SizedBox(height: 15),
              TextField(
                controller: controller,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'كلمة المرور'),
              ),
              if (error != null) ...[
                const SizedBox(height: 12),
                Text(error!, style: const TextStyle(color: Color(0xffa45f4b))),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: busy ? null : () => Navigator.pop(c),
              child: const Text('رجوع'),
            ),
            FilledButton(
              onPressed: busy
                  ? null
                  : () async {
                      set(() => busy = true);
                      try {
                        await data.deleteAccount(controller.text);
                        if (c.mounted) Navigator.pop(c);
                      } catch (e) {
                        if (c.mounted) set(() => error = e.toString());
                      } finally {
                        if (c.mounted) set(() => busy = false);
                      }
                    },
              child: Text(busy ? 'جاري الحذف…' : 'حذف نهائي'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final page = switch (tab) {
      0 => HomePage(
        data,
        showBookings: () => navigate(1),
        showProperties: () => navigate(2),
      ),
      1 => CalendarPage(data),
      2 => PropertiesPage(data),
      3 => ExpensesPage(data),
      _ => ReportsPage(data),
    };
    return Scaffold(
      appBar: AppBar(
        backgroundColor: canvas,
        surfaceTintColor: Colors.transparent,
        toolbarHeight: 68,
        title: const Text(
          'رَوق',
          style: TextStyle(
            fontSize: 30,
            color: green,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              c,
              CupertinoPageRoute<void>(builder: (_) => NoticesPage(data)),
            ),
            tooltip: 'الإشعارات',
            icon: Badge(
              isLabelVisible: data.unread > 0,
              label: Text('${data.unread}'),
              child: const Icon(CupertinoIcons.bell, size: 22),
            ),
          ),
          IconButton(
            onPressed: account,
            tooltip: 'حسابي',
            icon: const Icon(CupertinoIcons.person_crop_circle, size: 24),
          ),
          const SizedBox(width: 8),
        ],
        bottom: data.loading
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(minHeight: 2),
              )
            : null,
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            if (data.api.isDemo)
              Container(
                width: double.infinity,
                color: softGreen,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 3,
                ),
                child: const Text(
                  'حساب تجريبي · البيانات على هذا الجهاز فقط',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: green),
                ),
              ),
            if (data.error != null)
              Material(
                color: const Color(0xfffff1dc),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 5,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          data.error!,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      TextButton(
                        onPressed: data.loading ? null : data.refresh,
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: data.refresh,
                child: AnimatedSwitcher(
                  duration: motion(c, 180),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween(
                        begin: const Offset(0, .015),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: tab == 2 || tab == 4
                      ? Padding(
                          key: ValueKey(tab),
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 720),
                              child: page,
                            ),
                          ),
                        )
                      : ListView(
                          key: ValueKey(tab),
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                          children: [
                            Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 720,
                                ),
                                child: page,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: line)),
        ),
        child: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: navigate,
          destinations: const [
            NavigationDestination(
              icon: Icon(CupertinoIcons.square_grid_2x2, size: 21),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(CupertinoIcons.calendar, size: 21),
              label: 'الحجوزات',
            ),
            NavigationDestination(
              icon: Icon(CupertinoIcons.house, size: 21),
              label: 'شاليهاتي',
            ),
            NavigationDestination(
              icon: Icon(CupertinoIcons.creditcard, size: 21),
              label: 'المصاريف',
            ),
            NavigationDestination(
              icon: Icon(CupertinoIcons.chart_bar, size: 21),
              label: 'التقارير',
            ),
          ],
        ),
      ),
    );
  }
}

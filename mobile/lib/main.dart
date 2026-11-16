import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'api.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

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
  final Locale? locale;
  final ThemeMode? themeMode;
  const RawqApp({super.key, this.controller, this.locale, this.themeMode});
  @override
  State<RawqApp> createState() => _RawqAppState();
}

class _RawqAppState extends State<RawqApp> {
  late final RawqController data;
  final settings = PresentationSettings(storage: const FlutterSecureStorage());
  @override
  void initState() {
    super.initState();
    data = widget.controller ?? RawqController(Api(baseUrl: apiBase()));
    data.initialize();
    settings.restore();
  }

  @override
  void dispose() {
    if (widget.controller == null) data.dispose();
    settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => PresentationScope(
    settings: settings,
    child: AnimatedBuilder(
      animation: settings,
      builder: (c, _) => MaterialApp(
        title: 'رَوق',
        debugShowCheckedModeBanner: false,
        theme: rawqTheme(
          languageCode: (widget.locale ?? settings.locale).languageCode,
        ),
        darkTheme: rawqTheme(
          brightness: Brightness.dark,
          languageCode: (widget.locale ?? settings.locale).languageCode,
        ),
        highContrastTheme: rawqTheme(
          highContrast: true,
          languageCode: (widget.locale ?? settings.locale).languageCode,
        ),
        highContrastDarkTheme: rawqTheme(
          brightness: Brightness.dark,
          highContrast: true,
          languageCode: (widget.locale ?? settings.locale).languageCode,
        ),
        themeMode: widget.themeMode ?? settings.mode,
        themeAnimationDuration: MediaQuery.maybeOf(c)?.disableAnimations == true
            ? Duration.zero
            : const Duration(milliseconds: 240),
        locale: widget.locale ?? settings.locale,
        supportedLocales: const [
          Locale('ar', 'OM'),
          Locale('ar'),
          Locale('en'),
        ],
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
                body: Center(child: CupertinoActivityIndicator(radius: 12)),
              );
            }
            return data.signedIn ? AppShell(data) : AuthPage(data);
          },
        ),
      ),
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
          scrollable: true,
          title: AppText(tr(context, 'اتصال الخادم')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                tr(
                  context,
                  'أدخل عنوان الخادم الذي شغّلته، وينتهي بـ /v1. يجب أن يكون الهاتف والخادم متصلين بالشبكة المناسبة.',
                ),
                style: TextStyle(fontSize: 13),
              ),
              SizedBox(height: 15),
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
              child: AppText(tr(context, 'رجوع')),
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
                    () => validation = tr(
                      context,
                      'اكتب عنوان http أو https ينتهي بـ /v1',
                    ),
                  );
                  return;
                }
                await widget.data.api.store.writeEndpoint(value);
                widget.data.api.baseUrl = value;
                if (c.mounted) Navigator.pop(c);
              },
              child: AppText(tr(context, 'حفظ الاتصال')),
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
          padding: EdgeInsets.all(25),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 430),
            child: AutofillGroup(
              child: Form(
                key: form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: AppIconButton(
                        onPressed: () => showAppearance(c),
                        tooltip: 'المظهر واللغة',
                        icon: const Icon(
                          CupertinoIcons.slider_horizontal_3,
                          size: 21,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Icon(
                        CupertinoIcons.house,
                        size: 38,
                        color: context.palette.green,
                      ),
                    ),
                    SizedBox(height: 14),
                    AppText(
                      tr(context, 'رَوق'),
                      style: TextStyle(
                        fontSize: 47,
                        fontWeight: FontWeight.w700,
                        color: context.palette.green,
                      ),
                    ),
                    AppText(
                      tr(context, 'شاليهاتك، بكل هدوء.'),
                      style: TextStyle(
                        color: context.palette.muted,
                        fontSize: 15,
                      ),
                    ),
                    SizedBox(height: 20),
                    const SizedBox(height: 24),
                    AppText(
                      register
                          ? tr(context, 'نبدأ مساحتك الخاصة')
                          : tr(context, 'أهلاً بعودتك'),
                      style: Theme.of(c).textTheme.headlineMedium,
                    ),
                    SizedBox(height: 9),
                    AppText(
                      tr(context, 'حجوزاتك وأسعارك ومصاريفك، في مكان واحد.'),
                      style: TextStyle(
                        color: context.palette.muted,
                        fontSize: 13,
                      ),
                    ),
                    SizedBox(height: 25),
                    if (register) ...[
                      TextFormField(
                        controller: name,
                        enabled: !busy,
                        autofillHints: [AutofillHints.name],
                        maxLength: 70,
                        decoration: InputDecoration(
                          labelText: tr(context, 'اسمك'),
                          counterText: '',
                        ),
                        validator: (v) => register && (v ?? '').trim().isEmpty
                            ? tr(context, 'اكتب اسمك')
                            : null,
                      ),
                      SizedBox(height: 15),
                    ],
                    TextFormField(
                      controller: email,
                      enabled: !busy,
                      autofillHints: [
                        register ? AutofillHints.email : AutofillHints.username,
                      ],
                      keyboardType: TextInputType.emailAddress,
                      textDirection: TextDirection.ltr,
                      maxLength: 254,
                      decoration: InputDecoration(
                        labelText: tr(
                          context,
                          register
                              ? 'البريد الإلكتروني'
                              : 'البريد الإلكتروني أو اسم المستخدم',
                        ),
                        counterText: '',
                      ),
                      validator: (v) =>
                          RegExp(
                                r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                              ).hasMatch((v ?? '').trim()) ||
                              (!register &&
                                  RegExp(
                                    r'^[A-Za-z][A-Za-z0-9_]{2,31}$',
                                  ).hasMatch((v ?? '').trim()))
                          ? null
                          : tr(
                              context,
                              register
                                  ? 'اكتب بريداً إلكترونياً صحيحاً'
                                  : 'أدخل بريدك أو اسم المستخدم',
                            ),
                    ),
                    SizedBox(height: 15),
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
                        labelText: tr(context, 'كلمة المرور'),
                        counterText: '',
                        helperText: register
                            ? tr(context, '١٠ أحرف على الأقل')
                            : null,
                        suffixIcon: AppIconButton(
                          tooltip: obscure
                              ? tr(context, 'إظهار كلمة المرور')
                              : tr(context, 'إخفاء كلمة المرور'),
                          onPressed: () => setState(() => obscure = !obscure),
                          icon: Icon(
                            obscure
                                ? CupertinoIcons.eye
                                : CupertinoIcons.eye_slash,
                            size: 19,
                          ),
                        ),
                      ),
                      validator: (v) => (v ?? '').length < (register ? 10 : 1)
                          ? tr(
                              context,
                              register
                                  ? 'كلمة المرور ١٠ أحرف على الأقل'
                                  : 'اكتب كلمة المرور',
                            )
                          : null,
                    ),
                    if (error ?? widget.data.error
                        case final String message) ...[
                      SizedBox(height: 14),
                      AppText(
                        message,
                        style: TextStyle(color: context.palette.danger),
                      ),
                    ],
                    SizedBox(height: 24),
                    FilledButton(
                      onPressed: busy ? null : submit,
                      child: busy
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: AdaptiveProgress(strokeWidth: 2),
                            )
                          : AppText(
                              register
                                  ? tr(context, 'إنشاء حساب')
                                  : tr(context, 'دخول'),
                            ),
                    ),
                    SizedBox(height: 10),
                    TextButton(
                      onPressed: busy
                          ? null
                          : () => setState(() {
                              register = !register;
                              error = null;
                              form.currentState?.reset();
                            }),
                      child: AppText(
                        register
                            ? tr(context, 'عندك حساب؟ سجّل الدخول')
                            : tr(context, 'أول زيارة؟ أنشئ حسابك'),
                      ),
                    ),
                    SizedBox(height: 30),
                    if (!kReleaseMode)
                      TextButton(
                        onPressed: busy ? null : connectionSettings,
                        child: AppText(
                          tr(context, 'إعداد اتصال الخادم'),
                          style: TextStyle(
                            fontSize: 11,
                            color: context.palette.muted,
                          ),
                        ),
                      ),
                    AppText(
                      tr(context, 'بيانات شاليهاتك خاصة بحسابك.'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: context.palette.muted,
                        fontSize: 11,
                        height: 1.8,
                      ),
                    ),
                    SizedBox(height: 20),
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
    timer = Timer.periodic(Duration(seconds: 30), (_) {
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
    await showRawqSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (c) => SingleChildScrollView(
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(22, 0, 22, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppText(
                  data.user?['name'] ?? tr(context, 'حسابي'),
                  style: Theme.of(c).textTheme.titleLarge,
                ),
                SizedBox(height: 6),
                AppText(
                  data.user?['email'] ?? '',
                  style: TextStyle(color: context.palette.muted),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(
                    CupertinoIcons.slider_horizontal_3,
                    size: 20,
                  ),
                  title: const AppText('المظهر واللغة'),
                  trailing: Icon(nextIcon(c), size: 16),
                  onTap: () => showAppearance(c),
                ),
                SizedBox(height: 20),
                AppText(
                  tr(
                    context,
                    'الإشعارات داخل التطبيق تتحدّث عند فتحه وأثناء استخدامه. لا يتم إرسال إشعارات نظام عندما يكون التطبيق مغلقاً.',
                  ),
                  style: TextStyle(color: context.palette.muted, fontSize: 12),
                ),
                SizedBox(height: 20),
                OutlinedButton(
                  onPressed: () async {
                    try {
                      await data.logout();
                      if (c.mounted) Navigator.pop(c);
                    } catch (e) {
                      if (c.mounted) showError(c, e);
                    }
                  },
                  child: AppText(tr(context, 'تسجيل الخروج')),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(c);
                    deleteAccount();
                  },
                  child: AppText(
                    tr(context, 'حذف الحساب وبياناته'),
                    style: TextStyle(color: context.palette.danger),
                  ),
                ),
              ],
            ),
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
          scrollable: true,
          title: AppText(tr(context, 'حذف الحساب؟')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                tr(
                  context,
                  'سيتم حذف كل الشاليهات والحجوزات والمصاريف نهائياً. صدّر سجلاتك أولاً إذا كنت تحتاجها.',
                ),
              ),
              SizedBox(height: 15),
              TextField(
                controller: controller,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: tr(context, 'كلمة المرور'),
                ),
              ),
              if (error != null) ...[
                SizedBox(height: 12),
                AppText(
                  error!,
                  style: TextStyle(color: context.palette.danger),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: busy ? null : () => Navigator.pop(c),
              child: AppText(tr(context, 'رجوع')),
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
              child: AppText(
                busy ? tr(context, 'جاري الحذف…') : tr(context, 'حذف نهائي'),
              ),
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
        backgroundColor: context.palette.canvas,
        surfaceTintColor: Colors.transparent,
        toolbarHeight: 56,
        title: AppText(
          tr(context, 'رَوق'),
          style: TextStyle(
            fontSize: 26,
            color: context.palette.green,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          AppIconButton(
            onPressed: () => Navigator.push(
              c,
              RawqPageRoute<void>(
                reduceMotion: MediaQuery.disableAnimationsOf(c),
                builder: (_) => NoticesPage(data),
              ),
            ),
            tooltip: tr(context, 'الإشعارات'),
            icon: Badge(
              isLabelVisible: data.unread > 0,
              label: AppText('${data.unread}'),
              child: Icon(CupertinoIcons.bell, size: 22),
            ),
          ),
          AppIconButton(
            onPressed: account,
            tooltip: tr(context, 'حسابي'),
            icon: Icon(CupertinoIcons.person_crop_circle, size: 24),
          ),
          SizedBox(width: 8),
        ],
        bottom: data.loading
            ? PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(minHeight: 2),
              )
            : null,
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            if (data.error != null)
              Material(
                color: context.palette.warning,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                  child: Row(
                    children: [
                      Expanded(
                        child: AppText(
                          data.error!,
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                      TextButton(
                        onPressed: data.loading ? null : data.refresh,
                        child: AppText(tr(context, 'إعادة المحاولة')),
                      ),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: data.refresh,
                child: AnimatedSwitcher(
                  duration: motion(c, 240),
                  switchInCurve: const RawqSpring(),
                  switchOutCurve: Curves.easeOut,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween(
                        begin: Offset(0, .015),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: tab == 2 || tab == 4
                      ? Padding(
                          key: ValueKey(tab),
                          padding: EdgeInsets.fromLTRB(20, 8, 20, 12),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: 720),
                              child: page,
                            ),
                          ),
                        )
                      : ListView(
                          key: ValueKey(tab),
                          physics: AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(20, 20, 20, 28),
                          children: [
                            Center(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: 720),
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
      bottomNavigationBar: RawqTabBar(index: tab, onChanged: navigate),
    );
  }
}

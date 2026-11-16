import 'currency.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Presentation preferences are separate from all authentication and account data.
class PresentationSettings extends ChangeNotifier {
  Locale locale = const Locale('ar', 'OM');
  ThemeMode mode = ThemeMode.system;
  final FlutterSecureStorage? storage;
  bool _disposed = false;
  int _revision = 0;
  PresentationSettings({this.storage});
  Future<void> restore() async {
    final revision = _revision;
    try {
      final value = await storage?.read(key: 'rawq_appearance');
      if (_disposed || revision != _revision || value == null) return;
      final parts = value.split('|');
      locale = parts.first == 'en'
          ? const Locale('en')
          : const Locale('ar', 'OM');
      mode = ThemeMode.values.firstWhere(
        (m) => m.name == parts.last,
        orElse: () => ThemeMode.system,
      );
      notifyListeners();
    } catch (_) {
      /* An unsupported host can still use in-memory preferences. */
    }
  }

  void update({Locale? locale, ThemeMode? mode}) {
    _revision++;
    this.locale = locale ?? this.locale;
    this.mode = mode ?? this.mode;
    notifyListeners();
    _persist();
  }

  Future<void> _persist() async {
    try {
      await storage?.write(
        key: 'rawq_appearance',
        value: '${locale.languageCode}|${mode.name}',
      );
    } catch (_) {
      /* Keep preferences usable without platform storage. */
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class PresentationScope extends InheritedNotifier<PresentationSettings> {
  const PresentationScope({
    super.key,
    required PresentationSettings settings,
    required super.child,
  }) : super(notifier: settings);
  static PresentationSettings? maybeOf(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<PresentationScope>()?.notifier;
}

String language(BuildContext c) => Localizations.localeOf(c).languageCode;
String tr(BuildContext c, String value) {
  if (language(c) != 'en') return value;
  if (value.startsWith('تحقق من ')) {
    return 'Please check ${englishCopy[value.substring(8)] ?? value.substring(8)}';
  }
  if (englishCopy.containsKey(value)) return englishCopy[value]!;
  for (final entry in dynamicCopy.entries) {
    if (value.startsWith(entry.key)) {
      return '${entry.value}${value.substring(entry.key.length)}'.replaceAll(
        'ر.ع',
        'OMR',
      );
    }
  }
  final page = RegExp(r'^شاليه (\d+) من (\d+)$').firstMatch(value);
  if (page != null) return 'Property ${page[1]} of ${page[2]}';
  final expenses = RegExp(r'^(\d+) مصاريف$').firstMatch(value);
  if (expenses != null) return '${expenses[1]} expenses';
  if (value.endsWith(' السابق')) return 'Previous property';
  if (value.endsWith(' التالي')) return 'Next property';
  final arrivals = RegExp(r'^عندك (\d+) وصول اليوم$').firstMatch(value);
  if (arrivals != null) return '${arrivals[1]} arrivals today';
  return value;
}

class AppText extends StatelessWidget {
  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final TextOverflow? overflow;
  final int? maxLines;
  final bool? softWrap;
  final String? semanticsLabel;
  final bool translate;
  const AppText(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.textDirection,
    this.overflow,
    this.maxLines,
    this.softWrap,
    this.semanticsLabel,
    this.translate = true,
  });
  @override
  Widget build(BuildContext c) {
    final text = translate ? tr(c, data) : data;
    final effectiveStyle = DefaultTextStyle.of(c).style
        .merge(style)
        .copyWith(
          fontFamilyFallback: const [
            'RawqArabic',
            'CupertinoSystemText',
            'Roboto',
            'Arial',
          ],
        );
    if (text == 'ر.ع' || text == 'OMR') {
      return OmaniRialSymbol(
        size: effectiveStyle.fontSize ?? 13,
        color: effectiveStyle.color,
      );
    }
    if (!RegExp(r'[0-9٠-٩۰-۹][0-9٠-٩۰-۹,.٬٫]*\s*(ر\.ع|OMR)').hasMatch(text)) {
      return Text(
        text,
        style: effectiveStyle,
        textAlign: textAlign,
        textDirection: textDirection,
        overflow: overflow,
        maxLines: maxLines,
        softWrap: softWrap,
        semanticsLabel: semanticsLabel == null ? null : tr(c, semanticsLabel!),
      );
    }
    return Text.rich(
      TextSpan(children: rialSpans(c, text, effectiveStyle)),
      style: effectiveStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      overflow: overflow,
      maxLines: maxLines,
      softWrap: softWrap,
      semanticsLabel: semanticsLabel == null ? null : tr(c, semanticsLabel!),
    );
  }
}

const dynamicCopy = {
  'الوصول: ': 'Check-in: ',
  'المغادرة: ': 'Check-out: ',
  'الهاتف: ': 'Phone: ',
  'قادم: ': 'Upcoming: ',
  'حجوزاتك القادمة: ': 'Upcoming bookings: ',
  'المواسم · ': 'Seasonal rates · ',
  'الإشغال ': 'Occupancy ',
  'خطأ: ': 'Error: ',
  'التاريخ\n': 'Date\n',
  'الوصول\n': 'Check-in\n',
  'المغادرة\n': 'Check-out\n',
  'حجوزات ': 'Bookings · ',
};
final englishCopy = <String, String>{
  for (final row in _catalog.split('\n').where((s) => s.contains('|')))
    row.split('|').first.replaceAll(r'\n', '\n'): row
        .split('|')
        .last
        .replaceAll(r'\n', '\n'),
};
const _catalog = r'''
المبلغ|Amount

البريد الإلكتروني أو اسم المستخدم|Email or username
أدخل بريدك أو اسم المستخدم|Enter your email or username
اكتب كلمة المرور|Enter your password

اتصال الخادم|Server connection
إعداد اتصال الخادم|Configure server connection

الاسم|Name
الموقع|Location
الوصف|Description
يحتاج إصدار التطبيق إلى اتصال HTTPS آمن|This release requires a secure HTTPS connection
استجابة الخادم غير متوقعة. حاول لاحقاً|Unexpected server response. Please try later
كلمة المرور من ١٠ إلى ١٢٨ حرفاً|Use a password with 10 to 128 characters

البداية|Start
نهاية الموسم|Season end
بداية الموسم|Season start
اختر فترة صحيحة|Choose valid dates
اختر الشاليه|Choose a property
الشاليه محجوز أو محجوب في هذه الفترة|The property is booked or blocked on these dates
هناك موسم مسجّل يتداخل مع هذه الفترة|A seasonal rate already overlaps these dates
أدخل مبلغاً صحيحاً|Enter a valid amount
العنصر غير موجود|Item not found
البريد أو كلمة المرور غير صحيح|Incorrect email or password
هذا البريد مسجّل بالفعل|This email is already registered
تعذر إكمال الطلب. حاول مرة أخرى|Could not complete the request. Please try again
محاولات كثيرة. جرّب لاحقاً|Too many attempts. Please try later
الشاليه غير موجود|Property not found
المصروف غير موجود|Expense not found
الحجز غير موجود|Booking not found
الموسم غير موجود|Season not found

الوصول|Check-in
الشاليه محفوظ؛ تعذر رفع الصورة. يمكنك إضافتها لاحقاً.|Property saved; the photo could not be uploaded. You can add it later.

حذف|Delete
شاليه|Property
الصورة|Photo
الملخص|Summary
وصول|Arrival
المغادرة|Check-out
التاريخ|Date

رَوق|Rawq
الرئيسية|Home
الحجوزات|Bookings
شاليهاتي|Properties
المصاريف|Expenses
التقارير|Reports
الإشعارات|Notifications
حسابي|My account
أهلاً بعودتك|Welcome back
نبدأ مساحتك الخاصة|Your own space
شاليهاتك، بكل هدوء.|Your chalets. In harmony.
حجوزاتك وأسعارك ومصاريفك، في مكان واحد.|Bookings, rates and expenses, together.
اسمك|Your name
اكتب اسمك|Enter your name
البريد الإلكتروني|Email address
كلمة المرور|Password
اكتب بريداً إلكترونياً صحيحاً|Enter a valid email address
كلمة المرور ١٠ أحرف على الأقل|Use at least 10 characters
١٠ أحرف على الأقل|At least 10 characters
إظهار كلمة المرور|Show password
إخفاء كلمة المرور|Hide password
إنشاء حساب|Create account
دخول|Sign in
عندك حساب؟ سجّل الدخول|Already registered? Sign in
أول زيارة؟ أنشئ حسابك|New here? Create an account
بيانات شاليهاتك خاصة بحسابك.|Your property data is private to your account.
أدخل عنوان الخادم الذي شغّلته، وينتهي بـ /v1. يجب أن يكون الهاتف والخادم متصلين بالشبكة المناسبة.|Enter your server URL ending in /v1. This device must be able to reach that server.
اكتب عنوان http أو https ينتهي بـ /v1|Enter an HTTP or HTTPS URL ending in /v1
حفظ الاتصال|Save connection
رجوع|Cancel
تأكيد|Confirm
حفظ|Save
جاري الحفظ…|Saving…
إغلاق|Close
إعادة المحاولة|Try again
تحديث|Refresh
فهمت|Got it
تم الحفظ بنجاح|Saved successfully
صباح الراحة|A calmer day
كل تفاصيل شاليهاتك، بكل هدوء.|Your properties, beautifully in order.
يومك مرتب.|Your day is in order.
شاهد جدول الحجوزات|View bookings
الحجوزات القادمة|Upcoming bookings
الكل|See all
إدارة|Manage
شاليهاتك|Your properties
نبدأ بشاليهك الأول؟|Add your first chalet?
أضف اسمه وأسعاره، ثم سجّل أول حجز.|Add its name and rates, then your first booking.
ما عندك حجوزات قادمة|No upcoming bookings
أضف الحجز عندما يصلك عبر اتصال أو واتساب.|Add bookings received by phone or WhatsApp.
إضافة حجز|Add booking
تعديل الحجز|Edit booking
تفاصيل الحجز|Booking details
فترة صيانة|Maintenance period
إقامة منتهية|Completed stay
حجز قادم|Upcoming
ضيف اليوم|Current guest
ملغى|Cancelled
صيانة|Maintenance
هذا الحجز ملغى|This booking is cancelled
إلغاء الحجز|Cancel booking
إلغاء هذا الحجز؟|Cancel this booking?
ستصبح الفترة متاحة مجدداً. يُحتفظ بالحجز الملغى في السجل.|The dates become available. The cancelled booking stays in your records.
أُلغي الحجز وأصبحت الفترة متاحة|Booking cancelled; dates are available
المتاح والمحجوز، بنظرة واحدة.|Availability at a glance.
هذا اليوم متاح.|This date is available.
إضافة حجز لهذا اليوم|Book this date
الشهر السابق|Previous month
الشهر التالي|Next month
عرض الشاليه|Property
كل الشاليهات|All properties
اضغط على يوم لعرض حجوزاته أو إضافة حجز.|Choose a date to view or add bookings.
لا توجد حجوزات لهذا الشهر|No bookings this month
تنقّل بين الأشهر أو أضف حجزاً جديداً.|Choose another month or add a booking.
إضافة|Add
إضافة شاليه|Add property
أضف أول شاليه|Add your first property
ابدأ من زر إضافة شاليه بالأعلى.|Use Add above to get started.
أيام الأسبوع|Weekdays
الجمعة والسبت|Fri & Sat
تعديل وأسعار|Edit & rates
تعديل الشاليه والأسعار|Edit property & rates
خيارات الشاليه|Property options
إضافة سعر موسمي|Add seasonal rate
المواسم المسجّلة|Seasonal rates
حذف الشاليه|Delete property
حذف الشاليه؟|Delete this property?
يمكن حذف شاليه بلا حجوزات أو مصاريف فقط.|Only properties without bookings or expenses can be deleted.
تم حذف الشاليه|Property deleted
شاليه السابق|Previous property
شاليه التالي|Next property
لا توجد أسعار موسمية مسجّلة.|No seasonal rates yet.
إضافة موسم|Add season
حذف الموسم|Delete season
حذف الموسم؟|Delete this season?
تُستخدم الأسعار العادية في الحجوزات الجديدة.|New bookings will use the regular rates.
كل مصروف، في مكانه.|Every expense, accounted for.
إجمالي هذا الشهر|This month
المصاريف المسجّلة|Recorded expenses
إضافة مصروف|Add expense
تعديل المصروف|Edit expense
حذف المصروف|Delete expense
حذف المصروف؟|Delete this expense?
سيُحدّث التقرير بعد الحذف.|Your report will update after deletion.
ما عندك مصاريف مسجّلة|No expenses yet
سجّل فواتير الماء والكهرباء والعامل وغيرها.|Track water, electricity, cleaning and more.
أضف المصروف على الشاليه الذي يخصّه.\nستجده محسوباً تلقائياً في التقارير.|Assign each expense to its property.\nIt appears in reports automatically.
الإيراد المنفّذ|Recognised revenue
حسب شهر المغادرة|By checkout month
حجوزات الشهر|Monthly bookings
الفائض التشغيلي|Operating surplus
الإيراد − المصاريف|Revenue − expenses
أداء الشاليهات|Property performance
كيف نقرأ التقرير؟|Understanding your report
شرح الأرقام|About these figures
الإشغال|Occupancy
أضف شاليهك لتبدأ التقارير.|Add a property to start your reports.
تصدير كل السجلات CSV|Export all records · CSV
الفائض التشغيلي = إيراد الإقامات المنتهية في الشهر − مصاريف الشهر، قبل التمويل والإهلاك والضرائب وأي مصروف غير مسجّل. قيمة الحجوزات القادمة تظهر منفصلة.|Operating surplus is revenue from stays completed this month minus recorded expenses, before financing, depreciation, taxes and unrecorded costs. Upcoming bookings are shown separately.
تعذر تصدير التقرير. حاول مجدداً|Could not export the report. Please try again.
وصول ضيف اليوم|Guest arriving today
أنت متابع كل شيء|You’re all caught up
ستظهر هنا تحديثات الحجوزات.|Booking updates will appear here.
تسجيل الخروج|Sign out
حذف الحساب وبياناته|Delete account and data
حذف الحساب؟|Delete your account?
حذف نهائي|Delete permanently
جاري الحذف…|Deleting…
سيتم حذف كل الشاليهات والحجوزات والمصاريف نهائياً. صدّر سجلاتك أولاً إذا كنت تحتاجها.|All properties, bookings and expenses will be deleted permanently. Export your records first if needed.
الإشعارات داخل التطبيق تتحدّث عند فتحه وأثناء استخدامه. لا يتم إرسال إشعارات نظام عندما يكون التطبيق مغلقاً.|In-app notices refresh while you use the app. System push notifications are not sent while the app is closed.
أضف شاليهك أولاً|Add a property first
هذا الحقل مطلوب|This field is required
اكتب مبلغاً صحيحاً، حتى ٣ خانات عشرية|Enter an amount with up to 3 decimal places
اختر صورة أقل من ٢ ميجابايت|Choose an image smaller than 2 MB
تعذر فتح الصور. تحقق من إذن الوصول|Could not open photos. Check photo access.
المغادرة أو نهاية الموسم يجب أن تكون بعد البداية|The end date must be after the start date
أسعار موسم خاص|Seasonal rates
الشاليه|Property
حجب فترة للصيانة|Block dates for maintenance
اسم الشاليه أو المزرعة|Chalet or farm name
سبب الحجب|Reason for blocking
اسم الضيف|Guest name
وصف المصروف|Expense description
اسم الموسم|Season name
الولاية أو الموقع|Town or location
سعر الليلة (ر.ع)|Nightly rate (OMR)
الجمعة والسبت (ر.ع)|Fri & Sat (OMR)
إضافة صورة للشاليه|Add property photo
تغيير الصورة|Change photo
رقم الهاتف (اختياري)|Phone (optional)
نوع المصروف|Expense category
قيمة الحجز كاملة (ر.ع)|Total booking value (OMR)
المبلغ (ر.ع)|Amount (OMR)
ملاحظات (اختياري)|Notes (optional)
السعر مقترح حسب الليالي؛ يمكنك تعديله قبل الحفظ.|Suggested from nightly rates. You can edit before saving.
تاريخ النهاية غير مشمول. السعر الخاص يطبّق على الحجوزات الجديدة فقط.|The end date is excluded. Seasonal rates apply to new bookings only.
العامل والتنظيف|Staff & cleaning
الماء|Water
الكهرباء|Electricity
الإنترنت|Internet
الصيانة|Maintenance
مستلزمات|Supplies
أخرى|Other
المظهر واللغة|Appearance & language
المظهر|Appearance
حسب الجهاز|System
فاتح|Light
داكن|Dark
اللغة|Language
تم|Done
بحث في الحجوزات|Search bookings
بحث في المصاريف|Search expenses
لا توجد نتائج|No results
جرّب كلمة أخرى أو امسح البحث.|Try another word or clear search.
ر.ع|OMR
الاتصال أخذ وقتاً طويلاً. تحقق من الإنترنت|The connection timed out. Check your connection.
تعذر الاتصال بالخادم. تحقق من الإنترنت وعنوان الخدمة|Could not reach the server. Check the connection and service address.
انتهت الجلسة. سجّل الدخول مجدداً|Your session expired. Sign in again.
تعذر تحميل البيانات. اسحب الصفحة للمحاولة|Could not load data. Pull to try again.
تعذر فتح الجلسة المحفوظة. حاول مجدداً|Could not restore your session. Please try again.
''';

import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'models.dart';

const ink = Color(0xff203c34),
    green = Color(0xff28634e),
    muted = Color(0xff66766e),
    canvas = Color(0xfff7f8f5),
    line = Color(0xffe5eae4),
    softGreen = Color(0xffeaf2e9);
ThemeData rawqTheme() => ThemeData(
  useMaterial3: true,
  fontFamily: 'RawqArabic',
  scaffoldBackgroundColor: canvas,
  colorScheme: ColorScheme.fromSeed(
    seedColor: green,
    primary: green,
    surface: canvas,
    onSurface: ink,
  ),
  textTheme: const TextTheme(
    headlineLarge: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      color: ink,
    ),
    headlineMedium: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      color: ink,
    ),
    titleLarge: TextStyle(
      fontSize: 19,
      fontWeight: FontWeight.w700,
      color: ink,
    ),
    titleMedium: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w500,
      color: ink,
    ),
    bodyLarge: TextStyle(fontSize: 15, color: ink),
    bodyMedium: TextStyle(fontSize: 13, color: ink),
    bodySmall: TextStyle(fontSize: 11, color: muted),
  ),
  dividerTheme: const DividerThemeData(color: line, thickness: 1, space: 1),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, 44),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      textStyle: const TextStyle(
        fontFamily: 'RawqArabic',
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, 44),
      side: const BorderSide(color: line),
      foregroundColor: ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: const Color(0xfffafbf8),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    labelStyle: const TextStyle(color: muted, fontSize: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: line),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: line),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: green, width: 1.5),
    ),
  ),
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: canvas,
    showDragHandle: true,
    modalBarrierColor: Color(0x660b241a),
  ),
  snackBarTheme: SnackBarThemeData(
    backgroundColor: green,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  ),
  navigationBarTheme: NavigationBarThemeData(
    height: 72,
    backgroundColor: Colors.white.withValues(alpha: .97),
    indicatorColor: softGreen,
    labelTextStyle: WidgetStateProperty.all(
      const TextStyle(fontFamily: 'RawqArabic', fontSize: 11, color: muted),
    ),
  ),
);
Duration motion(BuildContext c, [int ms = 200]) =>
    MediaQuery.disableAnimationsOf(c)
    ? Duration.zero
    : Duration(milliseconds: ms);
void success(BuildContext c, String message) {
  ScaffoldMessenger.of(c).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          const Icon(
            CupertinoIcons.check_mark_circled,
            color: Colors.white,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
      duration: const Duration(seconds: 3),
    ),
  );
}

void showError(BuildContext c, Object error) {
  ScaffoldMessenger.of(c).showSnackBar(
    SnackBar(
      content: Text(error.toString()),
      backgroundColor: const Color(0xff8a493f),
    ),
  );
}

Future<bool> confirm(
  BuildContext context,
  String title,
  String description, {
  String action = 'تأكيد',
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title, style: const TextStyle(fontSize: 19)),
        content: Text(description),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('رجوع'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

class Surface extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const Surface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });
  @override
  Widget build(BuildContext c) => Material(
    color: Colors.white,
    shape: RoundedRectangleBorder(
      side: const BorderSide(color: line),
      borderRadius: BorderRadius.circular(20),
    ),
    clipBehavior: Clip.antiAlias,
    child: SizedBox(
      width: double.infinity,
      child: Padding(padding: padding, child: child),
    ),
  );
}

class ScreenHeader extends StatelessWidget {
  final String title, subtitle;
  final String? action;
  final VoidCallback? onAction;
  const ScreenHeader(
    this.title,
    this.subtitle, {
    super.key,
    this.action,
    this.onAction,
  });
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.only(bottom: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          displayDate(dayKey(muscatToday())),
          style: const TextStyle(fontSize: 11, color: muted),
        ),
        const SizedBox(height: 9),
        Row(
          children: [
            Expanded(
              child: Text(title, style: Theme.of(c).textTheme.headlineLarge),
            ),
            if (action != null)
              FilledButton.icon(
                onPressed: onAction,
                icon: const Icon(CupertinoIcons.add, size: 17),
                label: Text(action!),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(subtitle, style: const TextStyle(fontSize: 13, color: muted)),
      ],
    ),
  );
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title, description;
  final String? action;
  final VoidCallback? onAction;
  const EmptyState({
    super.key,
    this.icon = CupertinoIcons.calendar,
    required this.title,
    required this.description,
    this.action,
    this.onAction,
  });
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 35, horizontal: 16),
    child: Column(
      children: [
        Icon(icon, size: 35, color: green),
        const SizedBox(height: 15),
        Text(
          title,
          style: Theme.of(c).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 7),
        Text(
          description,
          style: const TextStyle(color: muted),
          textAlign: TextAlign.center,
        ),
        if (action != null) ...[
          const SizedBox(height: 20),
          FilledButton(onPressed: onAction, child: Text(action!)),
        ],
      ],
    ),
  );
}

class MoneyText extends StatelessWidget {
  final int value;
  final double size;
  final Color? color;
  const MoneyText(this.value, {super.key, this.size = 20, this.color});
  @override
  Widget build(BuildContext c) => Wrap(
    spacing: 5,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Semantics(
        label: '${money(value)} ريال عماني',
        child: ExcludeSemantics(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: value.toDouble(), end: value.toDouble()),
            duration: motion(c, 220),
            curve: Curves.easeOutCubic,
            builder: (context, animated, _) => Text(
              money(animated.round()),
              textDirection: TextDirection.ltr,
              style: TextStyle(
                fontFamily: 'RawqArabic',
                fontSize: size,
                fontWeight: FontWeight.w500,
                color: color ?? ink,
              ),
            ),
          ),
        ),
      ),
      const Text('ر.ع', style: TextStyle(color: muted, fontSize: 11)),
    ],
  );
}

class PropertyPhoto extends StatelessWidget {
  final Property property;
  final double height;
  const PropertyPhoto(this.property, {super.key, this.height = 155});
  @override
  Widget build(BuildContext c) => property.photo == null
      ? Image.asset(
          'assets/images/chalet.jpg',
          height: height,
          width: double.infinity,
          fit: BoxFit.cover,
          semanticLabel: 'صورة توضيحية؛ أضف صورة عقارك',
        )
      : Image.memory(
          property.photo!,
          height: height,
          width: double.infinity,
          fit: BoxFit.cover,
          semanticLabel: property.name,
          errorBuilder: (c, e, s) => SizedBox(
            height: height,
            child: const Icon(CupertinoIcons.house, size: 40),
          ),
        );
}

IconData expenseIcon(String category) => switch (category) {
  'الماء' => CupertinoIcons.drop,
  'العامل والتنظيف' => CupertinoIcons.person_2,
  'الصيانة' => CupertinoIcons.wrench,
  'الكهرباء' => CupertinoIcons.bolt,
  'الإنترنت' => CupertinoIcons.wifi,
  _ => CupertinoIcons.creditcard,
};
String csvReport(
  List<Booking> bookings,
  List<Expense> expenses,
  String Function(String) name,
) {
  final rows = <List<Object>>[
    [
      'النوع',
      'الشاليه',
      'الوصف',
      'التاريخ',
      'المغادرة',
      'المبلغ ر.ع',
      'الحالة',
    ],
    ...bookings
        .where((b) => !b.maintenance)
        .map(
          (b) => [
            'حجز',
            name(b.propertyId),
            b.guest,
            b.start,
            b.end,
            money(b.amount),
            b.status,
          ],
        ),
    ...expenses.map(
      (e) => [
        'مصروف',
        name(e.propertyId),
        e.name,
        e.date,
        '',
        money(e.amount),
        '',
      ],
    ),
  ];
  return '\uFEFF${rows.map((r) => r.map(csvCell).join(',')).join('\r\n')}';
}

List<int> csvBytes(String value) => utf8.encode(value);

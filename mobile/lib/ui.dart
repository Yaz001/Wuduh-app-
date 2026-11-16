import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' as intl;

import 'models.dart';
import 'presentation.dart';
export 'presentation.dart';
export 'currency.dart';
import 'currency.dart';

// Legacy token names remain available; presentation resolves semantic colors per context.
const ink = Color(0xff18392e),
    green = Color(0xff25634d),
    muted = Color(0xff637168),
    canvas = Color(0xfff4f6f3),
    line = Color(0xffe3e9e3),
    softGreen = Color(0xffe7f0e8);

class RawqPalette {
  final bool dark, contrast;
  const RawqPalette(this.dark, [this.contrast = false]);
  Color get ink => dark ? const Color(0xffeef5f0) : const Color(0xff18392e);
  Color get green => dark ? const Color(0xff9de4bc) : const Color(0xff25634d);
  Color get muted => contrast
      ? (dark ? const Color(0xffd4ded6) : const Color(0xff394f43))
      : dark
      ? const Color(0xffb1c0b6)
      : const Color(0xff5c6b62);
  Color get canvas => dark ? const Color(0xff0d0e10) : const Color(0xfff4f6f3);
  Color get surface => dark ? const Color(0xff1c1c1e) : Colors.white;
  Color get line => contrast
      ? (dark ? const Color(0xff81978a) : const Color(0xff718376))
      : dark
      ? const Color(0xff38383a)
      : const Color(0xffe2e8e2);
  Color get softGreen =>
      dark ? const Color(0xff253e30) : const Color(0xffe6efe7);
  Color get control => dark ? const Color(0xff2c2c2e) : const Color(0xffedf1ec);
  Color get danger => dark ? const Color(0xffffafa3) : const Color(0xffa3362c);
  Color get warning => dark ? const Color(0xff42361f) : const Color(0xfffff0d7);
}

extension RawqContext on BuildContext {
  RawqPalette get palette => RawqPalette(
    Theme.of(this).brightness == Brightness.dark,
    MediaQuery.highContrastOf(this),
  );
}

ThemeData rawqTheme({
  Brightness brightness = Brightness.light,
  String languageCode = 'ar',
  bool highContrast = false,
}) {
  final p = RawqPalette(brightness == Brightness.dark, highContrast);
  final font = languageCode == 'ar' ? 'RawqArabic' : 'CupertinoSystemText';
  final scheme =
      ColorScheme.fromSeed(
        seedColor: const Color(0xff25634d),
        brightness: brightness,
      ).copyWith(
        primary: p.green,
        onPrimary: brightness == Brightness.dark
            ? const Color(0xff133425)
            : Colors.white,
        surface: p.surface,
        onSurface: p.ink,
        onSurfaceVariant: p.muted,
        outline: p.line,
        error: p.danger,
      );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: font,
    fontFamilyFallback: const [
      'RawqArabic',
      'CupertinoSystemText',
      'Roboto',
      'Arial',
    ],
    scaffoldBackgroundColor: p.canvas,
    colorScheme: scheme,
    cupertinoOverrideTheme: CupertinoThemeData(
      brightness: brightness,
      primaryColor: p.green,
      scaffoldBackgroundColor: p.canvas,
      barBackgroundColor: p.surface,
      textTheme: CupertinoTextThemeData(
        primaryColor: p.green,
        textStyle: TextStyle(
          fontFamily: font,
          fontFamilyFallback: const [
            'RawqArabic',
            'CupertinoSystemText',
            'Roboto',
            'Arial',
          ],
          fontSize: 17,
          color: p.ink,
        ),
        actionTextStyle: TextStyle(
          fontFamily: font,
          fontFamilyFallback: const [
            'RawqArabic',
            'CupertinoSystemText',
            'Roboto',
            'Arial',
          ],
          fontSize: 17,
          color: p.green,
        ),
        pickerTextStyle: TextStyle(
          fontFamily: font,
          fontFamilyFallback: const [
            'RawqArabic',
            'CupertinoSystemText',
            'Roboto',
            'Arial',
          ],
          fontSize: 21,
          color: p.ink,
        ),
        dateTimePickerTextStyle: TextStyle(
          fontFamily: font,
          fontFamilyFallback: const [
            'RawqArabic',
            'CupertinoSystemText',
            'Roboto',
            'Arial',
          ],
          fontSize: 21,
          color: p.ink,
        ),
      ),
    ),
    textTheme: TextTheme(
      headlineLarge: TextStyle(
        fontSize: 30,
        height: 1.35,
        fontWeight: FontWeight.w700,
        letterSpacing: -.6,
        color: p.ink,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        height: 1.35,
        fontWeight: FontWeight.w700,
        letterSpacing: -.4,
        color: p.ink,
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: p.ink,
      ),
      titleMedium: TextStyle(
        fontSize: 15,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: p.ink,
      ),
      bodyLarge: TextStyle(fontSize: 15, height: 1.5, color: p.ink),
      bodyMedium: TextStyle(fontSize: 13, height: 1.45, color: p.ink),
      bodySmall: TextStyle(fontSize: 12, height: 1.4, color: p.muted),
    ),
    appBarTheme: AppBarThemeData(
      backgroundColor: p.canvas,
      foregroundColor: p.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: font,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: p.ink,
      ),
    ),
    dividerTheme: DividerThemeData(color: p.line, thickness: .7, space: 1),
    iconTheme: IconThemeData(color: p.ink, size: 22),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        textStyle: TextStyle(
          fontFamily: font,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        foregroundColor: p.ink,
        side: BorderSide(color: p.line),
        textStyle: TextStyle(
          fontFamily: font,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(44, 44),
        foregroundColor: p.green,
        textStyle: TextStyle(
          fontFamily: font,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      labelStyle: TextStyle(
        fontFamily: font,
        fontFamilyFallback: const ['RawqArabic', 'Roboto'],
        fontSize: 14,
        color: p.muted,
      ),
      hintStyle: TextStyle(
        fontFamily: font,
        fontFamilyFallback: const ['RawqArabic', 'Roboto'],
        color: p.muted,
      ),
      floatingLabelStyle: TextStyle(color: p.green),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.green, width: 1.5),
      ),
      errorMaxLines: 3,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: p.muted.withValues(alpha: .35),
      modalBarrierColor: Colors.black.withValues(alpha: .35),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: p.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: p.green,
      textColor: p.ink,
      minVerticalPadding: 12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: brightness == Brightness.dark
          ? p.control
          : const Color(0xff214d3b),
      contentTextStyle: TextStyle(
        fontFamily: font,
        color: Colors.white,
        fontSize: 13,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: p.green,
      linearTrackColor: p.softGreen,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      },
    ),
  );
}

Duration motion(BuildContext c, [int ms = 220]) =>
    MediaQuery.disableAnimationsOf(c)
    ? Duration.zero
    : Duration(milliseconds: ms);
final _spring = SpringSimulation(
  const SpringDescription(mass: 1, stiffness: 300, damping: 30),
  0,
  1,
  0,
);

class RawqSpring extends Curve {
  const RawqSpring();
  @override
  double transformInternal(double t) => _spring.x(t * .55).clamp(0.0, 1.0);
}

void selectionHaptic(BuildContext c) {
  if (!kIsWeb &&
      !MediaQuery.disableAnimationsOf(c) &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android)) {
    unawaited(HapticFeedback.selectionClick().catchError((Object _) {}));
  }
}

String uiDate(BuildContext c, String date) =>
    intl.DateFormat('d MMMM', language(c)).format(DateTime.parse(date));
IconData previousIcon(BuildContext c) =>
    Directionality.of(c) == TextDirection.rtl
    ? CupertinoIcons.chevron_forward
    : CupertinoIcons.chevron_back;
IconData nextIcon(BuildContext c) => Directionality.of(c) == TextDirection.rtl
    ? CupertinoIcons.chevron_back
    : CupertinoIcons.chevron_forward;

class PressFeedback extends StatefulWidget {
  final Widget child;
  const PressFeedback({super.key, required this.child});
  @override
  State<PressFeedback> createState() => _PressFeedbackState();
}

class _PressFeedbackState extends State<PressFeedback> {
  bool down = false;
  @override
  Widget build(BuildContext c) => Listener(
    onPointerDown: (_) => setState(() => down = true),
    onPointerUp: (_) => setState(() => down = false),
    onPointerCancel: (_) => setState(() => down = false),
    child: AnimatedScale(
      scale: down && !MediaQuery.disableAnimationsOf(c) ? .975 : 1,
      duration: motion(c, 140),
      curve: const RawqSpring(),
      child: widget.child,
    ),
  );
}

class AppIconButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget icon;
  final String? tooltip;
  const AppIconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    this.tooltip,
  });
  @override
  Widget build(BuildContext c) {
    void tap() {
      selectionHaptic(c);
      onPressed?.call();
    }

    final label = tooltip == null ? null : tr(c, tooltip!);
    final button = Theme.of(c).platform == TargetPlatform.iOS
        ? CupertinoButton(
            padding: const EdgeInsets.all(10),
            minimumSize: const Size(44, 44),
            pressedOpacity: MediaQuery.disableAnimationsOf(c) ? 1 : .5,
            onPressed: onPressed == null ? null : tap,
            child: IconTheme(
              data: IconThemeData(
                color: onPressed == null
                    ? c.palette.muted.withValues(alpha: .45)
                    : c.palette.ink,
              ),
              child: icon,
            ),
          )
        : IconButton(
            onPressed: onPressed == null ? null : tap,
            tooltip: label,
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            icon: icon,
          );
    return Semantics(
      button: true,
      label: label,
      child: Theme.of(c).platform == TargetPlatform.iOS && label != null
          ? Tooltip(message: label, child: button)
          : button,
    );
  }
}

/// A clipped, limited Flutter blur, not a native SwiftUI Liquid Glass effect.
class GlassSurface extends StatelessWidget {
  final Widget child;
  final double radius;
  const GlassSurface({super.key, required this.child, this.radius = 28});
  @override
  Widget build(BuildContext c) {
    final opaque =
        MediaQuery.highContrastOf(c) || MediaQuery.accessibleNavigationOf(c);
    final decoration = DecoratedBox(
      decoration: BoxDecoration(
        color: c.palette.surface.withValues(alpha: opaque ? 1 : .86),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: c.palette.surface.withValues(alpha: .6)),
      ),
      child: child,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: c.palette.dark ? .12 : .05),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: opaque
            ? decoration
            : BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: decoration,
              ),
      ),
    );
  }
}

class RawqTabBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;
  const RawqTabBar({super.key, required this.index, required this.onChanged});
  @override
  Widget build(BuildContext c) {
    const labels = ['الرئيسية', 'الحجوزات', 'شاليهاتي', 'المصاريف', 'التقارير'];
    const icons = [
      CupertinoIcons.square_grid_2x2,
      CupertinoIcons.calendar,
      CupertinoIcons.house,
      CupertinoIcons.creditcard,
      CupertinoIcons.chart_bar,
    ];
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: GlassSurface(
              child: SizedBox(
                height: 64,
                child: Row(
                  children: List.generate(
                    5,
                    (i) => Expanded(
                      child: Semantics(
                        selected: index == i,
                        button: true,
                        label: tr(c, labels[i]),
                        excludeSemantics: true,
                        child: PressFeedback(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(24),
                            onTap: () {
                              selectionHaptic(c);
                              onChanged(i);
                            },
                            child: AnimatedContainer(
                              duration: motion(c, 240),
                              curve: const RawqSpring(),
                              margin: const EdgeInsets.all(5),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: index == i
                                    ? c.palette.softGreen
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    icons[i],
                                    size: 21,
                                    color: index == i
                                        ? c.palette.green
                                        : c.palette.muted,
                                  ),
                                  const SizedBox(height: 3),
                                  AppText(
                                    labels[i],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10,
                                      height: 1.2,
                                      fontWeight: index == i
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      color: index == i
                                          ? c.palette.green
                                          : c.palette.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<T?> showRawqSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
  bool useSafeArea = true,
  AnimationStyle? sheetAnimationStyle,
  Color? backgroundColor,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: isScrollControlled,
  useSafeArea: useSafeArea,
  showDragHandle: true,
  backgroundColor: backgroundColor,
  clipBehavior: Clip.antiAlias,
  sheetAnimationStyle:
      sheetAnimationStyle ??
      AnimationStyle(
        duration: motion(context, 300),
        reverseDuration: motion(context, 230),
      ),
  builder: (c) => ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: 720,
      maxHeight: MediaQuery.sizeOf(c).height * .92,
    ),
    child: builder(c),
  ),
);
Future<DateTime?> pickAdaptiveDate(
  BuildContext c, {
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
}) async {
  if (Theme.of(c).platform != TargetPlatform.iOS) {
    return showDatePicker(
      context: c,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      locale: Localizations.localeOf(c),
    );
  }
  var selected = initialDate;
  return showCupertinoModalPopup<DateTime>(
    context: c,
    builder: (context) => CupertinoTheme(
      data: CupertinoThemeData(
        brightness: Theme.of(c).brightness,
        primaryColor: c.palette.green,
      ),
      child: Container(
        height: 340,
        color: c.palette.surface,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    onPressed: () => Navigator.pop(context),
                    child: AppText('رجوع'),
                  ),
                  CupertinoButton(
                    onPressed: () => Navigator.pop(context, selected),
                    child: AppText('تم'),
                  ),
                ],
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: initialDate,
                  minimumDate: firstDate,
                  maximumDate: lastDate,
                  onDateTimeChanged: (value) =>
                      selected = DateTime(value.year, value.month, value.day),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<bool> confirm(
  BuildContext context,
  String title,
  String description, {
  String action = 'تأكيد',
}) async {
  selectionHaptic(context);
  if (Theme.of(context).platform == TargetPlatform.iOS) {
    return await showCupertinoDialog<bool>(
          context: context,
          builder: (c) => CupertinoAlertDialog(
            title: AppText(title),
            content: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: AppText(description),
            ),
            actions: [
              CupertinoDialogAction(
                onPressed: () => Navigator.pop(c, false),
                child: AppText('رجوع'),
              ),
              CupertinoDialogAction(
                isDestructiveAction: true,
                onPressed: () => Navigator.pop(c, true),
                child: AppText(action),
              ),
            ],
          ),
        ) ??
        false;
  }
  return await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: AppText(title),
          content: AppText(description),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: AppText('رجوع'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: AppText(action),
            ),
          ],
        ),
      ) ??
      false;
}

void success(BuildContext c, String message) {
  selectionHaptic(c);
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
          Expanded(child: AppText(message)),
        ],
      ),
      duration: const Duration(seconds: 3),
    ),
  );
}

void showError(BuildContext c, Object error) =>
    ScaffoldMessenger.of(c).showSnackBar(
      SnackBar(
        content: AppText(error.toString()),
        backgroundColor: c.palette.dark
            ? const Color(0xff653e37)
            : const Color(0xff8a322c),
      ),
    );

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
    color: c.palette.surface,
    shape: RoundedRectangleBorder(
      side: BorderSide(color: c.palette.line, width: .7),
      borderRadius: BorderRadius.circular(22),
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
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          uiDate(c, dayKey(muscatToday())),
          style: TextStyle(fontSize: 11, color: c.palette.muted),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: AppText(title, style: Theme.of(c).textTheme.headlineLarge),
            ),
            if (action != null)
              Flexible(
                child: FilledButton.icon(
                  onPressed: onAction,
                  icon: const Icon(CupertinoIcons.add, size: 16),
                  label: AppText(action!, maxLines: 2),
                ),
              ),
          ],
        ),
        const SizedBox(height: 5),
        AppText(
          subtitle,
          style: TextStyle(fontSize: 13, color: c.palette.muted),
        ),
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
    padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 12),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: c.palette.softGreen,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 28, color: c.palette.green),
        ),
        const SizedBox(height: 16),
        AppText(
          title,
          style: Theme.of(c).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        AppText(
          description,
          style: TextStyle(color: c.palette.muted, height: 1.6),
          textAlign: TextAlign.center,
        ),
        if (action != null) ...[
          const SizedBox(height: 16),
          FilledButton(onPressed: onAction, child: AppText(action!)),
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
  Widget build(BuildContext c) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: TextDirection.ltr,
      children: [
        ExcludeSemantics(
          child: OmaniRialSymbol(
            size: size * .7,
            color: color ?? c.palette.ink,
          ),
        ),
        const SizedBox(width: 6),
        Semantics(
          label: language(c) == 'en'
              ? '${money(value)} Omani rials'
              : '${money(value)} ريال عماني',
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
                  color: color ?? c.palette.ink,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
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
          semanticLabel: language(c) == 'en'
              ? 'Illustration; add your property photo'
              : 'صورة توضيحية؛ أضف صورة عقارك',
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
      'المبلغ OMR',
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

class AppSelect<T> extends StatelessWidget {
  final T? initialValue;
  final bool isExpanded;
  final InputDecoration? decoration;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  const AppSelect({
    super.key,
    this.initialValue,
    this.isExpanded = true,
    this.decoration,
    required this.items,
    this.onChanged,
  });
  @override
  Widget build(BuildContext c) {
    if (Theme.of(c).platform != TargetPlatform.iOS) {
      return DropdownButtonFormField<T>(
        initialValue: initialValue,
        isExpanded: isExpanded,
        decoration: decoration,
        items: items,
        onChanged: onChanged,
      );
    }
    final selected = items
        .where((item) => item.value == initialValue)
        .firstOrNull;
    return Semantics(
      button: true,
      label: decoration?.labelText,
      child: Container(
        decoration: BoxDecoration(
          color: c.palette.surface,
          border: Border.all(color: c.palette.line),
          borderRadius: BorderRadius.circular(14),
        ),
        child: CupertinoButton(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          onPressed: onChanged == null
              ? null
              : () async {
                  selectionHaptic(c);
                  final value = await showCupertinoModalPopup<T>(
                    context: c,
                    builder: (context) => CupertinoActionSheet(
                      title: AppText(decoration?.labelText ?? ''),
                      actions: items
                          .map(
                            (item) => CupertinoActionSheetAction(
                              onPressed: () =>
                                  Navigator.pop(context, item.value),
                              child: Row(
                                children: [
                                  Expanded(child: item.child),
                                  if (item.value == initialValue)
                                    const Icon(
                                      CupertinoIcons.check_mark,
                                      size: 18,
                                    ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                      cancelButton: CupertinoActionSheetAction(
                        onPressed: () => Navigator.pop(context),
                        child: const AppText('رجوع'),
                      ),
                    ),
                  );
                  if (value != null) onChanged?.call(value);
                },
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      decoration?.labelText ?? '',
                      style: TextStyle(
                        fontFamily: language(c) == 'ar'
                            ? 'RawqArabic'
                            : 'CupertinoSystemText',
                        fontFamilyFallback: const ['RawqArabic', 'Roboto'],
                        fontSize: 11,
                        color: c.palette.muted,
                      ),
                    ),
                    const SizedBox(height: 3),
                    DefaultTextStyle(
                      style: TextStyle(
                        fontSize: 14,
                        color: c.palette.ink,
                        fontFamily: language(c) == 'ar'
                            ? 'RawqArabic'
                            : 'CupertinoSystemText',
                        fontFamilyFallback: const [
                          'RawqArabic',
                          'CupertinoSystemText',
                          'Roboto',
                        ],
                      ),
                      child: selected?.child ?? const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
              Icon(
                CupertinoIcons.chevron_down,
                size: 15,
                color: c.palette.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AppMenu<T> extends StatelessWidget {
  final String? tooltip;
  final ValueChanged<T>? onSelected;
  final PopupMenuItemBuilder<T> itemBuilder;
  const AppMenu({
    super.key,
    this.tooltip,
    this.onSelected,
    required this.itemBuilder,
  });
  @override
  Widget build(BuildContext c) {
    if (Theme.of(c).platform != TargetPlatform.iOS) {
      return PopupMenuButton<T>(
        tooltip: tooltip == null ? null : tr(c, tooltip!),
        onSelected: onSelected,
        itemBuilder: itemBuilder,
        icon: Icon(CupertinoIcons.ellipsis, size: 22, color: c.palette.muted),
      );
    }
    return AppIconButton(
      tooltip: tooltip,
      icon: const Icon(CupertinoIcons.ellipsis, size: 22),
      onPressed: () async {
        final entries = itemBuilder(c).whereType<PopupMenuItem<T>>();
        final value = await showCupertinoModalPopup<T>(
          context: c,
          builder: (context) => CupertinoActionSheet(
            actions: entries
                .map(
                  (e) => CupertinoActionSheetAction(
                    isDestructiveAction: e.value.toString() == 'delete',
                    onPressed: () => Navigator.pop(context, e.value),
                    child: e.child ?? const SizedBox.shrink(),
                  ),
                )
                .toList(),
            cancelButton: CupertinoActionSheetAction(
              onPressed: () => Navigator.pop(context),
              child: const AppText('رجوع'),
            ),
          ),
        );
        if (value != null) onSelected?.call(value);
      },
    );
  }
}

class PressInkWell extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;
  const PressInkWell({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius,
  });
  @override
  Widget build(BuildContext c) => PressFeedback(
    child: InkWell(
      borderRadius: borderRadius,
      onTap: onTap == null
          ? null
          : () {
              selectionHaptic(c);
              onTap!();
            },
      child: child,
    ),
  );
}

class AdaptiveProgress extends StatelessWidget {
  final double strokeWidth;
  const AdaptiveProgress({super.key, this.strokeWidth = 2});
  @override
  Widget build(BuildContext c) => Theme.of(c).platform == TargetPlatform.iOS
      ? const CupertinoActivityIndicator(radius: 8)
      : CircularProgressIndicator(strokeWidth: strokeWidth);
}

Future<void> showAppearance(BuildContext context) async {
  final settings = PresentationScope.maybeOf(context);
  if (settings == null) return;
  await showRawqSheet<void>(
    context: context,
    builder: (c) => AnimatedBuilder(
      animation: settings,
      builder: (c, _) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: AppText(
                    'المظهر واللغة',
                    style: Theme.of(c).textTheme.titleLarge,
                  ),
                ),
                AppIconButton(
                  tooltip: 'إغلاق',
                  onPressed: () => Navigator.pop(c),
                  icon: const Icon(CupertinoIcons.xmark, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppText(
              'المظهر',
              style: TextStyle(color: c.palette.muted, fontSize: 12),
            ),
            const SizedBox(height: 10),
            CupertinoSlidingSegmentedControl<ThemeMode>(
              groupValue: settings.mode,
              backgroundColor: c.palette.control,
              thumbColor: c.palette.surface,
              onValueChanged: (value) {
                if (value != null) settings.update(mode: value);
              },
              children: {
                ThemeMode.system: Padding(
                  padding: const EdgeInsets.all(8),
                  child: AppText(
                    'حسب الجهاز',
                    style: TextStyle(fontSize: 12, color: c.palette.ink),
                  ),
                ),
                ThemeMode.light: Padding(
                  padding: const EdgeInsets.all(8),
                  child: AppText(
                    'فاتح',
                    style: TextStyle(fontSize: 12, color: c.palette.ink),
                  ),
                ),
                ThemeMode.dark: Padding(
                  padding: const EdgeInsets.all(8),
                  child: AppText(
                    'داكن',
                    style: TextStyle(fontSize: 12, color: c.palette.ink),
                  ),
                ),
              },
            ),
            const SizedBox(height: 20),
            AppText(
              'اللغة',
              style: TextStyle(color: c.palette.muted, fontSize: 12),
            ),
            const SizedBox(height: 10),
            CupertinoSlidingSegmentedControl<String>(
              groupValue: settings.locale.languageCode,
              backgroundColor: c.palette.control,
              thumbColor: c.palette.surface,
              onValueChanged: (value) {
                if (value != null) {
                  settings.update(
                    locale: value == 'ar'
                        ? const Locale('ar', 'OM')
                        : const Locale('en'),
                  );
                }
              },
              children: {
                'ar': Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    'العربية',
                    style: TextStyle(
                      fontFamily: 'RawqArabic',
                      fontSize: 14,
                      color: c.palette.ink,
                    ),
                  ),
                ),
                'en': Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    'English',
                    style: TextStyle(fontSize: 14, color: c.palette.ink),
                  ),
                ),
              },
            ),
          ],
        ),
      ),
    ),
  );
}

class RawqPageRoute<T> extends CupertinoPageRoute<T> {
  final bool reduceMotion;
  RawqPageRoute({required super.builder, required this.reduceMotion});
  @override
  Duration get transitionDuration =>
      reduceMotion ? Duration.zero : const Duration(milliseconds: 320);
  @override
  Duration get reverseTransitionDuration =>
      reduceMotion ? Duration.zero : const Duration(milliseconds: 280);
}

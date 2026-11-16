import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rawq/controller.dart';
import 'package:rawq/main.dart';
import 'package:rawq/ui.dart';
import 'app_test.dart' show Fixture;

RawqController liveFixtureController() {
  final f = Fixture(multipleProperties: true);
  f.store.value = null;
  return f.controller;
}

Future<void> signInFixture(RawqController data) => data.authenticate(
  register: false,
  name: '',
  email: 'ui-review@example.test',
  password: 'ui-review-password',
);

void main() {
  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    for (final dark in [false, true]) {
      testWidgets(
        'all tabs and details preserve authenticated API functionality in English, $platform, dark=$dark',
        (tester) async {
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final data = liveFixtureController();
          await tester.pumpWidget(
            RawqApp(
              controller: data,
              locale: const Locale('en'),
              themeMode: dark ? ThemeMode.dark : ThemeMode.light,
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Welcome back'), findsOneWidget);
          await signInFixture(data);
          await tester.pumpAndSettle();
          expect(data.signedIn, isTrue);
          expect(
            Directionality.of(tester.element(find.byType(AppShell))),
            TextDirection.ltr,
          );
          expect(
            Theme.of(tester.element(find.byType(AppShell))).brightness,
            dark ? Brightness.dark : Brightness.light,
          );
          for (final label in [
            'Bookings',
            'Properties',
            'Expenses',
            'Reports',
          ]) {
            await tester.tap(find.text(label).last);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: label);
            if (label == 'Properties' || label == 'Reports') {
              expect(find.byType(Scrollable), findsNothing);
            }
          }
          await tester.tap(find.text('Property performance'));
          await tester.pumpAndSettle();
          expect(find.text('شاليه السكينة'), findsOneWidget);
          await tester.tap(find.byTooltip('Next property'));
          await tester.pumpAndSettle();
          expect(find.text('مزرعة النخيل'), findsOneWidget);
          expect(tester.takeException(), isNull);
          await tester.tap(find.byTooltip('Close'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Expenses').last);
          await tester.pumpAndSettle();
          await tester.tap(find.text('Add expense'));
          await tester.pumpAndSettle();
          expect(find.text('Expense description'), findsOneWidget);
          expect(tester.takeException(), isNull);
          await tester.tap(find.byTooltip('Close'));
          await tester.pumpAndSettle();
          await tester.tap(find.byTooltip('Notifications'));
          await tester.pumpAndSettle();
          expect(find.text('Notifications'), findsWidgets);
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
          data.dispose();
        },
        variant: TargetPlatformVariant({platform}),
      );
    }
  }
  testWidgets('reduced motion and high contrast use opaque glass fallback', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(
          disableAnimations: true,
          highContrast: true,
        );
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final data = liveFixtureController();
    await tester.pumpWidget(RawqApp(controller: data));
    await tester.pumpAndSettle();
    await signInFixture(data);
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(AppShell));
    expect(motion(context), Duration.zero);
    expect(
      find.descendant(
        of: find.byType(GlassSurface),
        matching: find.byType(BackdropFilter),
      ),
      findsNothing,
    );
    await tester.tap(find.text('التقارير').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    data.dispose();
  });
  testWidgets(
    'appearance controls change UI language and theme without changing account data',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final data = liveFixtureController();
      await tester.pumpWidget(RawqApp(controller: data));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('المظهر واللغة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
      await signInFixture(data);
      await tester.pumpAndSettle();
      expect(data.properties.length, 2);
      expect(data.properties.first.name, 'شاليه السكينة');
      expect(
        Theme.of(tester.element(find.byType(AppShell))).brightness,
        Brightness.dark,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      data.dispose();
    },
  );
  testWidgets(
    'small screen enlarged text keeps property and report actions visible',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final data = liveFixtureController();
      await tester.pumpWidget(RawqApp(controller: data));
      await tester.pumpAndSettle();
      await signInFixture(data);
      await tester.pumpAndSettle();
      await tester.tap(find.text('شاليهاتي').last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('إضافة حجز').hitTestable(), findsOneWidget);
      await tester.tap(find.text('التقارير').last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        find.byTooltip('تصدير كل السجلات CSV').hitTestable(),
        findsOneWidget,
      );
      expect(find.byType(Scrollable), findsNothing);
      await tester.pumpWidget(const SizedBox());
      data.dispose();
    },
  );
}

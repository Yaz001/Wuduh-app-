import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rawq/ui.dart';
import 'package:rawq/main.dart';
import 'package:rawq/screens/editors.dart';
import 'apple_ui_test.dart' show liveFixtureController, signInFixture;

void main() {
  for (final locale in [const Locale('ar', 'OM'), const Locale('en')]) {
    testWidgets('currency form indicators stay left in $locale', (
      tester,
    ) async {
      final data = liveFixtureController();
      await tester.pumpWidget(RawqApp(controller: data, locale: locale));
      await signInFixture(data);
      await tester.pumpAndSettle();
      editor(
        tester.element(find.byType(AppShell)),
        data,
        'property',
        property: data.properties.first,
      );
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      for (final index in [2, 3]) {
        final field = fields.at(index);
        final symbol = find.descendant(
          of: field,
          matching: find.byType(OmaniRialSymbol),
        );
        final input = find.descendant(
          of: field,
          matching: find.byType(EditableText),
        );
        expect(symbol, findsOneWidget);
        expect(
          tester.getCenter(symbol).dx,
          lessThan(tester.getCenter(input).dx),
        );
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      data.dispose();
    });
    testWidgets('official currency artwork stays left of amount, $locale', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: const [Locale('ar', 'OM'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: rawqTheme(languageCode: locale.languageCode),
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(1.6)),
              child: const Scaffold(
                body: Column(
                  children: [MoneyText(1234567), AppText('قادم: 85.125 ر.ع')],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(OmaniRialSymbol), findsNWidgets(2));
      final sign = find.descendant(
        of: find.byType(MoneyText),
        matching: find.byType(Image),
      );
      expect(
        tester.getCenter(sign).dx,
        lessThan(tester.getCenter(find.text('1,234.567')).dx),
      );
      final image = tester.widget<Image>(sign);
      expect(image.image, isA<AssetImage>());
      expect(image.matchTextDirection, isFalse);
      expect(
        find.bySemanticsLabel(
          locale.languageCode == 'ar'
              ? '1,234.567 ريال عماني'
              : '1,234.567 Omani rials',
        ),
        findsOneWidget,
      );
      semantics.dispose();
    });
  }

  testWidgets('Cupertino text and search inherit Arabic-capable fonts', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: rawqTheme(languageCode: 'ar'),
        home: Builder(
          builder: (context) {
            final style = CupertinoTheme.of(context).textTheme.textStyle;
            expect(style.fontFamily, 'RawqArabic');
            expect(style.fontFamilyFallback, contains('Roboto'));
            return const Scaffold(
              body: CupertinoSearchTextField(placeholder: 'بحث في المصاريف'),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

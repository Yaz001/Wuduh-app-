import 'support/sample_auth.dart';

// Optional reproducible captures of the real app, using isolated API test fixtures.
// flutter test test/visual_capture_test.dart --dart-define=RAWQ_CAPTURE_DIR=/absolute/path --dart-define=RAWQ_SDK=/path/to/flutter
import 'dart:io';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:rawq/main.dart';
import 'package:rawq/api.dart';
import 'package:rawq/controller.dart';

import 'app_test.dart' show MemoryStore;

import 'package:rawq/screens/editors.dart';

import 'apple_ui_test.dart' show liveFixtureController, signInFixture;

const output = String.fromEnvironment('RAWQ_CAPTURE_DIR');
const sdk = String.fromEnvironment('RAWQ_SDK');
const localSamples = bool.fromEnvironment('RAWQ_CAPTURE_LOCAL_SAMPLES');
void main() {
  testWidgets(
    'capture all redesigned destinations and editors',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      Future<void> font(String name, List<String> paths) async {
        final loader = FontLoader(name);
        for (final path in paths) {
          loader.addFont(
            Future.value(ByteData.sublistView(File(path).readAsBytesSync())),
          );
        }
        await loader.load();
      }

      await font('RawqArabic', [
        'assets/fonts/Arabic-Regular.ttf',
        'assets/fonts/Arabic-Bold.ttf',
      ]);
      await font('MaterialIcons', [
        '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      ]);
      final config = jsonDecode(
        File('.dart_tool/package_config.json').readAsStringSync(),
      );
      final icons = (config['packages'] as List).firstWhere(
        (p) => p['name'] == 'cupertino_icons',
      );
      final iconRoot = File('.dart_tool/package_config.json').absolute.uri
          .resolve(icons['rootUri']);
      await font('packages/cupertino_icons/CupertinoIcons', [
        '${File.fromUri(iconRoot).path}/assets/CupertinoIcons.ttf',
      ]);
      await font('Roboto', [
        '$sdk/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
      ]);
      await font('CupertinoSystemText', [
        '$sdk/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
      ]);
      Future<void> capture(String name) async {
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('capture')),
        );
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await Directory(output).create(recursive: true);
          await File('$output/$name.png')
              .writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }

      for (final dark in [false, true]) {
        final data = localSamples
            ? RawqController(
                Api(
                  baseUrl: 'https://unused.example.test/v1',
                  store: MemoryStore(),
                  localTestAccountEnabled: true,
                  localTestPassword: sampleTestPassword,
                ),
              )
            : liveFixtureController();
        await tester.pumpWidget(
          RepaintBoundary(
            key: const ValueKey('capture'),
            child: RawqApp(
              controller: data,
              themeMode: dark ? ThemeMode.dark : ThemeMode.light,
              locale: dark ? const Locale('en') : const Locale('ar', 'OM'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final mode = dark ? 'dark-en' : 'light-ar';
        await capture('$mode-auth');
        if (localSamples) {
          await tester.runAsync(
            () => data.authenticate(
              register: false,
              name: '',
              email: 'Yazan1',
              password: sampleTestPassword,
            ),
          );
        } else {
          await signInFixture(data);
        }
        await tester.pumpAndSettle();
        await tester.runAsync(
          () => precacheImage(
            const AssetImage('assets/images/chalet.jpg'),
            tester.element(find.byType(AppShell)),
          ),
        );
        await capture('$mode-home');
        final tabs = dark
            ? ['Bookings', 'Properties', 'Expenses', 'Reports']
            : ['الحجوزات', 'شاليهاتي', 'المصاريف', 'التقارير'];
        final names = ['bookings', 'properties', 'expenses', 'reports'];
        for (var i = 0; i < tabs.length; i++) {
          await tester.tap(find.text(tabs[i]).last);
          await capture('$mode-${names[i]}');
        }
        await tester.tap(
          find.text(dark ? 'Property performance' : 'أداء الشاليهات'),
        );
        await capture('$mode-performance');
        await tester.tap(find.byTooltip(dark ? 'Close' : 'إغلاق'));
        await tester.pumpAndSettle();
        for (final type in ['property', 'booking', 'expense', 'season']) {
          final context = tester.element(find.byType(AppShell));
          editor(
            context,
            data,
            type,
            property: type == 'property' || type == 'season'
                ? data.properties.first
                : null,
          );
          await capture('$mode-editor-$type');
          await tester.tap(find.byTooltip(dark ? 'Close' : 'إغلاق'));
          await tester.pumpAndSettle();
        }
        await tester.tap(find.byTooltip(dark ? 'My account' : 'حسابي'));
        await capture('$mode-account');
        Navigator.pop(tester.element(find.byType(AppShell)));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(dark ? 'Notifications' : 'الإشعارات'));
        await capture('$mode-notifications');
        await tester.pumpWidget(const SizedBox());
        data.dispose();
      }
    },
    skip: output.isEmpty,
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}

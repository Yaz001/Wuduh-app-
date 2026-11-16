import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rawq/ui.dart';

void main() {
  double contrast(Color a, Color b) {
    final x = a.computeLuminance(), y = b.computeLuminance();
    return ((x > y ? x : y) + .05) / ((x > y ? y : x) + .05);
  }

  test(
    'semantic text colors maintain WCAG AA contrast in both appearances',
    () {
      for (final dark in [false, true]) {
        for (final highContrast in [false, true]) {
          final p = RawqPalette(dark, highContrast);
          expect(contrast(p.ink, p.surface), greaterThanOrEqualTo(4.5));
          expect(contrast(p.muted, p.surface), greaterThanOrEqualTo(4.5));
          expect(contrast(p.muted, p.canvas), greaterThanOrEqualTo(4.5));
          expect(contrast(p.green, p.softGreen), greaterThanOrEqualTo(4.5));
          expect(
            contrast(
              p.muted,
              Color.alphaBlend(p.surface.withValues(alpha: .86), p.canvas),
            ),
            greaterThanOrEqualTo(4.5),
          );
        }
      }
    },
  );
}

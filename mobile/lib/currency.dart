import 'package:flutter/material.dart';

/// The currency glyph's original medium-weight artwork, bundled for offline/older devices.
class OmaniRialSymbol extends StatelessWidget {
  final double size;
  final Color? color;
  const OmaniRialSymbol({super.key, this.size = 16, this.color});

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.textScalerOf(context).scale(size);
    return Semantics(
      label: Localizations.localeOf(context).languageCode == 'ar'
          ? 'ريال عُماني'
          : 'Omani rial',
      image: true,
      child: Image.asset(
        'assets/currency/omani-rial.png',
        height: height,
        width: height * 1031 / 577,
        fit: BoxFit.contain,
        color: color ?? DefaultTextStyle.of(context).style.color,
        colorBlendMode: BlendMode.srcIn,
        excludeFromSemantics: true,
        matchTextDirection: false,
      ),
    );
  }
}

/// Keeps the official sign left of its numeral in both Arabic and English.
List<InlineSpan> rialSpans(BuildContext context, String text, TextStyle style) {
  final pattern = RegExp(r'(-?[0-9٠-٩۰-۹][0-9٠-٩۰-۹,.٬٫]*)\s*(ر\.ع|OMR)');
  final spans = <InlineSpan>[];
  var offset = 0;
  for (final match in pattern.allMatches(text)) {
    spans.add(TextSpan(text: text.substring(offset, match.start)));
    spans.add(
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.ltr,
          children: [
            OmaniRialSymbol(
              size: (style.fontSize ?? 13) * .75,
              color: style.color,
            ),
            const SizedBox(width: 5),
            Text(
              match.group(1)!,
              textDirection: TextDirection.ltr,
              style: style,
            ),
          ],
        ),
      ),
    );
    offset = match.end;
  }
  spans.add(TextSpan(text: text.substring(offset)));
  return spans;
}

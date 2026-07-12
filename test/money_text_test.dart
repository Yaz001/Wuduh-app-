import 'package:wuduh/domain/models/transaction_entry.dart';
import 'package:wuduh/presentation/widgets/money_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('uses the embedded official glyph before an OMR amount', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MoneyText(
            amount: 12.5,
            showSign: true,
            type: TransactionType.expense,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );

    final richText = tester.widget<RichText>(find.byType(RichText));
    final span = richText.text as TextSpan;
    expect(span.toPlainText(), '${MoneyText.symbol}\u2009−12.500');
    expect(_findSymbolSpan(span).style!.fontFamily, 'OmaniRialSign');
    expect(find.bySemanticsLabel('minus 12.500 Omani rials'), findsOneWidget);
  });

  testWidgets('uses configured symbols for other currencies', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: MoneyText(amount: 9, currency: 'USD')),
      ),
    );

    expect(find.text(r'$ 9.00'), findsOneWidget);
  });
}

TextSpan _findSymbolSpan(TextSpan span) {
  if (span.text == MoneyText.symbol) return span;
  for (final child in span.children ?? const <InlineSpan>[]) {
    if (child is TextSpan) {
      final found = _findSymbolSpan(child);
      if (found.text == MoneyText.symbol) return found;
    }
  }
  throw StateError('Omani rial symbol span not found');
}

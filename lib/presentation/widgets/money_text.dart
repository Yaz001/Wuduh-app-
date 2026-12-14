import 'package:flutter/material.dart';

import '../../core/utils/currencies.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/transaction_entry.dart';

/// Renders currency amounts with consistent glyph alignment and spacing.
class MoneyText extends StatelessWidget {
  const MoneyText({
    required this.amount,
    super.key,
    this.currency = 'OMR',
    this.showSign = false,
    this.type,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow = TextOverflow.clip,
    this.softWrap = true,
  });

  static const symbol = '\u20C4';

  final double amount;
  final String currency;
  final bool showSign;
  final TransactionType? type;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow overflow;
  final bool softWrap;

  String get _sign {
    if (!showSign) return '';
    return type == TransactionType.income ? '+' : '−';
  }

  String get _number {
    return '$_sign$_unsignedNumber';
  }

  String get _unsignedNumber {
    final decimals = currencyDecimals(currency);
    return amount.toStringAsFixed(decimals);
  }

  @override
  Widget build(BuildContext context) {
    if (currency != 'OMR') {
      return Text(
        formatMoney(amount, currency: currency, showSign: showSign, type: type),
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
        softWrap: softWrap,
      );
    }

    final effectiveStyle = DefaultTextStyle.of(context).style.merge(style);
    final semanticsSign = type == TransactionType.expense && showSign
        ? 'minus '
        : type == TransactionType.income && showSign
        ? 'plus '
        : '';

    return Directionality(
      // Keep the currency glyph left of the numeral in RTL and LTR layouts.
      textDirection: TextDirection.ltr,
      child: Semantics(
        label: '$semanticsSign$_unsignedNumber Omani rials',
        child: ExcludeSemantics(
          child: Text.rich(
            TextSpan(
              style: effectiveStyle,
              children: [
                TextSpan(
                  text: symbol,
                  style: effectiveStyle.copyWith(
                    fontFamily: 'OmaniRialSign',
                    fontWeight: effectiveStyle.fontWeight ?? FontWeight.w500,
                  ),
                ),
                // Keep a thin space between the currency glyph and value.
                const TextSpan(text: '\u2009'),
                TextSpan(text: _number),
              ],
            ),
            textAlign: textAlign,
            maxLines: maxLines,
            overflow: overflow,
            softWrap: softWrap,
          ),
        ),
      ),
    );
  }
}

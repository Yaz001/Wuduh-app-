import '../models/sms_parse_result.dart';
import '../models/transaction_entry.dart';
import '../models/bank_account.dart';
import '../../core/branding/brand_catalog.dart';

/// A deterministic, fully on-device parser for common English and Arabic
/// transaction alerts. No message text leaves the phone.
class SmsParser {
  SmsParseResult parse(
    String rawMessage, {
    DateTime? receivedAt,
    String? sender,
  }) {
    final original = rawMessage.trim();
    final message = _normalizeDigits(original);
    final lower = message.toLowerCase();
    final type = _detectType(lower);
    final amountMatch = _detectAmount(message);
    final currency = amountMatch?.currency ?? _detectCurrency(lower) ?? 'OMR';
    final date = _detectDate(message, receivedAt ?? DateTime.now());
    final detectedMerchant = _detectMerchant(message, type);
    final merchant =
        BrandCatalog.merchantFor(detectedMerchant)?.name ?? detectedMerchant;
    final category = _detectCategory(lower, merchant, type);
    final detectedAccount = _detectAccount(message, sender: sender);

    var confidence = 0.15;
    if (amountMatch != null) confidence += 0.45;
    if (_hasTypeKeyword(lower)) confidence += 0.2;
    if (merchant != 'Bank transaction') confidence += 0.12;
    if (_containsExplicitDate(message)) confidence += 0.08;
    if (detectedAccount?.hasIdentity ?? false) confidence += 0.05;

    return SmsParseResult(
      type: type,
      amount: amountMatch?.amount,
      currency: currency,
      merchant: merchant,
      date: date,
      category: category,
      confidence: confidence.clamp(0, 1),
      originalMessage: original,
      detectedAccount: detectedAccount,
    );
  }

  static const _expenseWords = [
    'debited',
    'debit',
    'purchase',
    'purchased',
    'withdrawn',
    'withdrawal',
    'paid',
    'payment',
    'pos',
    'transfer sent',
    'sent to',
    'spent',
    'خصم',
    'مشتريات',
    'سحب',
    'دفع',
    'تحويل صادر',
  ];

  static const _incomeWords = [
    'credited',
    'credit',
    'deposited',
    'deposit',
    'salary',
    'refund',
    'transfer received',
    'received from',
    'cashback',
    'إيداع',
    'ايداع',
    'راتب',
    'استرداد',
    'تحويل وارد',
  ];

  TransactionType _detectType(String message) {
    final incomeScore = _incomeWords
        .where((word) => message.contains(word))
        .length;
    final expenseScore = _expenseWords
        .where((word) => message.contains(word))
        .length;
    return incomeScore > expenseScore
        ? TransactionType.income
        : TransactionType.expense;
  }

  bool _hasTypeKeyword(String message) =>
      [..._incomeWords, ..._expenseWords].any(message.contains);

  _AmountMatch? _detectAmount(String message) {
    const currencyPattern =
        r'(?:OMR|O\.?M\.?R\.?|ر\.?\s?ع\.?|AED|DHS|د\.?\s?إ\.?|SAR|S\.?R\.?|ر\.?\s?س\.?|QAR|Q\.?R\.?|ر\.?\s?ق\.?|BHD|B\.?D\.?|د\.?\s?ب\.?|KWD|K\.?D\.?|د\.?\s?ك\.?|USD|US\$|\$|EUR|€|GBP|£)';
    final currencyFirst = RegExp(
      '($currencyPattern)\\s*([0-9]+(?:[,\\s][0-9]{3})*(?:\\.[0-9]{1,3})?)',
      caseSensitive: false,
    );
    final amountFirst = RegExp(
      '([0-9]+(?:[,\\s][0-9]{3})*(?:\\.[0-9]{1,3})?)\\s*($currencyPattern)',
      caseSensitive: false,
    );
    final labelledAmount = RegExp(
      r'(?:amount|amt|value|مبلغ)\s*[:\-]?\s*([0-9]+(?:[,\s][0-9]{3})*(?:\.[0-9]{1,3})?)',
      caseSensitive: false,
    );

    final first = currencyFirst.firstMatch(message);
    if (first != null) {
      return _AmountMatch(
        _toDouble(first.group(2)!),
        _normalizeCurrency(first.group(1)!),
      );
    }
    final second = amountFirst.firstMatch(message);
    if (second != null) {
      return _AmountMatch(
        _toDouble(second.group(1)!),
        _normalizeCurrency(second.group(2)!),
      );
    }
    final labelled = labelledAmount.firstMatch(message);
    if (labelled != null) {
      return _AmountMatch(_toDouble(labelled.group(1)!), 'OMR');
    }
    return null;
  }

  double _toDouble(String value) =>
      double.parse(value.replaceAll(RegExp(r'[,\s]'), ''));

  String? _detectCurrency(String message) {
    for (final code in const [
      'omr',
      'aed',
      'usd',
      'sar',
      'qar',
      'bhd',
      'kwd',
      'eur',
      'gbp',
    ]) {
      if (message.contains(code)) return code.toUpperCase();
    }
    if (message.contains('ر.ع') || message.contains('ر ع')) return 'OMR';
    if (message.contains('د.إ') || message.contains('د إ')) return 'AED';
    if (message.contains('ر.س') || message.contains('ر س')) return 'SAR';
    if (message.contains('ر.ق') || message.contains('ر ق')) return 'QAR';
    if (message.contains('د.ب') || message.contains('د ب')) return 'BHD';
    if (message.contains('د.ك') || message.contains('د ك')) return 'KWD';
    if (message.contains('dhs')) return 'AED';
    if (message.contains('sr')) return 'SAR';
    if (message.contains('qr')) return 'QAR';
    if (message.contains('bd')) return 'BHD';
    if (message.contains('kd')) return 'KWD';
    if (message.contains(r'us$') || message.contains(r'$')) return 'USD';
    if (message.contains('€') || message.contains('euro')) return 'EUR';
    if (message.contains('£') || message.contains('pound')) return 'GBP';
    return null;
  }

  String _normalizeCurrency(String value) {
    final normalized = value.replaceAll(RegExp(r'\s'), '').toUpperCase();
    if (normalized == 'OMR' || normalized == 'O.M.R.') return 'OMR';
    if (normalized == 'AED') return 'AED';
    if (normalized == 'SAR') return 'SAR';
    if (normalized == 'QAR') return 'QAR';
    if (normalized == 'BHD') return 'BHD';
    if (normalized == 'KWD') return 'KWD';
    if (normalized == 'USD') return 'USD';
    if (normalized == 'EUR') return 'EUR';
    if (normalized == 'GBP') return 'GBP';
    if (normalized.contains('ر.ع') || normalized.contains('رع')) return 'OMR';
    if (normalized.contains('د.إ') || normalized.contains('دإ')) return 'AED';
    if (normalized.contains('ر.س') || normalized.contains('رس')) return 'SAR';
    if (normalized.contains('ر.ق') || normalized.contains('رق')) return 'QAR';
    if (normalized.contains('د.ب') || normalized.contains('دب')) return 'BHD';
    if (normalized.contains('د.ك') || normalized.contains('دك')) return 'KWD';
    if (normalized == 'DHS') return 'AED';
    if (normalized == 'SR' || normalized == 'S.R.') return 'SAR';
    if (normalized == 'QR' || normalized == 'Q.R.') return 'QAR';
    if (normalized == 'BD' || normalized == 'B.D.') return 'BHD';
    if (normalized == 'KD' || normalized == 'K.D.') return 'KWD';
    if (normalized == r'US$' || normalized == r'$') return 'USD';
    if (normalized == '€') return 'EUR';
    if (normalized == '£') return 'GBP';
    return normalized;
  }

  DateTime _detectDate(String message, DateTime fallback) {
    final iso = RegExp(
      r'\b(20\d{2})[-/](\d{1,2})[-/](\d{1,2})\b',
    ).firstMatch(message);
    if (iso != null) {
      return _withDetectedTime(
        message,
        _safeDate(
          int.parse(iso.group(1)!),
          int.parse(iso.group(2)!),
          int.parse(iso.group(3)!),
          fallback,
        ),
      );
    }

    final common = RegExp(
      r'\b(\d{1,2})[/.-](\d{1,2})(?:[/.-](\d{2,4}))?\b',
    ).firstMatch(message);
    if (common != null) {
      var year = common.group(3) == null
          ? fallback.year
          : int.parse(common.group(3)!);
      if (year < 100) year += 2000;
      var result = _safeDate(
        year,
        int.parse(common.group(2)!),
        int.parse(common.group(1)!),
        fallback,
      );
      if (common.group(3) == null &&
          result.isAfter(fallback.add(const Duration(days: 7)))) {
        result = DateTime(result.year - 1, result.month, result.day);
      }
      return _withDetectedTime(message, result);
    }
    return fallback;
  }

  DateTime _safeDate(int year, int month, int day, DateTime fallback) {
    final candidate = DateTime(year, month, day);
    if (candidate.year != year ||
        candidate.month != month ||
        candidate.day != day) {
      return fallback;
    }
    return candidate;
  }

  DateTime _withDetectedTime(String message, DateTime date) {
    final match = RegExp(r'\b([01]?\d|2[0-3]):([0-5]\d)\b').firstMatch(message);
    if (match == null) return date;
    return DateTime(
      date.year,
      date.month,
      date.day,
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
    );
  }

  bool _containsExplicitDate(String message) => RegExp(
    r'\b(?:20\d{2}[-/]\d{1,2}[-/]\d{1,2}|\d{1,2}[/.-]\d{1,2})\b',
  ).hasMatch(message);

  String _detectMerchant(String message, TransactionType type) {
    final patterns = type == TransactionType.expense
        ? [
            RegExp(
              r'\b(?:at|to|merchant)\s+([A-Za-z0-9&*._\- ]{2,40}?)(?=\s+(?:on|dated|date|using|ref|available|balance|at \d{1,2}:)|[.,]|$)',
              caseSensitive: false,
            ),
            RegExp(
              r'(?:لدى|في|إلى)\s+([\u0600-\u06FF A-Za-z0-9&._\-]{2,40}?)(?=\s+(?:بتاريخ|في \d{1,2}:)|[.,]|$)',
            ),
          ]
        : [
            RegExp(
              r'\b(?:from|by|source)\s+([A-Za-z0-9&*._\- ]{2,40}?)(?=\s+(?:on|dated|date|ref|available|balance|at \d{1,2}:)|[.,]|$)',
              caseSensitive: false,
            ),
            RegExp(
              r'(?:من|بواسطة)\s+([\u0600-\u06FF A-Za-z0-9&._\-]{2,40}?)(?=\s+(?:بتاريخ|في \d{1,2}:)|[.,]|$)',
            ),
          ];

    for (final pattern in patterns) {
      final value = pattern.firstMatch(message)?.group(1)?.trim();
      if (value != null && value.isNotEmpty) return _tidyMerchant(value);
    }
    return type == TransactionType.income
        ? 'Money received'
        : 'Bank transaction';
  }

  String _tidyMerchant(String value) {
    final withoutNoise = value
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'[*_]+$'), '')
        .trim();
    if (RegExp(r'^[A-Za-z0-9 &.\-]+$').hasMatch(withoutNoise)) {
      return withoutNoise
          .toLowerCase()
          .split(' ')
          .map(
            (word) => word.isEmpty
                ? word
                : '${word[0].toUpperCase()}${word.substring(1)}',
          )
          .join(' ');
    }
    return withoutNoise;
  }

  TransactionCategory _detectCategory(
    String message,
    String merchant,
    TransactionType type,
  ) {
    final haystack = '$message ${merchant.toLowerCase()}';
    final knownBrand = BrandCatalog.merchantFor(haystack);
    if (knownBrand != null) return knownBrand.category;
    if (type == TransactionType.income && haystack.contains('salary')) {
      return TransactionCategory.salary;
    }
    const matches = {
      TransactionCategory.food: [
        'restaurant',
        'cafe',
        'coffee',
        'talabat',
        'food',
        'kitchen',
        'bakery',
        'مطعم',
        'قهوة',
      ],
      TransactionCategory.shopping: [
        'mall',
        'store',
        'shop',
        'amazon',
        'market',
        'lulu',
        'carrefour',
        'متجر',
        'سوق',
      ],
      TransactionCategory.transport: [
        'taxi',
        'uber',
        'careem',
        'fuel',
        'petrol',
        'shell',
        'omanoil',
        'mwasalat',
        'وقود',
      ],
      TransactionCategory.bills: [
        'electric',
        'water',
        'internet',
        'mobile',
        'ooredoo',
        'omantel',
        'bill',
        'فاتورة',
      ],
      TransactionCategory.transfer: [
        'transfer',
        'sent to',
        'received from',
        'تحويل',
      ],
    };
    for (final entry in matches.entries) {
      if (entry.value.any(haystack.contains)) return entry.key;
    }
    if (type == TransactionType.income) return TransactionCategory.other;
    return TransactionCategory.other;
  }

  String _normalizeDigits(String input) {
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    var output = input;
    for (var index = 0; index < 10; index++) {
      output = output
          .replaceAll(arabic[index], '$index')
          .replaceAll(persian[index], '$index');
    }
    return output;
  }

  DetectedAccount? _detectAccount(String message, {String? sender}) {
    final bank = BrandCatalog.bankFor(message: message, sender: sender);
    final kind = _detectAccountKind(message.toLowerCase());
    final last4 = _detectLast4(message);
    if (bank == null && last4 == null) return null;
    return DetectedAccount(
      bankId: bank?.id,
      bankName: bank?.name,
      kind: kind,
      last4: last4,
    );
  }

  AccountKind _detectAccountKind(String message) {
    if (RegExp(
      r'\b(?:credit\s*card|cc|visa credit|mastercard credit)\b',
      caseSensitive: false,
    ).hasMatch(message)) {
      return AccountKind.creditCard;
    }
    if (RegExp(
      r'\b(?:debit\s*card|visa debit|mastercard debit)\b',
      caseSensitive: false,
    ).hasMatch(message)) {
      return AccountKind.debitCard;
    }
    if (RegExp(r'\b(?:card|بطاقة)\b', caseSensitive: false).hasMatch(message)) {
      return AccountKind.debitCard;
    }
    if (RegExp(
      r'\b(?:wallet|محفظة)\b',
      caseSensitive: false,
    ).hasMatch(message)) {
      return AccountKind.wallet;
    }
    return AccountKind.bankAccount;
  }

  String? _detectLast4(String message) {
    final labelled = RegExp(
      r'(?:a/?c|acct|account|card|بطاقة|حساب)(?:\s*(?:no|number|ending|رقم|ينتهي)?\s*[:#-]?\s*)([xX*•\-\s0-9]{3,24})',
      caseSensitive: false,
    );
    final candidates = <String>[];
    for (final match in labelled.allMatches(message)) {
      final digits = match.group(1)!.replaceAll(RegExp(r'\D'), '');
      if (digits.length >= 3) candidates.add(digits);
    }
    if (candidates.isEmpty) {
      final masked = RegExp(
        r'(?:[xX*•]{2,}|[0-9]{2,}[xX*•])[\s-]*([0-9]{3,4})',
      );
      for (final match in masked.allMatches(message)) {
        candidates.add(match.group(1)!);
      }
    }
    if (candidates.isEmpty) return null;
    final digits = candidates.first;
    return digits.length <= 4 ? digits : digits.substring(digits.length - 4);
  }
}

class _AmountMatch {
  const _AmountMatch(this.amount, this.currency);

  final double amount;
  final String currency;
}

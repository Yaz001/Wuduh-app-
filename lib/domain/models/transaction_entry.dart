enum TransactionType { expense, income }

enum TransactionSource { manual, sms }

enum TransactionCategory {
  food,
  shopping,
  transport,
  bills,
  salary,
  transfer,
  other,
}

extension TransactionCategoryX on TransactionCategory {
  String get label => switch (this) {
    TransactionCategory.food => 'Food',
    TransactionCategory.shopping => 'Shopping',
    TransactionCategory.transport => 'Transport',
    TransactionCategory.bills => 'Bills',
    TransactionCategory.salary => 'Salary',
    TransactionCategory.transfer => 'Transfer',
    TransactionCategory.other => 'Other',
  };

  String get emoji => switch (this) {
    TransactionCategory.food => '🍜',
    TransactionCategory.shopping => '🛍️',
    TransactionCategory.transport => '🚕',
    TransactionCategory.bills => '🧾',
    TransactionCategory.salary => '💼',
    TransactionCategory.transfer => '↗️',
    TransactionCategory.other => '✨',
  };
}

class TransactionEntry {
  const TransactionEntry({
    required this.id,
    required this.type,
    required this.amount,
    required this.currency,
    required this.merchant,
    required this.date,
    required this.category,
    required this.source,
    this.note = '',
    this.originalSms,
    this.accountId,
    this.sourceFingerprint,
  });

  final String id;
  final TransactionType type;
  final double amount;
  final String currency;
  final String merchant;
  final DateTime date;
  final TransactionCategory category;
  final TransactionSource source;
  final String note;
  final String? originalSms;
  final String? accountId;
  final String? sourceFingerprint;

  TransactionEntry copyWith({
    String? id,
    TransactionType? type,
    double? amount,
    String? currency,
    String? merchant,
    DateTime? date,
    TransactionCategory? category,
    TransactionSource? source,
    String? note,
    String? originalSms,
    String? accountId,
    bool clearAccount = false,
    String? sourceFingerprint,
    bool clearOriginalSms = false,
  }) {
    return TransactionEntry(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      merchant: merchant ?? this.merchant,
      date: date ?? this.date,
      category: category ?? this.category,
      source: source ?? this.source,
      note: note ?? this.note,
      originalSms: clearOriginalSms ? null : originalSms ?? this.originalSms,
      accountId: clearAccount ? null : accountId ?? this.accountId,
      sourceFingerprint: sourceFingerprint ?? this.sourceFingerprint,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'type': type.name,
    'amount': amount,
    'currency': currency,
    'merchant': merchant,
    'date': date.toIso8601String(),
    'category': category.name,
    'source': source.name,
    'note': note,
    'originalSms': originalSms,
    'accountId': accountId,
    'sourceFingerprint': sourceFingerprint,
  };

  factory TransactionEntry.fromJson(Map<String, Object?> json) {
    return TransactionEntry(
      id: json['id']! as String,
      type: TransactionType.values.byName(json['type']! as String),
      amount: (json['amount']! as num).toDouble(),
      currency: json['currency']! as String,
      merchant: json['merchant']! as String,
      date: DateTime.parse(json['date']! as String),
      category: TransactionCategory.values.byName(json['category']! as String),
      source: TransactionSource.values.byName(json['source']! as String),
      note: (json['note'] as String?) ?? '',
      originalSms: json['originalSms'] as String?,
      accountId: json['accountId'] as String?,
      sourceFingerprint: json['sourceFingerprint'] as String?,
    );
  }
}

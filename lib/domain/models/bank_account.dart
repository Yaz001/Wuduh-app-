enum AccountKind { bankAccount, debitCard, creditCard, wallet, cash }

extension AccountKindX on AccountKind {
  String get label => switch (this) {
    AccountKind.bankAccount => 'Bank account',
    AccountKind.debitCard => 'Debit card',
    AccountKind.creditCard => 'Credit card',
    AccountKind.wallet => 'Wallet',
    AccountKind.cash => 'Cash',
  };

  String get shortLabel => switch (this) {
    AccountKind.bankAccount => 'Account',
    AccountKind.debitCard => 'Debit',
    AccountKind.creditCard => 'Credit',
    AccountKind.wallet => 'Wallet',
    AccountKind.cash => 'Cash',
  };
}

class DetectedAccount {
  const DetectedAccount({
    required this.kind,
    this.bankId,
    this.bankName,
    this.last4,
  });

  final String? bankId;
  final String? bankName;
  final AccountKind kind;
  final String? last4;

  bool get hasIdentity => bankId != null || last4 != null;
}

class BankAccount {
  const BankAccount({
    required this.id,
    required this.bankId,
    required this.bankName,
    required this.kind,
    this.last4,
    this.nickname = '',
    this.colorValue,
    this.archived = false,
  });

  final String id;
  final String? bankId;
  final String bankName;
  final AccountKind kind;
  final String? last4;
  final String nickname;
  final int? colorValue;
  final bool archived;

  String get displayName =>
      nickname.trim().isEmpty ? bankName : nickname.trim();

  String get maskedLabel {
    final suffix = last4 == null ? '' : ' •••• $last4';
    return '${kind.shortLabel}$suffix';
  }

  String get fullLabel => '$displayName · $maskedLabel';

  String get identityKey =>
      '${bankId ?? bankName.toLowerCase()}|${kind.name}|${last4 ?? 'unknown'}';

  BankAccount copyWith({
    String? id,
    String? bankId,
    String? bankName,
    AccountKind? kind,
    String? last4,
    String? nickname,
    int? colorValue,
    bool? archived,
  }) {
    return BankAccount(
      id: id ?? this.id,
      bankId: bankId ?? this.bankId,
      bankName: bankName ?? this.bankName,
      kind: kind ?? this.kind,
      last4: last4 ?? this.last4,
      nickname: nickname ?? this.nickname,
      colorValue: colorValue ?? this.colorValue,
      archived: archived ?? this.archived,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'bankId': bankId,
    'bankName': bankName,
    'kind': kind.name,
    'last4': last4,
    'nickname': nickname,
    'colorValue': colorValue,
    'archived': archived,
  };

  factory BankAccount.fromJson(Map<String, Object?> json) {
    return BankAccount(
      id: json['id']! as String,
      bankId: json['bankId'] as String?,
      bankName: (json['bankName'] as String?) ?? 'Unknown bank',
      kind: AccountKind.values.byName(
        (json['kind'] as String?) ?? AccountKind.bankAccount.name,
      ),
      last4: json['last4'] as String?,
      nickname: (json['nickname'] as String?) ?? '',
      colorValue: json['colorValue'] as int?,
      archived: (json['archived'] as bool?) ?? false,
    );
  }
}

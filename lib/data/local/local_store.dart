import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/transaction_entry.dart';
import '../../domain/models/bank_account.dart';

class LocalStore {
  LocalStore(this._preferences);

  static const _transactionsKey = 'transactions_v1';
  static const _onboardingKey = 'onboarding_complete';
  static const _darkModeKey = 'dark_mode';
  static const _currencyKey = 'default_currency';
  static const _defaultAccountKey = 'default_account_id';
  static const _accountsKey = 'accounts_v1';

  final SharedPreferences _preferences;

  List<TransactionEntry>? readTransactions() {
    final raw = _preferences.getString(_transactionsKey);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map(
            (item) => TransactionEntry.fromJson(
              Map<String, Object?>.from(item as Map),
            ),
          )
          .toList();
    } on FormatException {
      return null;
    }
  }

  Future<void> writeTransactions(List<TransactionEntry> transactions) async {
    await _preferences.setString(
      _transactionsKey,
      jsonEncode(transactions.map((item) => item.toJson()).toList()),
    );
  }

  List<BankAccount>? readAccounts() {
    final raw = _preferences.getString(_accountsKey);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map(
            (item) =>
                BankAccount.fromJson(Map<String, Object?>.from(item as Map)),
          )
          .toList();
    } on FormatException {
      return null;
    }
  }

  Future<void> writeAccounts(List<BankAccount> accounts) async {
    await _preferences.setString(
      _accountsKey,
      jsonEncode(accounts.map((item) => item.toJson()).toList()),
    );
  }

  bool get onboardingComplete => _preferences.getBool(_onboardingKey) ?? false;

  Future<void> setOnboardingComplete(bool value) =>
      _preferences.setBool(_onboardingKey, value);

  bool get darkMode => _preferences.getBool(_darkModeKey) ?? false;

  Future<void> setDarkMode(bool value) =>
      _preferences.setBool(_darkModeKey, value);

  String get defaultCurrency => _preferences.getString(_currencyKey) ?? 'OMR';

  Future<void> setDefaultCurrency(String value) =>
      _preferences.setString(_currencyKey, value);

  String? get defaultAccountId => _preferences.getString(_defaultAccountKey);

  Future<void> setDefaultAccountId(String? value) {
    if (value == null || value.isEmpty) {
      return _preferences.remove(_defaultAccountKey);
    }
    return _preferences.setString(_defaultAccountKey, value);
  }
}

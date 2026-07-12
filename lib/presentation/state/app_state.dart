import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/message_fingerprint.dart';
import '../../data/local/local_store.dart';
import '../../data/repositories/transaction_repository.dart';
import '../../data/repositories/account_repository.dart';
import '../../data/services/sms_import_service.dart';
import '../../domain/models/bank_account.dart';
import '../../domain/models/sms_parse_result.dart';
import '../../domain/models/transaction_entry.dart';
import '../../domain/services/sms_parser.dart';

class AppState extends ChangeNotifier {
  AppState({
    required LocalStore store,
    required TransactionRepository repository,
    SmsParser? parser,
    SmsImportService? smsImportService,
    AccountRepository? accountRepository,
  }) : _store = store,
       _repository = repository,
       _accountRepository = accountRepository ?? AccountRepository(store),
       _parser = parser ?? SmsParser(),
       _smsImportService = smsImportService ?? SmsImportService();

  final LocalStore _store;
  final TransactionRepository _repository;
  final AccountRepository _accountRepository;
  final SmsParser _parser;
  final SmsImportService _smsImportService;

  List<TransactionEntry> _transactions = const [];
  List<BankAccount> _accounts = const [];
  bool _initialized = false;
  bool _onboardingComplete = false;
  bool _darkMode = false;
  String _defaultCurrency = 'OMR';
  String? _defaultAccountId;
  String? _pendingSms;
  String? _pendingQuickAction;

  bool get initialized => _initialized;
  bool get onboardingComplete => _onboardingComplete;
  bool get darkMode => _darkMode;
  String get defaultCurrency => _defaultCurrency;
  String? get defaultAccountId => _defaultAccountId;
  BankAccount? get defaultAccount => accountFor(_defaultAccountId);
  bool get hasIosShortcutInstaller =>
      SmsImportService.iosShortcutInstallerUrl.trim().isNotEmpty;
  String? get pendingSms => _pendingSms;
  String? get pendingQuickAction => _pendingQuickAction;
  List<TransactionEntry> get transactions => List.unmodifiable(_transactions);
  List<BankAccount> get accounts =>
      List.unmodifiable(_accounts.where((account) => !account.archived));
  List<BankAccount> get archivedAccounts =>
      List.unmodifiable(_accounts.where((account) => account.archived));
  List<BankAccount> get allAccounts => List.unmodifiable(_accounts);

  Future<void> initialize() async {
    _onboardingComplete = _store.onboardingComplete;
    _darkMode = _store.darkMode;
    _defaultCurrency = _store.defaultCurrency;
    _defaultAccountId = _store.defaultAccountId;
    _accounts = await _accountRepository.load();
    _transactions = await _repository.load();
    await _migrateLegacySampleAccounts();
    await _clearInvalidDefaultAccount();
    await _migrateSensitiveMessageStorage();
    _smsImportService.listenForMessages(
      (message) {
        _pendingSms = message;
        notifyListeners();
      },
      onAction: (action) {
        _pendingQuickAction = action;
        notifyListeners();
      },
    );
    _pendingSms = await _smsImportService.getPendingMessage();
    _pendingQuickAction = await _smsImportService.getPendingAction();
    _initialized = true;
    notifyListeners();
    unawaited(_importQueuedMessagesInBackground());
  }

  Future<void> _importQueuedMessagesInBackground() async {
    try {
      await importRecentMessages();
    } catch (_) {
      // Native notification handoff must never block or crash app startup.
    }
  }

  Future<void> _migrateSensitiveMessageStorage() async {
    var changed = false;
    _transactions = _transactions.map((transaction) {
      final message = transaction.originalSms;
      if (message == null) return transaction;
      changed = true;
      return transaction.copyWith(
        sourceFingerprint:
            transaction.sourceFingerprint ?? messageFingerprint(message),
        clearOriginalSms: true,
      );
    }).toList();
    if (changed) await _repository.save(_transactions);
  }

  Future<void> _migrateLegacySampleAccounts() async {
    const assignments = <String, String>{
      'sms-1': 'sample-bank-muscat-1500',
      'sms-2': 'sample-bank-muscat-1500',
      'sms-3': 'sample-nbo-7732',
      'manual-1': 'sample-bank-muscat-1500',
      'sms-4': 'sample-bank-muscat-1500',
      'manual-2': 'sample-nbo-7732',
      'sms-5': 'sample-nbo-7732',
      'sms-6': 'sample-nbo-7732',
      'previous-1': 'sample-bank-muscat-1500',
      'previous-2': 'sample-nbo-7732',
      'previous-3': 'sample-bank-muscat-1500',
    };
    final hasSampleAccounts =
        accountFor('sample-bank-muscat-1500') != null &&
        accountFor('sample-nbo-7732') != null;
    var changed = false;
    _transactions = _transactions.map((transaction) {
      var accountId = assignments[transaction.id];
      if (accountId == null &&
          hasSampleAccounts &&
          transaction.accountId == null) {
        final merchant = transaction.merchant.toLowerCase();
        if (merchant.contains('talabat') ||
            merchant.contains('oman oil') ||
            merchant.contains('omantel') ||
            merchant.contains('salary') ||
            merchant == 'dining') {
          accountId = 'sample-bank-muscat-1500';
        } else if (merchant.contains('lulu') ||
            merchant.contains('dose') ||
            merchant.contains('city centre') ||
            merchant.contains('refund') ||
            merchant == 'groceries') {
          accountId = 'sample-nbo-7732';
        }
      }
      if (transaction.accountId != null ||
          accountId == null ||
          accountFor(accountId) == null) {
        return transaction;
      }
      changed = true;
      return transaction.copyWith(accountId: accountId);
    }).toList();
    if (changed) await _repository.save(_transactions);
  }

  Future<void> finishOnboarding() async {
    _onboardingComplete = true;
    await _store.setOnboardingComplete(true);
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    notifyListeners();
    await _store.setDarkMode(value);
  }

  Future<void> setDefaultCurrency(String value) async {
    _defaultCurrency = value;
    notifyListeners();
    await _store.setDefaultCurrency(value);
  }

  Future<void> setDefaultAccountId(String? id) async {
    final account = accountFor(id);
    final normalized = id == null || account == null || account.archived
        ? null
        : id;
    _defaultAccountId = normalized;
    notifyListeners();
    await _store.setDefaultAccountId(normalized);
  }

  SmsParseResult analyzeSms(
    String message, {
    DateTime? receivedAt,
    String? sender,
  }) => _parser.parse(message, receivedAt: receivedAt, sender: sender);

  void consumePendingSms() {
    _pendingSms = null;
    notifyListeners();
  }

  void consumePendingQuickAction() {
    _pendingQuickAction = null;
    notifyListeners();
  }

  Future<void> addTransaction(TransactionEntry entry) async {
    _transactions = [entry, ..._transactions]
      ..sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
    await _repository.save(_transactions);
  }

  Future<void> updateTransaction(TransactionEntry entry) async {
    _transactions =
        _transactions.map((item) => item.id == entry.id ? entry : item).toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
    await _repository.save(_transactions);
  }

  Future<void> deleteTransaction(String id) async {
    _transactions = _transactions.where((item) => item.id != id).toList();
    notifyListeners();
    await _repository.save(_transactions);
  }

  bool hasImported(String message) => _transactions.any(
    (item) =>
        item.sourceFingerprint == messageFingerprint(message) ||
        item.originalSms?.trim() == message.trim(),
  );

  Future<int> importRecentMessages() async {
    final messages = await _smsImportService.importRecentMessages();
    var imported = 0;
    for (final message in messages) {
      if (message.body.trim().isEmpty || hasImported(message.body)) continue;
      final result = analyzeSms(
        message.body,
        receivedAt: message.receivedAt,
        sender: message.sender,
      );
      if (!result.canSave || result.confidence < 0.55) continue;
      final accountId = await resolveDetectedAccount(result.detectedAccount);
      _transactions.add(result.toTransaction(accountId: accountId));
      imported++;
    }
    if (imported > 0) {
      _transactions.sort((a, b) => b.date.compareTo(a.date));
      notifyListeners();
      await _repository.save(_transactions);
    }
    return imported;
  }

  Future<bool> openAndroidNotificationAccessSettings() =>
      _smsImportService.openAndroidNotificationAccessSettings();

  Future<bool> openShortcutInstaller() =>
      _smsImportService.openShortcutInstaller();

  Future<bool> openShortcutsApp() => _smsImportService.openShortcutsApp();

  Future<bool> openExternalUrl(String url) =>
      _smsImportService.openExternalUrl(url);

  Future<void> clearAllData() async {
    _transactions = [];
    notifyListeners();
    await _repository.save(_transactions);
  }

  Future<void> restoreSampleData() async {
    await _repository.save([]);
    _accounts = AccountRepository.sampleAccounts();
    await _accountRepository.save(_accounts);
    _defaultAccountId = null;
    await _store.setDefaultAccountId(null);
    // A null transaction record is intentionally not exposed by LocalStore, so
    // use a compact, fresh demo set here for explicit user-initiated reset.
    final now = DateTime.now();
    _transactions = [
      TransactionEntry(
        id: 'demo-${now.microsecondsSinceEpoch}',
        type: TransactionType.expense,
        amount: 8.750,
        currency: _defaultCurrency,
        merchant: 'Talabat',
        date: now,
        category: TransactionCategory.food,
        source: TransactionSource.sms,
        accountId: 'sample-bank-muscat-1500',
      ),
      TransactionEntry(
        id: 'demo-income-${now.microsecondsSinceEpoch}',
        type: TransactionType.income,
        amount: 1250,
        currency: _defaultCurrency,
        merchant: 'Monthly salary',
        date: DateTime(now.year, now.month, 1, 8, 30),
        category: TransactionCategory.salary,
        source: TransactionSource.sms,
        accountId: 'sample-bank-muscat-1500',
      ),
    ];
    notifyListeners();
    await _repository.save(_transactions);
  }

  BankAccount? accountFor(String? id) {
    if (id == null) return null;
    for (final account in _accounts) {
      if (account.id == id) return account;
    }
    return null;
  }

  Future<void> _clearInvalidDefaultAccount() async {
    final account = accountFor(_defaultAccountId);
    if (_defaultAccountId == null || (account != null && !account.archived)) {
      return;
    }
    _defaultAccountId = null;
    await _store.setDefaultAccountId(null);
  }

  Future<String?> resolveDetectedAccount(DetectedAccount? detected) async {
    if (detected == null || !detected.hasIdentity) return null;
    final candidates = _accounts.where((account) {
      if (account.kind != detected.kind) return false;
      if (detected.last4 != null && account.last4 != detected.last4) {
        return false;
      }
      if (detected.bankId != null &&
          account.bankId != null &&
          account.bankId != detected.bankId) {
        return false;
      }
      return true;
    }).toList();
    if (candidates.length > 1) return null;
    if (candidates.isNotEmpty) {
      final account = candidates.single;
      if (account.bankId == null && detected.bankId != null) {
        await updateAccount(
          account.copyWith(
            bankId: detected.bankId,
            bankName: detected.bankName ?? account.bankName,
          ),
        );
      }
      return account.id;
    }
    final created = BankAccount(
      id: 'account-${DateTime.now().microsecondsSinceEpoch}-${_accounts.length + 1}',
      bankId: detected.bankId,
      bankName: detected.bankName ?? 'Bank account',
      kind: detected.kind,
      last4: detected.last4,
    );
    await addAccount(created);
    return created.id;
  }

  Future<void> addAccount(BankAccount account) async {
    _accounts = [..._accounts, account];
    notifyListeners();
    await _accountRepository.save(_accounts);
  }

  Future<void> updateAccount(BankAccount account) async {
    _accounts = _accounts
        .map((item) => item.id == account.id ? account : item)
        .toList();
    if (account.archived && _defaultAccountId == account.id) {
      _defaultAccountId = null;
      await _store.setDefaultAccountId(null);
    }
    notifyListeners();
    await _accountRepository.save(_accounts);
  }

  Future<void> archiveAccount(String id) async {
    final account = accountFor(id);
    if (account == null) return;
    await updateAccount(account.copyWith(archived: true));
  }

  Future<void> restoreAccount(String id) async {
    final account = accountFor(id);
    if (account == null) return;
    await updateAccount(account.copyWith(archived: false));
  }

  Future<void> deleteAccount(String id) async {
    final clearDefault = _defaultAccountId == id;
    _accounts = _accounts.where((item) => item.id != id).toList();
    _transactions = _transactions
        .map(
          (item) =>
              item.accountId == id ? item.copyWith(clearAccount: true) : item,
        )
        .toList();
    if (clearDefault) _defaultAccountId = null;
    notifyListeners();
    await Future.wait([
      _accountRepository.save(_accounts),
      _repository.save(_transactions),
      if (clearDefault) _store.setDefaultAccountId(null),
    ]);
  }

  int transactionCountForAccount(String id) =>
      _transactions.where((item) => item.accountId == id).length;

  double balanceForAccount(String id, {String? currency}) => _transactions
      .where(
        (item) =>
            item.accountId == id &&
            (currency == null || item.currency == currency),
      )
      .fold(
        0,
        (total, item) =>
            total +
            (item.type == TransactionType.income ? item.amount : -item.amount),
      );

  Iterable<TransactionEntry> forCurrency(
    String currency, {
    String? accountId,
  }) => _transactions.where(
    (item) =>
        item.currency == currency &&
        (accountId == null || item.accountId == accountId),
  );

  Iterable<TransactionEntry> forAccount({String? accountId}) => _transactions
      .where((item) => accountId == null || item.accountId == accountId);

  Iterable<TransactionEntry> forMonth(
    DateTime month, {
    String? currency,
    String? accountId,
  }) => _transactions.where(
    (item) =>
        isSameMonth(item.date, month) &&
        (currency == null || item.currency == currency) &&
        (accountId == null || item.accountId == accountId),
  );

  Iterable<TransactionEntry> forAccountMonth(
    DateTime month, {
    String? accountId,
  }) => _transactions.where(
    (item) =>
        isSameMonth(item.date, month) &&
        (accountId == null || item.accountId == accountId),
  );

  double incomeFor(DateTime month, {String? currency, String? accountId}) =>
      forMonth(month, currency: currency, accountId: accountId)
          .where((item) => item.type == TransactionType.income)
          .fold(0, (total, item) => total + item.amount);

  double displayIncomeFor(DateTime month, {String? accountId}) =>
      forAccountMonth(month, accountId: accountId)
          .where((item) => item.type == TransactionType.income)
          .fold(0, (total, item) => total + item.amount);

  double expensesFor(DateTime month, {String? currency, String? accountId}) =>
      forMonth(month, currency: currency, accountId: accountId)
          .where((item) => item.type == TransactionType.expense)
          .fold(0, (total, item) => total + item.amount);

  double displayExpensesFor(DateTime month, {String? accountId}) =>
      forAccountMonth(month, accountId: accountId)
          .where((item) => item.type == TransactionType.expense)
          .fold(0, (total, item) => total + item.amount);

  double get totalBalance => _transactions.fold(
    0,
    (total, item) =>
        total +
        (item.type == TransactionType.income ? item.amount : -item.amount),
  );

  double totalBalanceFor(String currency, {String? accountId}) =>
      forCurrency(currency, accountId: accountId).fold(
        0,
        (total, item) =>
            total +
            (item.type == TransactionType.income ? item.amount : -item.amount),
      );

  double displayBalanceFor({String? accountId}) =>
      forAccount(accountId: accountId).fold(
        0,
        (total, item) =>
            total +
            (item.type == TransactionType.income ? item.amount : -item.amount),
      );

  int transactionCountForView({String? accountId}) =>
      forAccount(accountId: accountId).length;

  Map<TransactionCategory, double> categoryTotals(
    DateTime month, {
    String? currency,
    String? accountId,
  }) {
    final totals = <TransactionCategory, double>{};
    for (final item in forMonth(
      month,
      currency: currency,
      accountId: accountId,
    )) {
      if (item.type != TransactionType.expense) continue;
      totals[item.category] = (totals[item.category] ?? 0) + item.amount;
    }
    return totals;
  }

  Map<TransactionCategory, double> displayCategoryTotals(
    DateTime month, {
    String? accountId,
  }) {
    final totals = <TransactionCategory, double>{};
    for (final item in forAccountMonth(month, accountId: accountId)) {
      if (item.type != TransactionType.expense) continue;
      totals[item.category] = (totals[item.category] ?? 0) + item.amount;
    }
    return totals;
  }

  List<String> insightsFor(
    DateTime month, {
    String? currency,
    String? accountId,
  }) {
    final insights = <String>[];
    final category = categoryTotals(
      month,
      currency: currency,
      accountId: accountId,
    );
    if (category.isNotEmpty) {
      final highest = category.entries.reduce(
        (a, b) => a.value > b.value ? a : b,
      );
      insights.add(
        'Your highest spending category is ${highest.key.label.toLowerCase()}.',
      );
    }

    final previous = DateTime(month.year, month.month - 1);
    final income = incomeFor(month, currency: currency, accountId: accountId);
    final previousIncome = incomeFor(
      previous,
      currency: currency,
      accountId: accountId,
    );
    if (income > previousIncome && previousIncome > 0) {
      final difference = ((income - previousIncome) / previousIncome * 100)
          .round();
      insights.add('Your income is $difference% higher than last month.');
    }

    final expense = expensesFor(
      month,
      currency: currency,
      accountId: accountId,
    );
    final previousExpense = expensesFor(
      previous,
      currency: currency,
      accountId: accountId,
    );
    if (expense < previousExpense && previousExpense > 0) {
      insights.add('Nice work — you are spending less than last month.');
    } else if (expense > previousExpense && previousExpense > 0) {
      insights.add(
        'Spending is up this month. A quick category check may help.',
      );
    }

    if (insights.isEmpty) {
      insights.add(
        'Add a few transactions and your spending story will appear here.',
      );
    }
    return insights;
  }
}

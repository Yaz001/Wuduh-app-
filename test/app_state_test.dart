import 'package:wuduh/data/local/local_store.dart';
import 'package:wuduh/data/repositories/transaction_repository.dart';
import 'package:wuduh/domain/models/transaction_entry.dart';
import 'package:wuduh/domain/models/bank_account.dart';
import 'package:wuduh/presentation/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('adds, updates, persists, and deletes transactions', () async {
    SharedPreferences.setMockInitialValues({
      'onboarding_complete': true,
      'transactions_v1': '[]',
    });
    final preferences = await SharedPreferences.getInstance();
    final store = LocalStore(preferences);
    final repository = TransactionRepository(store);
    final state = AppState(store: store, repository: repository);
    await state.initialize();

    final entry = TransactionEntry(
      id: 'test-entry',
      type: TransactionType.expense,
      amount: 4.5,
      currency: 'OMR',
      merchant: 'Coffee',
      date: DateTime(2026, 6, 30),
      category: TransactionCategory.food,
      source: TransactionSource.manual,
    );
    await state.addTransaction(entry);
    expect(state.transactions, hasLength(1));
    expect(state.expensesFor(DateTime(2026, 6)), 4.5);

    await state.updateTransaction(entry.copyWith(amount: 7.25));
    expect(state.transactions.single.amount, 7.25);
    expect((await repository.load()).single.amount, 7.25);

    await state.deleteTransaction(entry.id);
    expect(state.transactions, isEmpty);
    expect(await repository.load(), isEmpty);
  });

  test('skips duplicate SMS messages', () async {
    const body = 'Account debited OMR 1.100 at CAFE.';
    SharedPreferences.setMockInitialValues({
      'transactions_v1':
          '[{"id":"sms","type":"expense","amount":1.1,"currency":"OMR","merchant":"Cafe","date":"2026-06-30T10:00:00.000","category":"food","source":"sms","note":"","originalSms":"$body"}]',
    });
    final preferences = await SharedPreferences.getInstance();
    final store = LocalStore(preferences);
    final state = AppState(
      store: store,
      repository: TransactionRepository(store),
    );
    await state.initialize();

    expect(state.hasImported(body), isTrue);
    expect(state.hasImported('A different message'), isFalse);
    expect(state.transactions.single.originalSms, isNull);
    expect(state.transactions.single.sourceFingerprint, isNotNull);
  });

  test('keeps multiple accounts at the same bank separate', () async {
    SharedPreferences.setMockInitialValues({
      'onboarding_complete': true,
      'transactions_v1': '[]',
      'accounts_v1': '[]',
    });
    final preferences = await SharedPreferences.getInstance();
    final store = LocalStore(preferences);
    final state = AppState(
      store: store,
      repository: TransactionRepository(store),
    );
    await state.initialize();

    final debitId = await state.resolveDetectedAccount(
      const DetectedAccount(
        bankId: 'bank_muscat',
        bankName: 'Bank Muscat',
        kind: AccountKind.debitCard,
        last4: '4821',
      ),
    );
    final creditId = await state.resolveDetectedAccount(
      const DetectedAccount(
        bankId: 'bank_muscat',
        bankName: 'Bank Muscat',
        kind: AccountKind.creditCard,
        last4: '7732',
      ),
    );
    final debitAgain = await state.resolveDetectedAccount(
      const DetectedAccount(
        bankId: 'bank_muscat',
        bankName: 'Bank Muscat',
        kind: AccountKind.debitCard,
        last4: '4821',
      ),
    );

    expect(state.accounts, hasLength(2));
    expect(debitId, isNot(creditId));
    expect(debitAgain, debitId);
  });

  test('summaries are scoped to the selected currency', () async {
    SharedPreferences.setMockInitialValues({
      'onboarding_complete': true,
      'transactions_v1': '[]',
    });
    final preferences = await SharedPreferences.getInstance();
    final store = LocalStore(preferences);
    final state = AppState(
      store: store,
      repository: TransactionRepository(store),
    );
    await state.initialize();

    await state.addTransaction(
      TransactionEntry(
        id: 'omr-expense',
        type: TransactionType.expense,
        amount: 10,
        currency: 'OMR',
        merchant: 'Cafe',
        date: DateTime(2026, 7, 10),
        category: TransactionCategory.food,
        source: TransactionSource.manual,
      ),
    );
    await state.addTransaction(
      TransactionEntry(
        id: 'usd-income',
        type: TransactionType.income,
        amount: 100,
        currency: 'USD',
        merchant: 'Refund',
        date: DateTime(2026, 7, 10),
        category: TransactionCategory.other,
        source: TransactionSource.manual,
      ),
    );

    final month = DateTime(2026, 7);
    expect(state.totalBalance, 90);
    expect(state.totalBalanceFor('OMR'), -10);
    expect(state.totalBalanceFor('USD'), 100);
    expect(state.expensesFor(month, currency: 'OMR'), 10);
    expect(state.incomeFor(month, currency: 'OMR'), 0);
    expect(state.incomeFor(month, currency: 'USD'), 100);
  });

  test(
    'display summaries stay non-zero when display currency changes',
    () async {
      SharedPreferences.setMockInitialValues({
        'onboarding_complete': true,
        'transactions_v1': '[]',
        'accounts_v1': '[]',
      });
      final preferences = await SharedPreferences.getInstance();
      final store = LocalStore(preferences);
      final state = AppState(
        store: store,
        repository: TransactionRepository(store),
      );
      await state.initialize();

      const account = BankAccount(
        id: 'everyday',
        bankId: 'bank_muscat',
        bankName: 'Bank Muscat',
        kind: AccountKind.bankAccount,
        last4: '1500',
        nickname: 'Everyday',
      );
      await state.addAccount(account);
      await state.setDefaultAccountId(account.id);
      await state.addTransaction(
        TransactionEntry(
          id: 'salary',
          type: TransactionType.income,
          amount: 1000,
          currency: 'OMR',
          merchant: 'Salary',
          date: DateTime(2026, 7, 10),
          category: TransactionCategory.salary,
          source: TransactionSource.manual,
          accountId: account.id,
        ),
      );

      expect(state.displayBalanceFor(accountId: account.id), 1000);
      await state.setDefaultCurrency('USD');
      expect(state.defaultCurrency, 'USD');
      expect(state.displayBalanceFor(accountId: account.id), 1000);
      expect(state.totalBalanceFor('USD', accountId: account.id), 0);
    },
  );

  test('summaries can be scoped to one account', () async {
    SharedPreferences.setMockInitialValues({
      'onboarding_complete': true,
      'transactions_v1': '[]',
      'accounts_v1': '[]',
    });
    final preferences = await SharedPreferences.getInstance();
    final store = LocalStore(preferences);
    final state = AppState(
      store: store,
      repository: TransactionRepository(store),
    );
    await state.initialize();

    const first = BankAccount(
      id: 'first',
      bankId: 'bank_muscat',
      bankName: 'Bank Muscat',
      kind: AccountKind.bankAccount,
      last4: '1500',
      nickname: 'Everyday',
    );
    const second = BankAccount(
      id: 'second',
      bankId: 'bank_muscat',
      bankName: 'Bank Muscat',
      kind: AccountKind.bankAccount,
      last4: '8842',
      nickname: 'Savings',
    );
    await state.addAccount(first);
    await state.addAccount(second);
    await state.addTransaction(
      TransactionEntry(
        id: 'first-income',
        type: TransactionType.income,
        amount: 100,
        currency: 'OMR',
        merchant: 'Salary',
        date: DateTime(2026, 7, 10),
        category: TransactionCategory.salary,
        source: TransactionSource.manual,
        accountId: first.id,
      ),
    );
    await state.addTransaction(
      TransactionEntry(
        id: 'second-income',
        type: TransactionType.income,
        amount: 20,
        currency: 'OMR',
        merchant: 'Refund',
        date: DateTime(2026, 7, 10),
        category: TransactionCategory.other,
        source: TransactionSource.manual,
        accountId: second.id,
      ),
    );

    final month = DateTime(2026, 7);
    expect(state.totalBalanceFor('OMR'), 120);
    expect(state.totalBalanceFor('OMR', accountId: first.id), 100);
    expect(state.totalBalanceFor('OMR', accountId: second.id), 20);
    expect(state.incomeFor(month, currency: 'OMR', accountId: first.id), 100);
    expect(state.incomeFor(month, currency: 'OMR', accountId: second.id), 20);
  });

  test('default account persists and is cleared when unavailable', () async {
    SharedPreferences.setMockInitialValues({
      'onboarding_complete': true,
      'transactions_v1': '[]',
      'accounts_v1': '[]',
    });
    final preferences = await SharedPreferences.getInstance();
    final store = LocalStore(preferences);
    final state = AppState(
      store: store,
      repository: TransactionRepository(store),
    );
    await state.initialize();

    const everyday = BankAccount(
      id: 'everyday',
      bankId: 'bank_muscat',
      bankName: 'Bank Muscat',
      kind: AccountKind.bankAccount,
      last4: '1500',
      nickname: 'Everyday',
    );
    const savings = BankAccount(
      id: 'savings',
      bankId: 'nbo',
      bankName: 'National Bank of Oman',
      kind: AccountKind.bankAccount,
      last4: '8842',
      nickname: 'Savings',
    );
    await state.addAccount(everyday);
    await state.addAccount(savings);
    await state.setDefaultAccountId(everyday.id);

    expect(state.defaultAccountId, everyday.id);
    expect(state.defaultAccount?.displayName, 'Everyday');
    expect(store.defaultAccountId, everyday.id);

    final reloaded = AppState(
      store: store,
      repository: TransactionRepository(store),
    );
    await reloaded.initialize();
    expect(reloaded.defaultAccountId, everyday.id);

    await reloaded.setDefaultAccountId('missing');
    expect(reloaded.defaultAccountId, isNull);

    await reloaded.setDefaultAccountId(everyday.id);
    await reloaded.deleteAccount(everyday.id);
    expect(reloaded.defaultAccountId, isNull);
    expect(store.defaultAccountId, isNull);
    expect(reloaded.accounts.single.id, savings.id);
  });

  test(
    'archived accounts leave history but disappear from daily switching',
    () async {
      SharedPreferences.setMockInitialValues({
        'onboarding_complete': true,
        'transactions_v1': '[]',
        'accounts_v1': '[]',
      });
      final preferences = await SharedPreferences.getInstance();
      final store = LocalStore(preferences);
      final state = AppState(
        store: store,
        repository: TransactionRepository(store),
      );
      await state.initialize();

      const account = BankAccount(
        id: 'old-card',
        bankId: 'nbo',
        bankName: 'National Bank of Oman',
        kind: AccountKind.creditCard,
        last4: '7732',
        nickname: 'Old card',
      );
      await state.addAccount(account);
      await state.setDefaultAccountId(account.id);
      await state.archiveAccount(account.id);

      expect(state.defaultAccountId, isNull);
      expect(state.accounts, isEmpty);
      expect(state.archivedAccounts.single.id, account.id);

      await state.restoreAccount(account.id);
      expect(state.accounts.single.id, account.id);
    },
  );
}

import '../../domain/models/bank_account.dart';
import '../local/local_store.dart';

class AccountRepository {
  AccountRepository(this._store);

  final LocalStore _store;

  Future<List<BankAccount>> load() async {
    final stored = _store.readAccounts();
    if (stored != null) return stored;
    final seeded = sampleAccounts();
    await _store.writeAccounts(seeded);
    return seeded;
  }

  Future<void> save(List<BankAccount> accounts) =>
      _store.writeAccounts(accounts);

  static List<BankAccount> sampleAccounts() => const [
    BankAccount(
      id: 'sample-bank-muscat-1500',
      bankId: 'bank_muscat',
      bankName: 'Bank Muscat',
      kind: AccountKind.bankAccount,
      last4: '1500',
      nickname: 'Everyday account',
      colorValue: 0xFF1DAA87,
    ),
    BankAccount(
      id: 'sample-nbo-7732',
      bankId: 'nbo',
      bankName: 'National Bank of Oman',
      kind: AccountKind.creditCard,
      last4: '7732',
      nickname: 'Rewards card',
      colorValue: 0xFF9A91E8,
    ),
  ];
}

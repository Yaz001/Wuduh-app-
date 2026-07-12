import '../../domain/models/transaction_entry.dart';
import '../local/local_store.dart';

class TransactionRepository {
  TransactionRepository(this._store);

  final LocalStore _store;

  Future<List<TransactionEntry>> load() async {
    final stored = _store.readTransactions();
    if (stored != null) return _sort(stored);
    final seeded = _sampleTransactions();
    await _store.writeTransactions(seeded);
    return _sort(seeded);
  }

  Future<void> save(List<TransactionEntry> transactions) =>
      _store.writeTransactions(_sort(transactions));

  List<TransactionEntry> _sort(List<TransactionEntry> entries) {
    return [...entries]..sort((a, b) => b.date.compareTo(a.date));
  }

  List<TransactionEntry> _sampleTransactions() {
    final now = DateTime.now();
    final previousMonth = DateTime(now.year, now.month - 1, 18, 12, 30);
    TransactionEntry item(
      String id,
      TransactionType type,
      double amount,
      String merchant,
      TransactionCategory category,
      DateTime date, {
      String note = '',
      String? accountId,
    }) {
      return TransactionEntry(
        id: id,
        type: type,
        amount: amount,
        currency: 'OMR',
        merchant: merchant,
        date: date,
        category: category,
        source: id.startsWith('sms')
            ? TransactionSource.sms
            : TransactionSource.manual,
        note: note,
        accountId: accountId,
      );
    }

    return [
      item(
        'sms-1',
        TransactionType.expense,
        8.750,
        'Talabat',
        TransactionCategory.food,
        now.subtract(const Duration(hours: 3)),
        accountId: 'sample-bank-muscat-1500',
      ),
      item(
        'sms-2',
        TransactionType.expense,
        21.400,
        'Oman Oil',
        TransactionCategory.transport,
        now.subtract(const Duration(days: 1, hours: 2)),
        accountId: 'sample-bank-muscat-1500',
      ),
      item(
        'sms-3',
        TransactionType.expense,
        36.200,
        'Lulu Hypermarket',
        TransactionCategory.shopping,
        now.subtract(const Duration(days: 3)),
        accountId: 'sample-nbo-7732',
      ),
      item(
        'manual-1',
        TransactionType.expense,
        14.900,
        'Omantel',
        TransactionCategory.bills,
        now.subtract(const Duration(days: 5)),
        accountId: 'sample-bank-muscat-1500',
      ),
      item(
        'sms-4',
        TransactionType.income,
        1250,
        'Monthly salary',
        TransactionCategory.salary,
        DateTime(now.year, now.month, 1, 8, 30),
        accountId: 'sample-bank-muscat-1500',
      ),
      item(
        'manual-2',
        TransactionType.expense,
        4.600,
        'Dose Café',
        TransactionCategory.food,
        now.subtract(const Duration(days: 7)),
        accountId: 'sample-nbo-7732',
      ),
      item(
        'sms-5',
        TransactionType.expense,
        49.990,
        'City Centre',
        TransactionCategory.shopping,
        now.subtract(const Duration(days: 9)),
        accountId: 'sample-nbo-7732',
      ),
      item(
        'sms-6',
        TransactionType.income,
        18.500,
        'Store refund',
        TransactionCategory.shopping,
        now.subtract(const Duration(days: 11)),
        accountId: 'sample-nbo-7732',
      ),
      item(
        'previous-1',
        TransactionType.income,
        1200,
        'Monthly salary',
        TransactionCategory.salary,
        previousMonth,
        accountId: 'sample-bank-muscat-1500',
      ),
      item(
        'previous-2',
        TransactionType.expense,
        84.300,
        'Groceries',
        TransactionCategory.shopping,
        previousMonth.subtract(const Duration(days: 4)),
        accountId: 'sample-nbo-7732',
      ),
      item(
        'previous-3',
        TransactionType.expense,
        56.750,
        'Dining',
        TransactionCategory.food,
        previousMonth.subtract(const Duration(days: 7)),
        accountId: 'sample-bank-muscat-1500',
      ),
    ];
  }
}

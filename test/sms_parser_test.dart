import 'package:wuduh/domain/models/transaction_entry.dart';
import 'package:wuduh/domain/models/bank_account.dart';
import 'package:wuduh/domain/services/sms_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final parser = SmsParser();
  final fallback = DateTime(2026, 6, 30, 18);

  group('SmsParser', () {
    test('extracts a three-decimal OMR debit and merchant', () {
      final result = parser.parse(
        'Your account 3101*500 has been debited OMR 8.750 at TALABAT on 14/06 09:49.',
        receivedAt: fallback,
        sender: 'BankMuscat',
      );

      expect(result.type, TransactionType.expense);
      expect(result.amount, 8.750);
      expect(result.currency, 'OMR');
      expect(result.merchant, 'Talabat');
      expect(result.category, TransactionCategory.food);
      expect(result.date, DateTime(2026, 6, 14, 9, 49));
      expect(result.canSave, isTrue);
      expect(result.detectedAccount?.bankId, 'bank_muscat');
      expect(result.detectedAccount?.last4, '1500');
      expect(result.detectedAccount?.kind, AccountKind.bankAccount);
      final transaction = result.toTransaction();
      expect(transaction.originalSms, isNull);
      expect(transaction.sourceFingerprint, isNotEmpty);
    });

    test('recognizes salary as income', () {
      final result = parser.parse(
        'Your account was credited OMR 1,250.000 from ACME LLC salary on 30/06/2026.',
        receivedAt: fallback,
      );

      expect(result.type, TransactionType.income);
      expect(result.amount, 1250);
      expect(result.merchant, 'Acme Llc Salary');
      expect(result.category, TransactionCategory.salary);
    });

    test('supports an amount followed by an alternate currency', () {
      final result = parser.parse(
        'POS purchase for 42.50 AED at CAREEM on 29/06.',
        receivedAt: fallback,
      );

      expect(result.type, TransactionType.expense);
      expect(result.amount, 42.5);
      expect(result.currency, 'AED');
      expect(result.merchant, 'Careem');
      expect(result.category, TransactionCategory.transport);
    });

    test('supports GCC, US, euro, and UK currency samples', () {
      final samples = {
        'POS purchase AED 42.50 at CAREEM on 29/06.': 'AED',
        'Your account ending 9182 was debited SR 65.25 at JARIR on 28/06.':
            'SAR',
        'Card purchase QR 32.00 at COSTA COFFEE on 27/06.': 'QAR',
        'Debit card ending 3901 paid BHD 12.650 at LULU on 26/06.': 'BHD',
        'Your account was credited KD 250.125 from salary on 25/06.': 'KWD',
        'Online purchase USD 19.99 at NETFLIX on 24/06.': 'USD',
        'POS purchase €14.50 at STARBUCKS on 23/06.': 'EUR',
        'Card purchase £9.75 at AMAZON UK on 22/06.': 'GBP',
      };

      for (final sample in samples.entries) {
        final result = parser.parse(sample.key, receivedAt: fallback);
        expect(result.currency, sample.value, reason: sample.key);
        expect(result.amount, isNotNull, reason: sample.key);
        expect(result.canSave, isTrue, reason: sample.key);
      }
    });

    test('normalizes Arabic digits and detects an Arabic deposit', () {
      final result = parser.parse(
        'تم إيداع مبلغ ر.ع ١٢٥.٥٠٠ من الشركة بتاريخ ٣٠/٠٦',
        receivedAt: fallback,
      );

      expect(result.type, TransactionType.income);
      expect(result.amount, 125.5);
      expect(result.currency, 'OMR');
      expect(result.date.year, 2026);
      expect(result.date.month, 6);
      expect(result.date.day, 30);
    });

    test('requires an amount before a result can be saved', () {
      final result = parser.parse(
        'Your account was debited at a merchant.',
        receivedAt: fallback,
      );

      expect(result.type, TransactionType.expense);
      expect(result.amount, isNull);
      expect(result.canSave, isFalse);
    });

    test('separates two cards at the same bank by their masked digits', () {
      final first = parser.parse(
        'Purchase OMR 4.250 using debit card ending 4821 at COSTA COFFEE.',
        receivedAt: fallback,
        sender: 'NBO',
      );
      final second = parser.parse(
        'Purchase OMR 9.100 using credit card ending 7732 at LULU.',
        receivedAt: fallback,
        sender: 'NBO',
      );

      expect(first.detectedAccount?.bankId, 'nbo');
      expect(first.detectedAccount?.last4, '4821');
      expect(first.detectedAccount?.kind, AccountKind.debitCard);
      expect(first.merchant, 'Costa Coffee');
      expect(second.detectedAccount?.bankId, 'nbo');
      expect(second.detectedAccount?.last4, '7732');
      expect(second.detectedAccount?.kind, AccountKind.creditCard);
      expect(second.merchant, 'LuLu Hypermarket');
    });

    test('recognizes Oman fuel and telecom merchants', () {
      final fuel = parser.parse(
        'Card purchase OMR 20.000 at AL MAHA PETROLEUM on 30/06.',
        receivedAt: fallback,
      );
      final telecom = parser.parse(
        'Payment OMR 15.500 at OMANTEL on 30/06.',
        receivedAt: fallback,
      );

      expect(fuel.category, TransactionCategory.transport);
      expect(fuel.merchant, 'Al Maha');
      expect(telecom.category, TransactionCategory.bills);
      expect(telecom.merchant, 'Omantel');
    });
  });
}

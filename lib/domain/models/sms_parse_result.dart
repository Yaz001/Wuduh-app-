import 'bank_account.dart';
import 'transaction_entry.dart';
import '../../core/utils/message_fingerprint.dart';

class SmsParseResult {
  const SmsParseResult({
    required this.type,
    required this.amount,
    required this.currency,
    required this.merchant,
    required this.date,
    required this.category,
    required this.confidence,
    required this.originalMessage,
    this.detectedAccount,
  });

  final TransactionType type;
  final double? amount;
  final String currency;
  final String merchant;
  final DateTime date;
  final TransactionCategory category;
  final double confidence;
  final String originalMessage;
  final DetectedAccount? detectedAccount;

  bool get canSave => amount != null && amount! > 0;
  String get fingerprint => messageFingerprint(originalMessage);

  TransactionEntry toTransaction({String? id, String? accountId}) {
    if (!canSave) {
      throw StateError('An amount is required before saving.');
    }
    return TransactionEntry(
      id: id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      type: type,
      amount: amount!,
      currency: currency,
      merchant: merchant,
      date: date,
      category: category,
      source: TransactionSource.sms,
      accountId: accountId,
      sourceFingerprint: fingerprint,
    );
  }
}

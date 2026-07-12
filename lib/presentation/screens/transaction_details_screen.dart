import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/transaction_entry.dart';
import '../state/app_state.dart';
import '../widgets/app_card.dart';
import '../widgets/brand_avatar.dart';
import '../widgets/money_text.dart';
import 'add_edit_transaction_screen.dart';

class TransactionDetailsScreen extends StatefulWidget {
  const TransactionDetailsScreen({
    required this.state,
    required this.transaction,
    super.key,
  });

  final AppState state;
  final TransactionEntry transaction;

  @override
  State<TransactionDetailsScreen> createState() =>
      _TransactionDetailsScreenState();
}

class _TransactionDetailsScreenState extends State<TransactionDetailsScreen> {
  late TransactionEntry _transaction = widget.transaction;

  Future<void> _edit() async {
    final updated = await Navigator.push<TransactionEntry>(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditTransactionScreen(
          state: widget.state,
          transaction: _transaction,
        ),
      ),
    );
    if (updated != null && mounted) setState(() => _transaction = updated);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete transaction?'),
        content: const Text(
          'This removes the entry from this device. It cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await widget.state.deleteTransaction(_transaction.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isIncome = _transaction.type == TransactionType.income;
    final account = widget.state.accountFor(_transaction.accountId);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction'),
        actions: [
          IconButton(
            tooltip: 'Delete',
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
            child: Column(
              children: [
                MerchantBrandAvatar(
                  merchant: _transaction.merchant,
                  category: _transaction.category,
                  size: 66,
                ),
                const SizedBox(height: 17),
                Text(
                  _transaction.merchant,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 9),
                MoneyText(
                  amount: _transaction.amount,
                  currency: _transaction.currency,
                  showSign: true,
                  type: _transaction.type,
                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                    color: isIncome
                        ? AppColors.mintDark
                        : theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: (isIncome ? AppColors.mint : AppColors.coral)
                        .withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    isIncome ? 'Income' : 'Expense',
                    style: TextStyle(
                      color: isIncome
                          ? AppColors.mintDark
                          : const Color(0xFFC95343),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              children: [
                _DetailRow(
                  icon: Icons.category_outlined,
                  label: 'Category',
                  value: _transaction.category.label,
                ),
                if (account != null) ...[
                  const Divider(height: 25),
                  _DetailRow(
                    icon: Icons.account_balance_outlined,
                    label: 'Account',
                    value: account.fullLabel,
                  ),
                ],
                const Divider(height: 25),
                _DetailRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Date',
                  value:
                      '${fullDate(_transaction.date)} · ${timeOfDay(_transaction.date)}',
                ),
                const Divider(height: 25),
                _DetailRow(
                  icon: _transaction.source == TransactionSource.sms
                      ? Icons.sms_outlined
                      : Icons.edit_note_rounded,
                  label: 'Source',
                  value: _transaction.source == TransactionSource.sms
                      ? 'Bank SMS'
                      : 'Manual',
                ),
                if (_transaction.note.isNotEmpty) ...[
                  const Divider(height: 25),
                  _DetailRow(
                    icon: Icons.notes_rounded,
                    label: 'Note',
                    value: _transaction.note,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _edit,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit transaction'),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.secondary),
        const SizedBox(width: 13),
        SizedBox(
          width: 73,
          child: Text(
            label,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

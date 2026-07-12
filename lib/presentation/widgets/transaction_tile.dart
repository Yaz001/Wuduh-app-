import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/transaction_entry.dart';
import 'brand_avatar.dart';
import 'money_text.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    required this.transaction,
    super.key,
    this.onTap,
    this.showDate = true,
    this.accountLabel,
    this.compact = false,
  });

  final TransactionEntry transaction;
  final VoidCallback? onTap;
  final bool showDate;
  final String? accountLabel;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    final theme = Theme.of(context);
    return ListTile(
      onTap: onTap,
      dense: compact,
      visualDensity: compact
          ? const VisualDensity(horizontal: -2, vertical: -3)
          : VisualDensity.standard,
      minLeadingWidth: compact ? 42 : null,
      contentPadding: EdgeInsets.symmetric(
        horizontal: compact ? 2 : 0,
        vertical: compact ? 0 : 4,
      ),
      leading: MerchantBrandAvatar(
        merchant: transaction.merchant,
        category: transaction.category,
        size: compact ? 38 : 46,
      ),
      title: Text(
        transaction.merchant,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        [
          transaction.category.label,
          ?accountLabel,
          if (showDate) shortDate(transaction.date),
        ].join(' · '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
      ),
      trailing: MoneyText(
        amount: transaction.amount,
        currency: transaction.currency,
        showSign: true,
        type: transaction.type,
        style: TextStyle(
          fontWeight: FontWeight.w800,
          color: isIncome ? AppColors.mintDark : theme.colorScheme.onSurface,
        ),
      ),
    );
  }
}

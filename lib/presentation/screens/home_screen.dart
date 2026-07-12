import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/currencies.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/bank_account.dart';
import '../../domain/models/transaction_entry.dart';
import '../state/app_state.dart';
import '../widgets/app_card.dart';
import '../widgets/brand_avatar.dart';
import '../widgets/charts.dart';
import '../widgets/empty_state.dart';
import '../widgets/money_text.dart';
import '../widgets/transaction_tile.dart';
import 'add_edit_transaction_screen.dart';
import 'transaction_details_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({required this.state, required this.onNavigate, super.key});

  final AppState state;
  final ValueChanged<int> onNavigate;

  Future<void> _addTransaction(BuildContext context) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => AddEditTransactionScreen(state: state)),
  );

  void _showDetails(BuildContext context, TransactionEntry transaction) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            TransactionDetailsScreen(state: state, transaction: transaction),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final currency = state.defaultCurrency;
    final accountId = state.defaultAccountId;
    final selectedAccount = state.defaultAccount;
    final monthTransactions = state
        .forAccountMonth(now, accountId: accountId)
        .toList();
    final expenses = state.displayExpensesFor(now, accountId: accountId);
    final income = state.displayIncomeFor(now, accountId: accountId);
    final categories = state.displayCategoryTotals(now, accountId: accountId);
    final recent = state.transactions
        .where((item) => accountId == null || item.accountId == accountId)
        .take(5)
        .toList();
    final greeting = now.hour < 12
        ? 'Good morning'
        : now.hour < 18
        ? 'Good afternoon'
        : 'Good evening';
    final weeklyValues = List<double>.generate(4, (index) {
      final startDay = index * 7 + 1;
      final endDay = startDay + 6;
      return monthTransactions
          .where(
            (item) =>
                item.type == TransactionType.expense &&
                item.date.day >= startDay &&
                item.date.day <= endDay,
          )
          .fold(0, (total, item) => total + item.amount);
    });

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 14, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            greeting,
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Your money at a glance',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Settings',
                      onPressed: () => onNavigate(4),
                      icon: const Icon(Icons.person_outline_rounded),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList.list(
                children: [
                  _BalanceCard(
                    displayBalance: state.displayBalanceFor(
                      accountId: accountId,
                    ),
                    income: income,
                    expenses: expenses,
                    currency: currency,
                    accountCount: state.accounts.length,
                    accountLabel:
                        selectedAccount?.displayName ?? 'All accounts',
                    account: selectedAccount,
                    onChangeAccount: () => onNavigate(4),
                  ),
                  const SizedBox(height: 11),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.add_rounded,
                          label: 'Add manually',
                          color: AppColors.mint,
                          onTap: () => _addTransaction(context),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.document_scanner_outlined,
                          label: 'Analyze SMS',
                          color: AppColors.coral,
                          onTap: () => onNavigate(2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 21),
                  _SectionHeader(
                    title: 'Monthly spending',
                    action: monthYear(now),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    child: Row(
                      children: [
                        DonutChart(
                          values: categories,
                          size: 128,
                          centerLabel: 'Spent',
                          centerValue: expenses.toStringAsFixed(0),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              MoneyText(
                                amount: expenses,
                                currency: currency,
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineSmall,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'across ${monthTransactions.where((item) => item.type == TransactionType.expense).length} expenses',
                                style: TextStyle(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 14),
                              MiniBars(
                                values: weeklyValues,
                                labels: const ['W1', 'W2', 'W3', 'W4'],
                                height: 64,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _InsightBanner(
                    message: state
                        .insightsFor(
                          now,
                          currency: currency,
                          accountId: accountId,
                        )
                        .first,
                  ),
                  const SizedBox(height: 21),
                  _SectionHeader(
                    title: 'Recent activity',
                    action: 'See all',
                    onTap: () => onNavigate(1),
                  ),
                  const SizedBox(height: 7),
                  if (recent.isEmpty)
                    EmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'Your ledger is ready',
                      message:
                          'Add a transaction or analyze a bank message to get started.',
                      actionLabel: 'Add transaction',
                      onAction: () => _addTransaction(context),
                    )
                  else
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 17,
                        vertical: 5,
                      ),
                      child: Column(
                        children: [
                          for (
                            var index = 0;
                            index < recent.length;
                            index++
                          ) ...[
                            TransactionTile(
                              transaction: recent[index],
                              accountLabel: state
                                  .accountFor(recent[index].accountId)
                                  ?.fullLabel,
                              onTap: () => _showDetails(context, recent[index]),
                            ),
                            if (index != recent.length - 1)
                              const Divider(height: 1),
                          ],
                        ],
                      ),
                    ),
                  const SizedBox(height: 21),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BalanceCard extends StatefulWidget {
  const _BalanceCard({
    required this.displayBalance,
    required this.income,
    required this.expenses,
    required this.currency,
    required this.accountCount,
    required this.accountLabel,
    required this.onChangeAccount,
    this.account,
  });

  final double displayBalance;
  final double income;
  final double expenses;
  final String currency;
  final int accountCount;
  final String accountLabel;
  final BankAccount? account;
  final VoidCallback onChangeAccount;

  @override
  State<_BalanceCard> createState() => _BalanceCardState();
}

class _BalanceCardState extends State<_BalanceCard> {
  var _visible = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: .20),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -36,
            top: -45,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.mint.withValues(alpha: .11),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Net tracked balance',
                          style: TextStyle(color: Color(0xFFB4C2C6)),
                        ),
                        if (widget.accountCount > 0)
                          _ActiveAccountPill(
                            account: widget.account,
                            label:
                                '${widget.accountLabel} · ${currencyByCode(widget.currency).code}',
                            onTap: widget.onChangeAccount,
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => setState(() => _visible = !_visible),
                    tooltip: _visible ? 'Hide balance' : 'Show balance',
                    icon: Icon(
                      _visible
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: const Color(0xFFB4C2C6),
                      size: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, .08),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: _visible
                    ? MoneyText(
                        key: ValueKey(
                          '${widget.currency}-${widget.displayBalance}-${widget.account?.id}',
                        ),
                        amount: widget.displayBalance,
                        currency: widget.currency,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 31,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1.0,
                        ),
                      )
                    : const Text(
                        '••••••',
                        key: ValueKey(false),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 31,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1.0,
                        ),
                      ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _BalanceMetric(
                      icon: Icons.south_west_rounded,
                      iconColor: AppColors.mint,
                      label: 'Income',
                      amount: widget.income,
                      currency: widget.currency,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 35,
                    color: Colors.white.withValues(alpha: .13),
                  ),
                  const SizedBox(width: 19),
                  Expanded(
                    child: _BalanceMetric(
                      icon: Icons.north_east_rounded,
                      iconColor: AppColors.coral,
                      label: 'Expenses',
                      amount: widget.expenses,
                      currency: widget.currency,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BalanceMetric extends StatelessWidget {
  const _BalanceMetric({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.amount,
    required this.currency,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final double amount;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 31,
          height: 31,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: .16),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 17),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: Color(0xFF9FB1B6), fontSize: 11),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: MoneyText(
                  amount: amount,
                  currency: currency,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActiveAccountPill extends StatelessWidget {
  const _ActiveAccountPill({
    required this.label,
    required this.onTap,
    this.account,
  });

  final BankAccount? account;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = account?.colorValue == null
        ? AppColors.mint
        : Color(account!.colorValue!);
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .08),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: accent.withValues(alpha: .55)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (account == null)
                Icon(Icons.all_inbox_rounded, color: accent, size: 15)
              else
                BankBrandAvatar(account: account!, size: 20),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFB4C2C6),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.tune_rounded,
                color: Color(0xFFB4C2C6),
                size: 13,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              color: color == AppColors.mint ? AppColors.mintDark : color,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.action, this.onTap});

  final String title;
  final String action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(width: 12),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(9),
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: Text(
              action,
              style: TextStyle(
                color: onTap == null
                    ? Theme.of(context).colorScheme.onSurfaceVariant
                    : AppColors.mintDark,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _InsightBanner extends StatelessWidget {
  const _InsightBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.mint.withValues(alpha: .19),
            AppColors.sky.withValues(alpha: .12),
          ],
        ),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.lightbulb_outline_rounded,
            color: AppColors.mintDark,
            size: 23,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontWeight: FontWeight.w600, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}

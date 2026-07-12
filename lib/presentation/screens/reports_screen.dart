import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/currencies.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/transaction_entry.dart';
import '../state/app_state.dart';
import '../widgets/app_card.dart';
import '../widgets/charts.dart';
import '../widgets/category_icon.dart';
import '../widgets/empty_state.dart';
import '../widgets/money_text.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({required this.state, super.key});

  final AppState state;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  void _changeMonth(int delta) {
    final next = DateTime(_month.year, _month.month + delta);
    final now = DateTime.now();
    if (next.isAfter(DateTime(now.year, now.month))) return;
    setState(() => _month = next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = widget.state.defaultCurrency;
    final accountId = widget.state.defaultAccountId;
    final selectedAccount = widget.state.defaultAccount;
    final income = widget.state.displayIncomeFor(_month, accountId: accountId);
    final expenses = widget.state.displayExpensesFor(
      _month,
      accountId: accountId,
    );
    final net = income - expenses;
    final categories = widget.state.displayCategoryTotals(
      _month,
      accountId: accountId,
    );
    final sortedCategories = categories.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final transactions = widget.state
        .forAccountMonth(_month, accountId: accountId)
        .toList();
    final weeklyValues = List<double>.generate(5, (index) {
      final start = index * 7 + 1;
      final end = start + 6;
      return transactions
          .where(
            (item) =>
                item.type == TransactionType.expense &&
                item.date.day >= start &&
                item.date.day <= end,
          )
          .fold(0, (sum, item) => sum + item.amount);
    });
    final now = DateTime.now();
    final isCurrentMonth = _month.year == now.year && _month.month == now.month;
    final insights = widget.state.insightsFor(
      _month,
      currency: currency,
      accountId: accountId,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        actions: [
          IconButton(
            tooltip: 'Previous month',
            onPressed: () => _changeMonth(-1),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Container(
            constraints: const BoxConstraints(minWidth: 116),
            alignment: Alignment.center,
            child: Text(
              monthYear(_month),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          IconButton(
            tooltip: 'Next month',
            onPressed: isCurrentMonth ? null : () => _changeMonth(1),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 3, 18, 26),
        children: [
          if (transactions.isEmpty)
            EmptyState(
              icon: Icons.insights_outlined,
              title: 'Nothing to report yet',
              message:
                  'There are no transactions for ${selectedAccount?.displayName ?? 'all accounts'} in ${monthYear(_month)}. Choose another month, account, or add an entry.',
            )
          else ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.mint.withValues(alpha: .13),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.currency_exchange_rounded,
                    color: AppColors.mintDark,
                    size: 18,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Showing ${currencyDisplayLabel(currency)} · ${selectedAccount?.displayName ?? 'all accounts'}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    label: 'Income',
                    value: income,
                    currency: currency,
                    icon: Icons.south_west_rounded,
                    color: AppColors.mintDark,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricCard(
                    label: 'Spent',
                    value: expenses,
                    currency: currency,
                    icon: Icons.north_east_rounded,
                    color: AppColors.coral,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
              decoration: BoxDecoration(
                color: net >= 0
                    ? AppColors.mint.withValues(alpha: .14)
                    : AppColors.coral.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(
                    net >= 0
                        ? Icons.savings_outlined
                        : Icons.warning_amber_rounded,
                    color: net >= 0 ? AppColors.mintDark : AppColors.coral,
                  ),
                  const SizedBox(width: 11),
                  Text(
                    net >= 0 ? 'Net saved this month' : 'Monthly shortfall',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  MoneyText(
                    amount: net.abs(),
                    currency: currency,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text('Spending rhythm', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      MoneyText(
                        amount: expenses,
                        currency: currency,
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          'total',
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  MiniBars(
                    values: weeklyValues,
                    labels: const ['W1', 'W2', 'W3', 'W4', 'W5'],
                    height: 120,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text('By category', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      DonutChart(
                        values: categories,
                        size: 142,
                        centerLabel: 'Categories',
                        centerValue: '${categories.length}',
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final entry in sortedCategories.take(3)) ...[
                              _LegendItem(
                                category: entry.key,
                                value: entry.value,
                                total: expenses,
                              ),
                              const SizedBox(height: 11),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (sortedCategories.isNotEmpty) ...[
                    const SizedBox(height: 19),
                    const Divider(),
                    const SizedBox(height: 7),
                    for (final entry in sortedCategories)
                      _CategoryProgress(
                        category: entry.key,
                        amount: entry.value,
                        total: expenses,
                        currency: currency,
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text('Smart notes', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            for (var index = 0; index < insights.length; index++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _InsightCard(index: index, message: insights[index]),
              ),
          ],
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.currency,
    required this.icon,
    required this.color,
  });

  final String label;
  final double value;
  final String currency;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 11),
          Text(
            label,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: MoneyText(
              amount: value,
              currency: currency,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.category,
    required this.value,
    required this.total,
  });

  final TransactionCategory category;
  final double value;
  final double total;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: categoryColor(category.index),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            category.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
          ),
        ),
        Text(
          total <= 0 ? '0%' : '${(value / total * 100).round()}%',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
        ),
      ],
    );
  }
}

class _CategoryProgress extends StatelessWidget {
  const _CategoryProgress({
    required this.category,
    required this.amount,
    required this.total,
    required this.currency,
  });

  final TransactionCategory category;
  final double amount;
  final double total;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final fraction = total <= 0 ? 0.0 : amount / total;
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                categoryMaterialIcon(category),
                color: categoryColor(category.index),
                size: 19,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  category.label,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              MoneyText(
                amount: amount,
                currency: currency,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 7,
              backgroundColor: Theme.of(
                context,
              ).colorScheme.outlineVariant.withValues(alpha: .4),
              color: categoryColor(category.index),
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.index, required this.message});

  final int index;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = [AppColors.mint, AppColors.gold, AppColors.sky];
    final icons = [
      Icons.lightbulb_outline_rounded,
      Icons.trending_up_rounded,
      Icons.auto_graph_rounded,
    ];
    final color = colors[index % colors.length];
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .13),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          Icon(icons[index % icons.length], color: color, size: 23),
          const SizedBox(width: 13),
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

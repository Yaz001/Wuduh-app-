import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/transaction_entry.dart';
import '../state/app_state.dart';
import '../widgets/app_card.dart';
import '../widgets/category_icon.dart';
import '../widgets/empty_state.dart';
import '../widgets/transaction_tile.dart';
import 'add_edit_transaction_screen.dart';
import 'transaction_details_screen.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({required this.state, super.key});

  final AppState state;

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _searchController = TextEditingController();
  TransactionType? _type;
  TransactionCategory? _category;
  DateTime? _month;
  String? _accountId;
  String? _lastDefaultAccountId;

  @override
  void initState() {
    super.initState();
    _lastDefaultAccountId = widget.state.defaultAccountId;
    _accountId = _lastDefaultAccountId;
    widget.state.addListener(_handleDefaultAccountChanged);
  }

  @override
  void didUpdateWidget(covariant TransactionsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state == widget.state) return;
    oldWidget.state.removeListener(_handleDefaultAccountChanged);
    _lastDefaultAccountId = widget.state.defaultAccountId;
    _accountId = _lastDefaultAccountId;
    widget.state.addListener(_handleDefaultAccountChanged);
  }

  @override
  void dispose() {
    widget.state.removeListener(_handleDefaultAccountChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _handleDefaultAccountChanged() {
    final next = widget.state.defaultAccountId;
    if (next == _lastDefaultAccountId) return;
    _lastDefaultAccountId = next;
    if (mounted) setState(() => _accountId = next);
  }

  List<TransactionEntry> get _filtered {
    final query = _searchController.text.trim().toLowerCase();
    return widget.state.transactions.where((transaction) {
      if (_type != null && transaction.type != _type) return false;
      if (_category != null && transaction.category != _category) return false;
      if (_month != null && !isSameMonth(transaction.date, _month!)) {
        return false;
      }
      if (_accountId != null && transaction.accountId != _accountId) {
        return false;
      }
      final account = widget.state.accountFor(transaction.accountId);
      if (query.isNotEmpty &&
          !transaction.merchant.toLowerCase().contains(query) &&
          !transaction.category.label.toLowerCase().contains(query) &&
          !(account?.fullLabel.toLowerCase().contains(query) ?? false) &&
          !transaction.amount.toString().contains(query)) {
        return false;
      }
      return true;
    }).toList();
  }

  int get _activeFilterCount =>
      (_category == null ? 0 : 1) +
      (_month == null ? 0 : 1) +
      (_accountId == widget.state.defaultAccountId ? 0 : 1);

  Future<void> _openFilters() async {
    var category = _category;
    var month = _month;
    var accountId = _accountId;
    final months =
        widget.state.transactions
            .map((item) => DateTime(item.date.year, item.date.month))
            .toSet()
            .toList()
          ..sort((a, b) => b.compareTo(a));
    final applied = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Filter ledger',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => setSheetState(() {
                          category = null;
                          month = null;
                          accountId = widget.state.defaultAccountId;
                        }),
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Month',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 9),
                  Wrap(
                    spacing: 8,
                    runSpacing: 7,
                    children: [
                      _FilterChip(
                        selected: month == null,
                        onTap: () => setSheetState(() => month = null),
                        label: const Text('All time'),
                      ),
                      for (final item in months.take(8))
                        _FilterChip(
                          selected: month != null && isSameMonth(month!, item),
                          onTap: () => setSheetState(() => month = item),
                          label: Text(monthYear(item)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Account',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 9),
                  Wrap(
                    spacing: 8,
                    runSpacing: 7,
                    children: [
                      _FilterChip(
                        selected: accountId == null,
                        onTap: () => setSheetState(() => accountId = null),
                        label: const Text('All accounts'),
                      ),
                      for (final account in widget.state.accounts)
                        _FilterChip(
                          selected: accountId == account.id,
                          onTap: () =>
                              setSheetState(() => accountId = account.id),
                          label: Text(account.displayName),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Category',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 9),
                  Wrap(
                    spacing: 8,
                    runSpacing: 7,
                    children: [
                      _FilterChip(
                        selected: category == null,
                        onTap: () => setSheetState(() => category = null),
                        label: const Text('All'),
                      ),
                      for (final item in TransactionCategory.values)
                        _FilterChip(
                          selected: category == item,
                          onTap: () => setSheetState(() => category = item),
                          avatar: Icon(categoryMaterialIcon(item), size: 17),
                          label: Text(item.label),
                        ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Apply filters'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (applied == true && mounted) {
      setState(() {
        _category = category;
        _month = month;
        _accountId = accountId;
      });
    }
  }

  void _openDetails(TransactionEntry transaction) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TransactionDetailsScreen(
          state: widget.state,
          transaction: transaction,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    final grouped = <String, List<TransactionEntry>>{};
    for (final transaction in filtered) {
      grouped
          .putIfAbsent(relativeDay(transaction.date), () => [])
          .add(transaction);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your ledger'),
        actions: [
          IconButton(
            tooltip: 'Add transaction',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddEditTransactionScreen(state: widget.state),
              ),
            ),
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
          const SizedBox(width: 9),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 3, 18, 10),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search transactions',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _TypeChip(
                  label: 'All',
                  selected: _type == null,
                  onTap: () => setState(() => _type = null),
                ),
                _TypeChip(
                  label: 'Expenses',
                  icon: Icons.north_east_rounded,
                  selected: _type == TransactionType.expense,
                  onTap: () => setState(() => _type = TransactionType.expense),
                ),
                _TypeChip(
                  label: 'Income',
                  icon: Icons.south_west_rounded,
                  selected: _type == TransactionType.income,
                  onTap: () => setState(() => _type = TransactionType.income),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 3),
                  child: _FilterActionChip(
                    active: _activeFilterCount > 0,
                    onTap: _openFilters,
                    label: _activeFilterCount == 0
                        ? 'Filters'
                        : 'Filters · $_activeFilterCount',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 3),
          Expanded(
            child: filtered.isEmpty
                ? EmptyState(
                    icon: Icons.manage_search_rounded,
                    title: 'No transactions found',
                    message: 'Try a different search or clear your filters.',
                    actionLabel: 'Clear filters',
                    onAction: () => setState(() {
                      _searchController.clear();
                      _type = null;
                      _category = null;
                      _month = null;
                      _accountId = widget.state.defaultAccountId;
                    }),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(18, 5, 18, 22),
                    itemCount: grouped.length,
                    itemBuilder: (context, groupIndex) {
                      final entry = grouped.entries.elementAt(groupIndex);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 11),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(4, 0, 4, 7),
                              child: Row(
                                children: [
                                  Text(
                                    entry.key,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    '${entry.value.length} ${entry.value.length == 1 ? 'item' : 'items'}',
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AppCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 0,
                              ),
                              child: Column(
                                children: [
                                  for (
                                    var index = 0;
                                    index < entry.value.length;
                                    index++
                                  ) ...[
                                    TransactionTile(
                                      transaction: entry.value[index],
                                      accountLabel: widget.state
                                          .accountFor(
                                            entry.value[index].accountId,
                                          )
                                          ?.fullLabel,
                                      showDate: false,
                                      compact: true,
                                      onTap: () =>
                                          _openDetails(entry.value[index]),
                                    ),
                                    if (index != entry.value.length - 1)
                                      const Divider(height: 1),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.small(
        tooltip: 'Add transaction',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddEditTransactionScreen(state: widget.state),
          ),
        ),
        backgroundColor: AppColors.ink,
        foregroundColor: AppColors.mint,
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final foreground = selected
        ? (isLight ? Colors.white : AppColors.ink)
        : theme.colorScheme.onSurface;
    final background = selected
        ? (isLight ? AppColors.ink : AppColors.mint)
        : theme.colorScheme.surface;
    final border = selected
        ? (isLight ? AppColors.ink : AppColors.mint)
        : theme.colorScheme.outlineVariant.withValues(alpha: .95);
    return Padding(
      padding: const EdgeInsets.only(right: 7),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: border, width: selected ? 1.2 : 1),
              boxShadow: selected && isLight
                  ? [
                      BoxShadow(
                        color: AppColors.ink.withValues(alpha: .16),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 16, color: foreground),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterActionChip extends StatelessWidget {
  const _FilterActionChip({
    required this.active,
    required this.onTap,
    required this.label,
  });

  final bool active;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final foreground = active
        ? (isLight ? Colors.white : AppColors.ink)
        : theme.colorScheme.onSurface;
    final background = active
        ? (isLight ? AppColors.ink : AppColors.mint)
        : (isLight ? Colors.white : theme.colorScheme.surface);
    final border = active
        ? (isLight ? AppColors.ink : AppColors.mint)
        : theme.colorScheme.outlineVariant.withValues(alpha: .95);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: border, width: active ? 1.2 : 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.tune_rounded, size: 16, color: foreground),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.selected,
    required this.onTap,
    required this.label,
    this.avatar,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget label;
  final Widget? avatar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final foreground = selected
        ? (isLight ? Colors.white : AppColors.ink)
        : theme.colorScheme.onSurface;
    final background = selected
        ? (isLight ? AppColors.ink : AppColors.mint)
        : (isLight ? Colors.white : theme.colorScheme.surfaceContainerHighest);
    final border = selected
        ? (isLight ? AppColors.ink : AppColors.mint)
        : theme.colorScheme.outlineVariant.withValues(alpha: isLight ? 1 : .75);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: border, width: selected ? 1.3 : 1),
            boxShadow: selected && isLight
                ? [
                    BoxShadow(
                      color: AppColors.ink.withValues(alpha: .14),
                      blurRadius: 11,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: IconTheme(
            data: IconThemeData(
              color: selected ? foreground : theme.colorScheme.onSurfaceVariant,
              size: 17,
            ),
            child: DefaultTextStyle.merge(
              style: TextStyle(
                color: foreground,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (avatar != null) ...[avatar!, const SizedBox(width: 6)],
                  label,
                  if (selected) ...[
                    const SizedBox(width: 6),
                    Icon(Icons.check_rounded, color: foreground, size: 15),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

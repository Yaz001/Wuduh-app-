import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/branding/brand_catalog.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/currencies.dart';
import '../../domain/models/bank_account.dart';
import '../../domain/models/transaction_entry.dart';
import '../state/app_state.dart';
import '../widgets/app_card.dart';
import '../widgets/brand_avatar.dart';
import '../widgets/empty_state.dart';
import '../widgets/money_text.dart';

class AccountsScreen extends StatelessWidget {
  const AccountsScreen({required this.state, super.key});

  final AppState state;

  static const _accountPalette = [
    AppColors.mintDark,
    AppColors.lilac,
    AppColors.sky,
    AppColors.gold,
    AppColors.coral,
    Color(0xFFEC7BB8),
  ];

  Future<void> _edit(BuildContext context, [BankAccount? account]) async {
    final result = await showModalBottomSheet<BankAccount>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _AccountEditor(account: account),
    );
    if (result == null) return;
    if (account == null) {
      await state.addAccount(result);
    } else {
      await state.updateAccount(result);
    }
  }

  Future<void> _delete(BuildContext context, BankAccount account) async {
    final linked = state.transactionCountForAccount(account.id);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove this account?'),
        content: Text(
          linked == 0
              ? 'The account will be removed from this device.'
              : '$linked linked ${linked == 1 ? 'transaction' : 'transactions'} will remain in your ledger as unassigned.',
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
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true) await state.deleteAccount(account.id);
  }

  Future<void> _archive(BuildContext context, BankAccount account) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          account.archived ? 'Restore this account?' : 'Archive this account?',
        ),
        content: Text(
          account.archived
              ? '${account.displayName} will return to account switching and transaction entry.'
              : 'Transactions stay in your ledger, but ${account.displayName} will be hidden from daily switching.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(account.archived ? 'Restore' : 'Archive'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (account.archived) {
      await state.restoreAccount(account.id);
    } else {
      await state.archiveAccount(account.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tracked accounts'),
        actions: [
          IconButton(
            tooltip: 'Add account',
            onPressed: () => _edit(context),
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          if (state.allAccounts.isEmpty) {
            return EmptyState(
              icon: Icons.account_balance_outlined,
              title: 'No accounts yet',
              message:
                  'Wuduh creates an account when a bank message contains a bank name or masked card number.',
              actionLabel: 'Add an account',
              onAction: () => _edit(context),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 3, 18, 26),
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.mint.withValues(alpha: .13),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: AppColors.mintDark,
                      size: 20,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Same bank, different card? Masked digits keep each account separate automatically.',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              for (final account in state.allAccounts) ...[
                Builder(
                  builder: (context) {
                    final balance = state.displayBalanceFor(
                      accountId: account.id,
                    );
                    final accent = account.colorValue == null
                        ? categoryColor(account.identityKey.hashCode.abs())
                        : Color(account.colorValue!);
                    return AppCard(
                      onTap: () => _edit(context, account),
                      padding: const EdgeInsets.all(11),
                      child: Row(
                        children: [
                          Container(
                            width: 5,
                            height: 70,
                            decoration: BoxDecoration(
                              color: account.archived
                                  ? Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant
                                        .withValues(alpha: .45)
                                  : accent,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                          const SizedBox(width: 12),
                          BankBrandAvatar(account: account, size: 46),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        account.displayName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    if (state.defaultAccountId == account.id)
                                      const _IdentityChip('Default'),
                                    if (account.archived)
                                      const _IdentityChip('Archived'),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  account.bankName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    _IdentityChip(account.kind.shortLabel),
                                    _IdentityChip(
                                      account.last4 == null
                                          ? 'No digits'
                                          : '•••• ${account.last4}',
                                    ),
                                    _IdentityChip(
                                      '${state.transactionCountForAccount(account.id)} txns',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                currencyByCode(state.defaultCurrency).symbol,
                                style: TextStyle(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              MoneyText(
                                amount: balance.abs(),
                                currency: state.defaultCurrency,
                                showSign: balance != 0,
                                type: balance >= 0
                                    ? TransactionType.income
                                    : TransactionType.expense,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              PopupMenuButton<String>(
                                tooltip: 'Account actions',
                                padding: EdgeInsets.zero,
                                onSelected: (value) {
                                  if (value == 'edit') _edit(context, account);
                                  if (value == 'archive') {
                                    _archive(context, account);
                                  }
                                  if (value == 'delete') {
                                    _delete(context, account);
                                  }
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'edit',
                                    child: Text('Edit'),
                                  ),
                                  PopupMenuItem(
                                    value: 'archive',
                                    child: Text(
                                      account.archived ? 'Restore' : 'Archive',
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text(
                                      'Remove',
                                      style: TextStyle(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.error,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
              ],
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(context),
        backgroundColor: AppColors.ink,
        foregroundColor: AppColors.mint,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add account',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}

class _IdentityChip extends StatelessWidget {
  const _IdentityChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.surfaceContainerHighest.withValues(alpha: .72),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _AccountEditor extends StatefulWidget {
  const _AccountEditor({this.account});

  final BankAccount? account;

  @override
  State<_AccountEditor> createState() => _AccountEditorState();
}

class _AccountEditorState extends State<_AccountEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nicknameController;
  late final TextEditingController _last4Controller;
  late final TextEditingController _otherBankController;
  late AccountKind _kind;
  late String _bankId;
  late int _colorValue;

  @override
  void initState() {
    super.initState();
    final account = widget.account;
    _kind = account?.kind ?? AccountKind.bankAccount;
    _bankId = account?.bankId ?? 'bank_muscat';
    _colorValue =
        account?.colorValue ?? AccountsScreen._accountPalette.first.toARGB32();
    _nicknameController = TextEditingController(text: account?.nickname ?? '');
    _last4Controller = TextEditingController(text: account?.last4 ?? '');
    _otherBankController = TextEditingController(
      text: account?.bankId == null && account?.kind != AccountKind.cash
          ? account?.bankName ?? ''
          : '',
    );
    if (account != null &&
        account.bankId == null &&
        account.kind != AccountKind.cash) {
      _bankId = 'other';
    }
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _last4Controller.dispose();
    _otherBankController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final isCash = _kind == AccountKind.cash;
    final bank = isCash
        ? null
        : _bankId == 'other'
        ? null
        : BrandCatalog.bankById(_bankId);
    final bankName = isCash
        ? 'Cash'
        : bank?.name ?? _otherBankController.text.trim();
    final account = BankAccount(
      id:
          widget.account?.id ??
          'account-${DateTime.now().microsecondsSinceEpoch}',
      bankId: bank?.id,
      bankName: bankName,
      kind: _kind,
      last4: isCash || _last4Controller.text.isEmpty
          ? null
          : _last4Controller.text,
      nickname: _nicknameController.text.trim(),
      colorValue: _colorValue,
      archived: widget.account?.archived ?? false,
    );
    Navigator.pop(context, account);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final isCash = _kind == AccountKind.cash;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 22 + bottom),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.account == null ? 'Add account' : 'Edit account',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 18),
              DropdownButtonFormField<AccountKind>(
                initialValue: _kind,
                decoration: const InputDecoration(
                  labelText: 'Account type',
                  prefixIcon: Icon(Icons.credit_card_rounded),
                ),
                items: AccountKind.values
                    .map(
                      (kind) => DropdownMenuItem(
                        value: kind,
                        child: Text(kind.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _kind = value ?? _kind),
              ),
              if (!isCash) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _bankId,
                  decoration: const InputDecoration(
                    labelText: 'Bank',
                    prefixIcon: Icon(Icons.account_balance_rounded),
                  ),
                  items: [
                    for (final bank in BrandCatalog.banks)
                      DropdownMenuItem(value: bank.id, child: Text(bank.name)),
                    const DropdownMenuItem(
                      value: 'other',
                      child: Text('Another bank'),
                    ),
                  ],
                  onChanged: (value) =>
                      setState(() => _bankId = value ?? _bankId),
                ),
                if (_bankId == 'other') ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _otherBankController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Bank name',
                      prefixIcon: Icon(Icons.edit_outlined),
                    ),
                    validator: (value) => (value ?? '').trim().isEmpty
                        ? 'Enter the bank name'
                        : null,
                  ),
                ],
                const SizedBox(height: 12),
                TextFormField(
                  controller: _last4Controller,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Last digits (recommended)',
                    hintText: '4821',
                    prefixIcon: Icon(Icons.password_rounded),
                    helperText:
                        'Used only to separate your accounts. Never enter the full number.',
                  ),
                  validator: (value) {
                    final length = (value ?? '').length;
                    if (length != 0 && length < 3) return 'Enter 3 or 4 digits';
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _nicknameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nickname (optional)',
                  hintText: 'Everyday account',
                  prefixIcon: Icon(Icons.label_outline_rounded),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Account color',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final color in AccountsScreen._accountPalette)
                    InkWell(
                      onTap: () =>
                          setState(() => _colorValue = color.toARGB32()),
                      borderRadius: BorderRadius.circular(999),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _colorValue == color.toARGB32()
                                ? Theme.of(context).colorScheme.onSurface
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: _colorValue == color.toARGB32()
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check_rounded),
                label: Text(
                  widget.account == null ? 'Add account' : 'Save changes',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

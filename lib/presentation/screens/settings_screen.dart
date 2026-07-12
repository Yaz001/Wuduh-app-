import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/currencies.dart';
import '../../domain/models/bank_account.dart';
import '../../domain/models/transaction_entry.dart';
import '../state/app_state.dart';
import '../widgets/app_card.dart';
import '../widgets/brand_mark.dart';
import '../widgets/money_text.dart';
import 'accounts_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({required this.state, super.key});

  static const _allAccountsSelection = '__all_accounts__';
  static const _manageAccountsSelection = '__manage_accounts__';

  final AppState state;

  Future<void> _chooseCurrency(BuildContext context) async {
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Default currency'),
        children: [
          for (final currency in appCurrencies)
            ListTile(
              onTap: () => Navigator.pop(context, currency.code),
              leading: Icon(
                currency.code == state.defaultCurrency
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: currency.code == state.defaultCurrency
                    ? AppColors.mintDark
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              title: Text(
                currencyDisplayLabel(currency.code),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                '${currency.symbol} · ${currency.decimals} decimal places',
              ),
            ),
        ],
      ),
    );
    if (selected != null) await state.setDefaultCurrency(selected);
  }

  Future<void> _chooseDefaultAccount(BuildContext context) async {
    if (state.accounts.isEmpty) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => AccountsScreen(state: state)),
      );
      return;
    }

    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const _SettingIcon(
                    icon: Icons.account_tree_outlined,
                    color: AppColors.gold,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Default account',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'This controls the balance, reports, ledger filter, and manual transaction account across Wuduh.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 14),
              _DefaultAccountOption(
                icon: Icons.all_inbox_rounded,
                title: 'All accounts',
                subtitle: 'Show the full local ledger',
                selected: state.defaultAccountId == null,
                onTap: () => Navigator.pop(context, _allAccountsSelection),
              ),
              const SizedBox(height: 8),
              for (final account in state.accounts) ...[
                _DefaultAccountOption(
                  icon: _accountKindIcon(account.kind),
                  title: account.displayName,
                  subtitle: account.fullLabel,
                  account: account,
                  balance: state.displayBalanceFor(accountId: account.id),
                  currency: state.defaultCurrency,
                  selected: state.defaultAccountId == account.id,
                  onTap: () => Navigator.pop(context, account.id),
                ),
                const SizedBox(height: 8),
              ],
              const Divider(height: 21),
              ListTile(
                contentPadding: EdgeInsets.zero,
                onTap: () => Navigator.pop(context, _manageAccountsSelection),
                leading: const Icon(Icons.edit_note_rounded),
                title: const Text(
                  'Manage tracked accounts',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
        ),
      ),
    );

    if (selected == null || !context.mounted) return;
    if (selected == _manageAccountsSelection) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => AccountsScreen(state: state)),
      );
      return;
    }
    final nextId = selected == _allAccountsSelection ? null : selected;
    final nextLabel = nextId == null
        ? 'All accounts'
        : state.accountFor(nextId)?.displayName ?? 'this account';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.swap_horiz_rounded),
        title: Text('Switch to $nextLabel?'),
        content: Text(
          nextId == null
              ? 'Home, reports, ledger filters, and new manual transactions will use all accounts.'
              : 'Home, reports, ledger filters, and new manual transactions will use $nextLabel by default.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Switch'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await state.setDefaultAccountId(nextId);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Active view changed to $nextLabel.')),
    );
  }

  IconData _accountKindIcon(AccountKind kind) => switch (kind) {
    AccountKind.creditCard => Icons.credit_card_rounded,
    AccountKind.debitCard => Icons.credit_card_rounded,
    AccountKind.wallet => Icons.account_balance_wallet_rounded,
    AccountKind.cash => Icons.payments_rounded,
    AccountKind.bankAccount => Icons.account_balance_rounded,
  };

  Future<void> _deleteAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          Icons.delete_forever_outlined,
          color: Theme.of(context).colorScheme.error,
        ),
        title: const Text('Clear your ledger?'),
        content: const Text(
          'All transactions stored by Wuduh on this device will be deleted. This cannot be undone.',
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
            child: const Text('Delete all'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await state.clearAllData();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your local ledger has been cleared.')),
      );
    }
  }

  Future<void> _restoreDemo(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Load sample data?'),
        content: const Text(
          'This replaces your current ledger with a small demo set.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Load demo'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await state.restoreSampleData();
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Sample data is ready.')));
    }
  }

  void _showPrivacy(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const _PrivacySheet(),
    );
  }

  void _showAutomation(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _AutomationSheet(
        isAndroid: !kIsWeb && defaultTargetPlatform == TargetPlatform.android,
        state: state,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isAndroid =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    final defaultAccount = state.defaultAccount;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 2, 18, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(21),
            ),
            child: Row(
              children: [
                const BrandMark(size: 46, dark: false),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Wuduh · وضوح',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Private Omani personal finance',
                        style: TextStyle(color: Color(0xFFABBDC2)),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.mint.withValues(alpha: .15),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: const Text(
                    'NO LOGIN',
                    style: TextStyle(
                      color: AppColors.mint,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .8,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 19),
          const _SettingsLabel('Preferences'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  value: state.darkMode,
                  onChanged: state.setDarkMode,
                  secondary: const _SettingIcon(
                    icon: Icons.dark_mode_outlined,
                    color: AppColors.lilac,
                  ),
                  title: const Text(
                    'Dark appearance',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Easier on the eyes at night'),
                ),
                const Divider(height: 1, indent: 68),
                ListTile(
                  onTap: () => _chooseCurrency(context),
                  leading: const _SettingIcon(
                    icon: Icons.currency_exchange_rounded,
                    color: AppColors.mintDark,
                  ),
                  title: const Text(
                    'Default currency',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Used for manual transactions'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        currencyByCode(state.defaultCurrency).symbol,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 19),
          const _SettingsLabel('Money sources'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  onTap: () => _chooseDefaultAccount(context),
                  leading: const _SettingIcon(
                    icon: Icons.account_tree_outlined,
                    color: AppColors.gold,
                  ),
                  title: const Text(
                    'Default account',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    defaultAccount == null
                        ? (state.accounts.isEmpty
                              ? 'Add accounts to switch views'
                              : 'All tracked accounts')
                        : '${defaultAccount.displayName} · ${defaultAccount.maskedLabel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
                const Divider(height: 1, indent: 68),
                ListTile(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AccountsScreen(state: state),
                    ),
                  ),
                  leading: const _SettingIcon(
                    icon: Icons.account_balance_outlined,
                    color: AppColors.gold,
                  ),
                  title: const Text(
                    'Tracked accounts',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    state.accounts.isEmpty
                        ? 'Add account, card, wallet, or cash'
                        : '${state.accounts.length} tracked ${state.accounts.length == 1 ? 'account' : 'accounts'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ),
          const SizedBox(height: 19),
          const _SettingsLabel('Automation & privacy'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  onTap: () => _showAutomation(context),
                  leading: const _SettingIcon(
                    icon: Icons.sms_outlined,
                    color: AppColors.coral,
                  ),
                  title: Text(
                    isAndroid ? 'Automatic SMS setup' : 'iOS Shortcut setup',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    isAndroid
                        ? 'Enable one-time notification handoff'
                        : 'Add the Shortcut handoff',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
                const Divider(height: 1, indent: 68),
                ListTile(
                  onTap: () => _showPrivacy(context),
                  leading: const _SettingIcon(
                    icon: Icons.shield_outlined,
                    color: AppColors.sky,
                  ),
                  title: const Text(
                    'Privacy promise',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('How your financial data is handled'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ),
          const SizedBox(height: 19),
          const _SettingsLabel('Data'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  onTap: () => _restoreDemo(context),
                  leading: const _SettingIcon(
                    icon: Icons.science_outlined,
                    color: AppColors.gold,
                  ),
                  title: const Text(
                    'Load sample data',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Replace ledger with a small demo'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
                const Divider(height: 1, indent: 68),
                ListTile(
                  onTap: () => _deleteAll(context),
                  leading: _SettingIcon(
                    icon: Icons.delete_outline_rounded,
                    color: theme.colorScheme.error,
                  ),
                  title: Text(
                    'Delete all transactions',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.error,
                    ),
                  ),
                  subtitle: const Text('Clear all local finance data'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 21),
          Center(
            child: Column(
              children: [
                Text(
                  'Wuduh 1.0.0',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Local budgeting only · Independent, not a government service',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant.withValues(
                      alpha: .75,
                    ),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsLabel extends StatelessWidget {
  const _SettingsLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 7),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

class _SettingIcon extends StatelessWidget {
  const _SettingIcon({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withValues(alpha: .13),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(icon, color: color, size: 18),
    );
  }
}

class _DefaultAccountOption extends StatelessWidget {
  const _DefaultAccountOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.account,
    this.balance,
    this.currency,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  final BankAccount? account;
  final double? balance;
  final String? currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: selected
          ? AppColors.mint.withValues(alpha: .15)
          : theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(15),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        leading: account == null
            ? _SettingIcon(
                icon: icon,
                color: selected ? AppColors.mintDark : AppColors.sky,
              )
            : Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Color(
                    account!.colorValue ?? AppColors.sky.toARGB32(),
                  ).withValues(alpha: .15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: Color(account!.colorValue ?? AppColors.sky.toARGB32()),
                  size: 20,
                ),
              ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
            if (balance != null && currency != null) ...[
              const SizedBox(height: 3),
              MoneyText(
                amount: balance!.abs(),
                currency: currency!,
                showSign: balance != 0,
                type: balance! >= 0
                    ? TransactionType.income
                    : TransactionType.expense,
                style: TextStyle(
                  color: balance! >= 0 ? AppColors.mintDark : AppColors.coral,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ],
        ),
        isThreeLine: balance != null && currency != null,
        titleAlignment: ListTileTitleAlignment.center,
        horizontalTitleGap: 12,
        dense: false,
        minVerticalPadding: 8,
        minTileHeight: balance != null && currency != null ? 76 : null,
        leadingAndTrailingTextStyle: theme.textTheme.bodyMedium,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        visualDensity: VisualDensity.compact,
        trailing: Icon(
          selected
              ? Icons.radio_button_checked_rounded
              : Icons.radio_button_off_rounded,
          color: selected
              ? AppColors.mintDark
              : theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _PrivacySheet extends StatelessWidget {
  const _PrivacySheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const _SettingIcon(
                  icon: Icons.shield_outlined,
                  color: AppColors.mintDark,
                ),
                const SizedBox(width: 12),
                Text(
                  'Your data stays yours',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 17),
            const _PrivacyPoint(
              title: 'No account or login',
              body:
                  'Wuduh opens directly on your phone. It never asks for an email, password, or cloud account.',
            ),
            const _PrivacyPoint(
              title: 'On-device analysis',
              body:
                  'Bank message text is parsed by code running inside Wuduh, then discarded after extraction. No AI or external server receives it.',
            ),
            const _PrivacyPoint(
              title: 'Local storage',
              body:
                  'Transactions and preferences are stored in the app’s private space on this device.',
            ),
            const _PrivacyPoint(
              title: 'You stay in control',
              body:
                  'You review imports, can edit every field, and can delete all Wuduh data at any time.',
            ),
            const SizedBox(height: 11),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Understood'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivacyPoint extends StatelessWidget {
  const _PrivacyPoint({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 3),
            child: Icon(
              Icons.check_circle_rounded,
              color: AppColors.mintDark,
              size: 19,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AutomationSheet extends StatelessWidget {
  const _AutomationSheet({required this.isAndroid, required this.state});

  final bool isAndroid;
  final AppState state;

  Future<void> _openAndroidAccess(BuildContext context) async {
    final opened = await state.openAndroidNotificationAccessSettings();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          opened
              ? 'Enable “Wuduh automatic import” once, then return to Wuduh.'
              : 'Could not open Android Notification Access on this device.',
        ),
      ),
    );
  }

  Future<void> _importQueuedNow(BuildContext context) async {
    final count = await state.importRecentMessages();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          count == 0
              ? 'No new bank notifications were waiting.'
              : '$count ${count == 1 ? 'transaction was' : 'transactions were'} imported.',
        ),
      ),
    );
  }

  Future<void> _openShortcut(BuildContext context) async {
    final opened = await state.openShortcutInstaller();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          opened
              ? (state.hasIosShortcutInstaller
                    ? 'Shortcut installer opened.'
                    : 'Shortcuts opened. Add the publisher iCloud link before release.')
              : 'Could not open Shortcuts on this device.',
        ),
      ),
    );
  }

  Future<void> _copyAutomationUrl(BuildContext context) async {
    await Clipboard.setData(
      const ClipboardData(text: 'wuduh://sms?body=[Encoded Text]'),
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Wuduh automation URL copied.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final steps = isAndroid
        ? const [
            (
              'Enable once',
              'Tap the button below and allow “Wuduh automatic import” in Android Notification Access.',
            ),
            (
              'Keep SMS previews visible',
              'Wuduh reads only matching bank notification text and queues it locally on this phone.',
            ),
            (
              'Open Wuduh anytime',
              'Queued bank alerts are parsed and added automatically when the app starts.',
            ),
          ]
        : const [
            (
              'Install the Shortcut',
              'Tap the installer link from Settings. The Shortcut can ask for bank senders and keywords.',
            ),
            (
              'Connect Message automation',
              'In Shortcuts, use a Message trigger for your bank sender names or transaction words.',
            ),
            (
              'Run without asking',
              'After setup, set the automation to run immediately so matching messages open Wuduh automatically.',
            ),
          ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isAndroid ? 'Automatic SMS import' : 'iPhone Shortcut import',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              isAndroid
                  ? 'Android store policy makes direct inbox scraping risky. This setup uses explicit Notification Access instead: Wuduh only queues notifications that look like bank transaction alerts.'
                  : 'iOS does not let apps read Messages directly. The supported path is a Shortcut plus personal Message automation; after one-time setup it can run without asking.',
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 19),
            for (var index = 0; index < steps.length; index++)
              _SetupStep(
                number: '${index + 1}',
                title: steps[index].$1,
                body: steps[index].$2,
              ),
            const SizedBox(height: 8),
            if (isAndroid) ...[
              FilledButton.icon(
                onPressed: () => _openAndroidAccess(context),
                icon: const Icon(Icons.notifications_active_outlined),
                label: const Text('Open notification access'),
              ),
              const SizedBox(height: 9),
              OutlinedButton.icon(
                onPressed: () => _importQueuedNow(context),
                icon: const Icon(Icons.download_done_rounded),
                label: const Text('Import queued alerts now'),
              ),
            ] else ...[
              FilledButton.icon(
                onPressed: () => _openShortcut(context),
                icon: const Icon(Icons.auto_awesome_motion_outlined),
                label: Text(
                  state.hasIosShortcutInstaller
                      ? 'Install Wuduh Shortcut'
                      : 'Open Shortcuts app',
                ),
              ),
              const SizedBox(height: 9),
              OutlinedButton.icon(
                onPressed: () => _copyAutomationUrl(context),
                icon: const Icon(Icons.copy_rounded),
                label: const Text('Copy Wuduh automation URL'),
              ),
            ],
            const SizedBox(height: 9),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetupStep extends StatelessWidget {
  const _SetupStep({
    required this.number,
    required this.title,
    required this.body,
  });

  final String number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.mintPale,
            foregroundColor: AppColors.mintDark,
            child: Text(
              number,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

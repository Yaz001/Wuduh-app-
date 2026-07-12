import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/sms_parse_result.dart';
import '../../domain/models/bank_account.dart';
import '../../domain/models/transaction_entry.dart';
import '../state/app_state.dart';
import '../widgets/app_card.dart';
import '../widgets/brand_avatar.dart';
import '../widgets/money_text.dart';
import 'add_edit_transaction_screen.dart';

class SmsAnalyzerScreen extends StatefulWidget {
  const SmsAnalyzerScreen({required this.state, super.key});

  final AppState state;

  @override
  State<SmsAnalyzerScreen> createState() => _SmsAnalyzerScreenState();
}

class _SmsAnalyzerScreenState extends State<SmsAnalyzerScreen> {
  final _controller = TextEditingController();
  SmsParseResult? _result;
  String? _lastPending;

  static const _examples = [
    (
      'OMR · Oman',
      'Bank Muscat: Your account 3101*500 has been debited OMR 8.750 at TALABAT on 30/06 14:32.',
    ),
    (
      'AED · UAE',
      'POS purchase AED 42.50 at CAREEM on 29/06 using card ending 2244.',
    ),
    (
      'SAR · Saudi Arabia',
      'Your account ending 9182 was debited SR 65.25 at JARIR on 28/06.',
    ),
    (
      'QAR · Qatar',
      'Card purchase QR 32.00 at COSTA COFFEE on 27/06 card ending 4411.',
    ),
    (
      'BHD · Bahrain',
      'Debit card ending 3901 paid BHD 12.650 at LULU on 26/06.',
    ),
    (
      'KWD · Kuwait',
      'Your account was credited KD 250.125 from salary on 25/06.',
    ),
    (
      'USD · United States',
      'Online purchase USD 19.99 at NETFLIX on 24/06 card ending 7001.',
    ),
    (
      'EUR · Europe',
      'POS purchase €14.50 at STARBUCKS on 23/06 card ending 8120.',
    ),
    ('GBP · UK', 'Card purchase £9.75 at AMAZON UK on 22/06 card ending 6612.'),
  ];

  @override
  void initState() {
    super.initState();
    _acceptPending();
  }

  @override
  void didUpdateWidget(covariant SmsAnalyzerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _acceptPending();
  }

  void _acceptPending() {
    final pending = widget.state.pendingSms;
    if (pending == null || pending == _lastPending) return;
    _lastPending = pending;
    _controller.text = pending;
    _result = widget.state.analyzeSms(pending);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {});
        widget.state.consumePendingSms();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _analyze() {
    FocusScope.of(context).unfocus();
    final message = _controller.text.trim();
    if (message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Paste a bank message first.')),
      );
      return;
    }
    setState(() => _result = widget.state.analyzeSms(message));
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || text.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('There is no text on the clipboard.')),
        );
      }
      return;
    }
    _controller.text = text;
    _analyze();
  }

  Future<void> _chooseExample() async {
    final message = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const _CurrencyExampleSheet(),
    );
    if (message == null) return;
    _controller.text = message;
    _analyze();
  }

  Future<void> _reviewAndSave() async {
    final result = _result;
    if (result == null || !result.canSave) return;
    if (widget.state.hasImported(result.originalMessage)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This message is already in your ledger.'),
        ),
      );
      return;
    }
    final saved = await Navigator.push<TransactionEntry>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AddEditTransactionScreen(state: widget.state, smsDraft: result),
      ),
    );
    if (saved != null && mounted) {
      setState(() {
        _controller.clear();
        _result = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaction added to your ledger.')),
      );
    }
  }

  void _showIosSetup() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const _IosShortcutSheet(),
    );
  }

  void _showAndroidSetup() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const _AndroidImportSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isAndroid =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analyze bank SMS'),
        actions: [
          IconButton(
            tooltip: 'How it works',
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              builder: (context) => const _HowItWorksSheet(),
            ),
            icon: const Icon(Icons.help_outline_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 2, 20, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.mint.withValues(alpha: .13),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  color: AppColors.mintDark,
                  size: 20,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Private by design. Analysis happens on this device and bank messages are never uploaded.',
                    style: TextStyle(fontWeight: FontWeight.w600, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Text('Bank message', style: theme.textTheme.titleMedium),
              const Spacer(),
              TextButton.icon(
                onPressed: _paste,
                icon: const Icon(Icons.content_paste_rounded, size: 17),
                label: const Text('Paste'),
              ),
            ],
          ),
          const SizedBox(height: 7),
          TextField(
            controller: _controller,
            minLines: 6,
            maxLines: 9,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) {
              if (_result != null) setState(() => _result = null);
            },
            decoration: InputDecoration(
              hintText:
                  'Paste the transaction alert you received from your bank…',
              alignLabelWithHint: true,
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : Align(
                      widthFactor: 1,
                      heightFactor: 1,
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 7),
                        child: IconButton(
                          tooltip: 'Clear',
                          onPressed: () => setState(() {
                            _controller.clear();
                            _result = null;
                          }),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: _chooseExample,
              child: const Text('Try a currency example'),
            ),
          ),
          const SizedBox(height: 7),
          FilledButton.icon(
            onPressed: _analyze,
            icon: const Icon(Icons.auto_awesome_rounded),
            label: const Text('Analyze message'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: isAndroid ? _showAndroidSetup : _showIosSetup,
            icon: Icon(
              isAndroid
                  ? Icons.ios_share_rounded
                  : Icons.auto_awesome_motion_outlined,
            ),
            label: Text(
              isAndroid ? 'Set up Android import' : 'Set up iOS Shortcut',
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 360),
            switchInCurve: Curves.easeOutCubic,
            child: _result == null
                ? const SizedBox.shrink()
                : Padding(
                    key: ValueKey(_result!.originalMessage),
                    padding: const EdgeInsets.only(top: 25),
                    child: _AnalysisResultCard(
                      result: _result!,
                      onSave: _reviewAndSave,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _CurrencyExampleSheet extends StatelessWidget {
  const _CurrencyExampleSheet();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Try a currency sample', style: theme.textTheme.titleLarge),
            const SizedBox(height: 7),
            Text(
              'Pick a sample bank message. Wuduh will parse it locally so you can see how different currencies behave.',
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: _SmsAnalyzerScreenState._examples.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = _SmsAnalyzerScreenState._examples[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    onTap: () => Navigator.pop(context, item.$2),
                    leading: CircleAvatar(
                      backgroundColor: AppColors.mintPale,
                      foregroundColor: AppColors.mintDark,
                      child: Text(
                        item.$1.substring(0, 3),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    title: Text(
                      item.$1,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(
                      item.$2,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnalysisResultCard extends StatelessWidget {
  const _AnalysisResultCard({required this.result, required this.onSave});

  final SmsParseResult result;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isIncome = result.type == TransactionType.income;
    return AppCard(
      border: Border.all(
        color: result.canSave
            ? AppColors.mint.withValues(alpha: .65)
            : theme.colorScheme.error.withValues(alpha: .5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: (result.canSave ? AppColors.mint : AppColors.coral)
                      .withValues(alpha: .15),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  children: [
                    Icon(
                      result.canSave
                          ? Icons.check_circle_outline_rounded
                          : Icons.error_outline_rounded,
                      color: result.canSave
                          ? AppColors.mintDark
                          : theme.colorScheme.error,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      result.canSave
                          ? 'Message understood'
                          : 'Amount not found',
                      style: TextStyle(
                        color: result.canSave
                            ? AppColors.mintDark
                            : theme.colorScheme.error,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                '${(result.confidence * 100).round()}% match',
                style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              MerchantBrandAvatar(
                merchant: result.merchant,
                category: result.category,
                size: 58,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.merchant,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${result.category.label} · ${shortDate(result.date)}',
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (result.amount != null)
                MoneyText(
                  amount: result.amount!,
                  currency: result.currency,
                  showSign: true,
                  type: result.type,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: isIncome
                        ? AppColors.mintDark
                        : theme.colorScheme.onSurface,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _DetectedField(
                  label: 'Type',
                  value: isIncome ? 'Income' : 'Expense',
                ),
              ),
              Expanded(
                child: _DetectedField(
                  label: 'Currency',
                  value: result.currency,
                ),
              ),
              Expanded(
                child: _DetectedField(
                  label: 'Date',
                  value: shortDate(result.date),
                ),
              ),
            ],
          ),
          if (result.detectedAccount != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  const Icon(Icons.account_balance_outlined, size: 18),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      _accountLabel(result),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const Text(
                    'Detected',
                    style: TextStyle(
                      color: AppColors.mintDark,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 21),
          FilledButton.icon(
            onPressed: result.canSave ? onSave : null,
            icon: const Icon(Icons.edit_note_rounded),
            label: const Text('Review & save'),
          ),
          const SizedBox(height: 7),
          Center(
            child: Text(
              'You can correct every field before saving.',
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _accountLabel(SmsParseResult result) {
    final account = result.detectedAccount!;
    final bank = account.bankName ?? 'Bank';
    final digits = account.last4 == null ? '' : ' •••• ${account.last4}';
    return '$bank · ${account.kind.shortLabel}$digits';
  }
}

class _DetectedField extends StatelessWidget {
  const _DetectedField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _HowItWorksSheet extends StatelessWidget {
  const _HowItWorksSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'How SMS analysis works',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            const _Step(
              number: '1',
              title: 'Bring in a message',
              body:
                  'Paste one, import from Android, or hand it off from iOS Shortcuts.',
            ),
            const _Step(
              number: '2',
              title: 'Wuduh reads it locally',
              body:
                  'Amount, currency, payee, date, and direction are detected on your phone.',
            ),
            const _Step(
              number: '3',
              title: 'Review and file',
              body:
                  'Confirm the details and the transaction joins your private ledger.',
            ),
          ],
        ),
      ),
    );
  }
}

class _IosShortcutSheet extends StatelessWidget {
  const _IosShortcutSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Automatic import on iPhone',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 7),
            Text(
              'Apple does not allow apps to read the SMS inbox directly. A personal Shortcut can securely hand matching messages to Wuduh.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 18),
            const _Step(
              number: '1',
              title: 'Add your accounts first',
              body:
                  'In Wuduh, add each bank account/card with a nickname and last 4 digits. Never enter the full number.',
            ),
            const _Step(
              number: '2',
              title: 'Add the shared Shortcut',
              body:
                  'The shared Shortcut can ask for your bank sender names and trigger words before it is added.',
            ),
            const _Step(
              number: '3',
              title: 'Create the Message automation',
              body:
                  'In Shortcuts › Automation, choose Message and select your bank senders or bank keywords.',
            ),
            const _Step(
              number: '4',
              title: 'URL-encode the message',
              body: 'Add “URL Encode” for the incoming message content.',
            ),
            const _Step(
              number: '5',
              title: 'Open the Wuduh URL',
              body: 'Open URL: wuduh://sms?body=[Encoded Text]',
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Got it'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AndroidImportSheet extends StatelessWidget {
  const _AndroidImportSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Simple import on Android',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 7),
            Text(
              'For store safety and user trust, Wuduh does not read the whole SMS inbox. Share one bank message to Wuduh, or paste it here. Parsing still happens locally.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 18),
            const _Step(
              number: '1',
              title: 'Add your accounts first',
              body:
                  'Add every account/card once with bank name, nickname, and last 4 digits so Wuduh keeps them separate.',
            ),
            const _Step(
              number: '2',
              title: 'Share the bank SMS',
              body:
                  'Open Messages, select/copy the bank alert, then choose Share › Wuduh when the phone offers it.',
            ),
            const _Step(
              number: '3',
              title: 'Review and save',
              body:
                  'Wuduh opens the analyzer with the message filled in. You confirm it before saving.',
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Got it'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.title, required this.body});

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

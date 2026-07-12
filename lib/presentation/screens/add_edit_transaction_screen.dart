import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/currencies.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/sms_parse_result.dart';
import '../../domain/models/transaction_entry.dart';
import '../../domain/models/bank_account.dart';
import '../state/app_state.dart';
import '../widgets/category_icon.dart';

class AddEditTransactionScreen extends StatefulWidget {
  const AddEditTransactionScreen({
    required this.state,
    super.key,
    this.transaction,
    this.smsDraft,
  });

  final AppState state;
  final TransactionEntry? transaction;
  final SmsParseResult? smsDraft;

  @override
  State<AddEditTransactionScreen> createState() =>
      _AddEditTransactionScreenState();
}

class _AddEditTransactionScreenState extends State<AddEditTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _merchantController;
  late final TextEditingController _noteController;
  late TransactionType _type;
  late TransactionCategory _category;
  late DateTime _date;
  late String _currency;
  String? _accountId;
  var _saving = false;

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.transaction;
    final draft = widget.smsDraft;
    _type = existing?.type ?? draft?.type ?? TransactionType.expense;
    _category =
        existing?.category ?? draft?.category ?? TransactionCategory.other;
    _date = existing?.date ?? draft?.date ?? DateTime.now();
    _currency =
        existing?.currency ?? draft?.currency ?? widget.state.defaultCurrency;
    _accountId =
        existing?.accountId ??
        (draft?.detectedAccount == null ? widget.state.defaultAccountId : null);
    _amountController = TextEditingController(
      text:
          existing?.amount.toStringAsFixed(
            currencyDecimals(existing.currency),
          ) ??
          (draft?.amount == null
              ? ''
              : draft!.amount!.toStringAsFixed(
                  currencyDecimals(draft.currency),
                )),
    );
    _merchantController = TextEditingController(
      text:
          existing?.merchant ??
          (draft?.merchant == 'Bank transaction' ||
                  draft?.merchant == 'Money received'
              ? ''
              : draft?.merchant ?? ''),
    );
    _noteController = TextEditingController(text: existing?.note ?? '');
  }

  @override
  void dispose() {
    _amountController.dispose();
    _merchantController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (selected == null) return;
    setState(() {
      _date = DateTime(
        selected.year,
        selected.month,
        selected.day,
        _date.hour,
        _date.minute,
      );
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final amount = double.parse(_amountController.text.replaceAll(',', ''));
    final existing = widget.transaction;
    var accountId = _accountId;
    if (accountId == null && widget.smsDraft?.detectedAccount != null) {
      accountId = await widget.state.resolveDetectedAccount(
        widget.smsDraft!.detectedAccount,
      );
    }
    final entry = TransactionEntry(
      id: existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      type: _type,
      amount: amount,
      currency: _currency,
      merchant: _merchantController.text.trim(),
      date: _date,
      category: _category,
      source:
          existing?.source ??
          (widget.smsDraft == null
              ? TransactionSource.manual
              : TransactionSource.sms),
      note: _noteController.text.trim(),
      sourceFingerprint:
          existing?.sourceFingerprint ?? widget.smsDraft?.fingerprint,
      accountId: accountId,
    );
    if (_isEditing) {
      await widget.state.updateTransaction(entry);
    } else {
      await widget.state.addTransaction(entry);
    }
    if (mounted) Navigator.pop(context, entry);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final fieldSurface = isLight ? Colors.white : theme.colorScheme.surface;
    final strongBorder = isLight
        ? AppColors.ink.withValues(alpha: .22)
        : theme.colorScheme.outlineVariant.withValues(alpha: .70);
    final selectedFill = isLight ? AppColors.ink : AppColors.mint;
    final selectedText = isLight ? Colors.white : AppColors.ink;
    final unselectedFill = isLight
        ? Colors.white
        : theme.colorScheme.surfaceContainerHighest.withValues(alpha: .18);
    OutlineInputBorder fieldBorder(Color color, double width) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width),
        );

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit transaction' : 'Add transaction'),
      ),
      body: Theme(
        data: theme.copyWith(
          inputDecorationTheme: theme.inputDecorationTheme.copyWith(
            fillColor: fieldSurface,
            hintStyle: TextStyle(
              color: theme.colorScheme.onSurface.withValues(alpha: .68),
              fontWeight: FontWeight.w500,
            ),
            enabledBorder: fieldBorder(strongBorder, 1.25),
            focusedBorder: fieldBorder(AppColors.mintDark, 2),
            errorBorder: fieldBorder(theme.colorScheme.error, 1.25),
            focusedErrorBorder: fieldBorder(theme.colorScheme.error, 2),
          ),
        ),
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 32),
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: fieldSurface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: strongBorder, width: 1.25),
                ),
                child: SegmentedButton<TransactionType>(
                  segments: const [
                    ButtonSegment(
                      value: TransactionType.expense,
                      label: Text('Expense'),
                      icon: Icon(Icons.arrow_upward_rounded),
                    ),
                    ButtonSegment(
                      value: TransactionType.income,
                      label: Text('Income'),
                      icon: Icon(Icons.arrow_downward_rounded),
                    ),
                  ],
                  selected: {_type},
                  showSelectedIcon: false,
                  onSelectionChanged: (value) =>
                      setState(() => _type = value.first),
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.resolveWith((states) {
                      return states.contains(WidgetState.selected)
                          ? selectedFill
                          : unselectedFill;
                    }),
                    foregroundColor: WidgetStateProperty.resolveWith((states) {
                      return states.contains(WidgetState.selected)
                          ? selectedText
                          : theme.colorScheme.onSurface;
                    }),
                    iconColor: WidgetStateProperty.resolveWith((states) {
                      return states.contains(WidgetState.selected)
                          ? selectedText
                          : theme.colorScheme.onSurface;
                    }),
                    minimumSize: const WidgetStatePropertyAll(
                      Size.fromHeight(48),
                    ),
                    textStyle: const WidgetStatePropertyAll(
                      TextStyle(fontWeight: FontWeight.w800),
                    ),
                    overlayColor: WidgetStatePropertyAll(
                      AppColors.mintDark.withValues(alpha: .08),
                    ),
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    side: const WidgetStatePropertyAll(BorderSide.none),
                  ),
                  expandedInsets: EdgeInsets.zero,
                ),
              ),
              const SizedBox(height: 28),
              Text('Amount', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 128,
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _currency,
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 18,
                        ),
                      ),
                      items: appCurrencies
                          .map(
                            (currency) => DropdownMenuItem(
                              value: currency.code,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${currency.symbol} ${currency.code}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    currency.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                      selectedItemBuilder: (context) => appCurrencies
                          .map(
                            (currency) => Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '${currency.symbol} ${currency.code}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) =>
                          setState(() => _currency = value ?? _currency),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _amountController,
                      autofocus: !_isEditing && widget.smsDraft == null,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d{0,3}'),
                        ),
                      ],
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                      decoration: const InputDecoration(
                        hintText: '0.000',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                      ),
                      validator: (value) {
                        final amount = double.tryParse(
                          (value ?? '').replaceAll(',', ''),
                        );
                        if (amount == null || amount <= 0) {
                          return 'Enter an amount';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text('Description', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              TextFormField(
                controller: _merchantController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'Where was this?',
                  prefixIcon: Icon(Icons.storefront_outlined),
                ),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'Add a description' : null,
              ),
              const SizedBox(height: 24),
              Text('Account', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              if (widget.state.accounts.length > 1) ...[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _accountId == null
                        ? (isLight
                              ? const Color(0xFFFFF5D9)
                              : AppColors.gold.withValues(alpha: .15))
                        : (isLight
                              ? const Color(0xFFE9FFF7)
                              : AppColors.mint.withValues(alpha: .15)),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: _accountId == null
                          ? (isLight
                                ? const Color(0xFFB67A00)
                                : AppColors.gold.withValues(alpha: .50))
                          : AppColors.mintDark.withValues(
                              alpha: isLight ? .70 : .50,
                            ),
                      width: 1.2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _accountId == null
                            ? Icons.info_outline_rounded
                            : Icons.verified_outlined,
                        color: _accountId == null
                            ? (isLight
                                  ? const Color(0xFF8A5A00)
                                  : AppColors.gold)
                            : AppColors.mintDark,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _accountId == null
                              ? 'No default account selected. Choose the exact account before saving.'
                              : 'Saving to ${widget.state.accountFor(_accountId)?.fullLabel ?? 'selected account'}.',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _accountId ?? '',
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.account_balance_outlined),
                  helperText: _detectedAccountHint(
                    widget.smsDraft?.detectedAccount,
                  ),
                ),
                items: [
                  DropdownMenuItem(
                    value: '',
                    child: Text(
                      widget.smsDraft?.detectedAccount == null
                          ? 'No account'
                          : 'Use detected account',
                    ),
                  ),
                  for (final account in widget.state.accounts)
                    DropdownMenuItem(
                      value: account.id,
                      child: Text(
                        account.fullLabel,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) =>
                    setState(() => _accountId = value == '' ? null : value),
              ),
              const SizedBox(height: 24),
              Text('Category', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              Wrap(
                spacing: 9,
                runSpacing: 9,
                children: [
                  for (final category in TransactionCategory.values)
                    _categoryChip(context, category),
                ],
              ),
              const SizedBox(height: 24),
              Text('Details', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              ListTile(
                onTap: _pickDate,
                tileColor: fieldSurface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: strongBorder, width: 1.25),
                ),
                leading: Icon(
                  Icons.calendar_today_outlined,
                  color: theme.colorScheme.onSurface,
                ),
                title: const Text(
                  'Date',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                trailing: Text(
                  fullDate(_date),
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _noteController,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Add a note (optional)',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              const SizedBox(height: 30),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_rounded),
                label: Text(_isEditing ? 'Save changes' : 'Add transaction'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _categoryChip(BuildContext context, TransactionCategory category) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final selected = _category == category;
    final foreground = selected
        ? (isLight ? Colors.white : AppColors.ink)
        : theme.colorScheme.onSurface;
    final borderColor = selected
        ? (isLight ? AppColors.ink : AppColors.mint)
        : (isLight
              ? AppColors.ink.withValues(alpha: .22)
              : theme.colorScheme.outlineVariant.withValues(alpha: .70));

    return ChoiceChip(
      selected: selected,
      onSelected: (_) => setState(() => _category = category),
      showCheckmark: false,
      backgroundColor: isLight ? Colors.white : theme.colorScheme.surface,
      selectedColor: isLight ? AppColors.ink : AppColors.mint,
      labelStyle: TextStyle(color: foreground, fontWeight: FontWeight.w800),
      side: BorderSide(color: borderColor, width: selected ? 1.5 : 1.1),
      avatar: Icon(categoryMaterialIcon(category), size: 17, color: foreground),
      label: Text(category.label),
    );
  }

  String? _detectedAccountHint(DetectedAccount? detected) {
    if (detected == null || !detected.hasIdentity || _accountId != null) {
      return null;
    }
    final bank = detected.bankName ?? 'Bank';
    final suffix = detected.last4 == null ? '' : ' •••• ${detected.last4}';
    return 'Detected: $bank · ${detected.kind.shortLabel}$suffix';
  }
}

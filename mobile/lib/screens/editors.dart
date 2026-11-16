import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../controller.dart';
import '../models.dart';
import '../ui.dart';

Future<void> editor(
  BuildContext context,
  RawqController data,
  String mode, {
  Property? property,
  Booking? booking,
  Expense? expense,
  DateTime? initialDate,
}) async {
  if (mode != 'property' && data.properties.isEmpty) {
    success(context, tr(context, 'أضف شاليهك أولاً'));
    return;
  }
  await showRawqSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.palette.canvas,
    sheetAnimationStyle: AnimationStyle(
      duration: motion(context, 240),
      reverseDuration: motion(context, 180),
    ),
    builder: (_) => EditorSheet(
      data: data,
      mode: mode,
      property: property,
      booking: booking,
      expense: expense,
      initialDate: initialDate,
    ),
  );
}

class EditorSheet extends StatefulWidget {
  final RawqController data;
  final String mode;
  final Property? property;
  final Booking? booking;
  final Expense? expense;
  final DateTime? initialDate;
  const EditorSheet({
    super.key,
    required this.data,
    required this.mode,
    this.property,
    this.booking,
    this.expense,
    this.initialDate,
  });
  @override
  State<EditorSheet> createState() => _EditorSheetState();
}

class _EditorSheetState extends State<EditorSheet> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(),
      location = TextEditingController(),
      weekday = TextEditingController(),
      weekend = TextEditingController(),
      amount = TextEditingController(),
      phone = TextEditingController(),
      notes = TextEditingController();
  late DateTime start, end;
  late String propertyId, category;
  bool busy = false, quoting = false, maintenance = false;
  String? error, photo;
  int quoteVersion = 0;
  RawqController get data => widget.data;
  String get mode => widget.mode;
  @override
  void initState() {
    super.initState();
    final b = widget.booking, e = widget.expense, p = widget.property;
    start = b != null
        ? DateTime.parse(b.start)
        : e != null
        ? DateTime.parse(e.date)
        : widget.initialDate ?? muscatToday();
    end = b != null ? DateTime.parse(b.end) : start.add(Duration(days: 1));
    propertyId =
        b?.propertyId ??
        e?.propertyId ??
        p?.id ??
        data.properties.firstOrNull?.id ??
        '';
    category = e?.category ?? expenseCategories.first;
    name.text = p?.name ?? b?.guest ?? e?.name ?? '';
    location.text = p?.location ?? '';
    weekday.text = money(p?.weekday ?? 65000).replaceAll(',', '');
    weekend.text = money(p?.weekend ?? 85000).replaceAll(',', '');
    amount.text = e != null
        ? money(e.amount).replaceAll(',', '')
        : b != null
        ? money(b.amount).replaceAll(',', '')
        : '';
    phone.text = b?.phone ?? '';
    notes.text = b?.notes ?? '';
    maintenance = b?.maintenance ?? false;
    photo = p?.photo == null ? null : base64Encode(p!.photo!);
    if (mode == 'booking' && b == null) loadQuote();
  }

  @override
  void dispose() {
    for (final c in [name, location, weekday, weekend, amount, phone, notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> loadQuote() async {
    if (!end.isAfter(start) || propertyId.isEmpty) return;
    final version = ++quoteVersion;
    setState(() => quoting = true);
    try {
      final q = await data.api.request(
        '/quote',
        method: 'POST',
        body: {
          'property_id': propertyId,
          'start': dayKey(start),
          'end': dayKey(end),
        },
      );
      if (mounted && version == quoteVersion) {
        amount.text = money(q['amount_baisa']).replaceAll(',', '');
        setState(() => error = null);
      }
    } catch (e) {
      if (mounted && version == quoteVersion) {
        setState(() => error = e.toString());
      }
    } finally {
      if (mounted && version == quoteVersion) setState(() => quoting = false);
    }
  }

  Future<void> pickDate(bool checkout) async {
    final chosen = await pickAdaptiveDate(
      context,
      initialDate: checkout ? end : start,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100, 12, 31),
    );
    if (chosen == null || !mounted) return;
    setState(() {
      if (checkout) {
        end = chosen;
      } else {
        start = chosen;
        if (!end.isAfter(start)) end = start.add(Duration(days: 1));
      }
    });
    if (mode == 'booking' && !maintenance) loadQuote();
  }

  Widget input(
    String label,
    TextEditingController controller, {
    bool currency = false,
    bool required = true,
    int lines = 1,
    TextInputType? keyboard,
  }) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
    child: TextFormField(
      controller: controller,
      enabled: !busy,
      maxLines: lines,
      keyboardType: currency
          ? TextInputType.numberWithOptions(decimal: true)
          : keyboard,
      textInputAction: lines == 1
          ? TextInputAction.next
          : TextInputAction.newline,
      maxLength: currency
          ? 14
          : lines > 1
          ? 1000
          : 100,
      style: TextStyle(fontSize: 15, color: context.palette.ink),
      textDirection: currency ? TextDirection.ltr : null,
      decoration: InputDecoration(
        labelText: tr(
          context,
          label,
        ).replaceAll(RegExp(r'\s*\((ر\.ع|OMR)\)'), ''),
        prefixIcon: currency && Directionality.of(context) == TextDirection.ltr
            ? const Padding(
                padding: EdgeInsets.all(12),
                child: OmaniRialSymbol(size: 14),
              )
            : null,
        suffixIcon: currency && Directionality.of(context) == TextDirection.rtl
            ? const Padding(
                padding: EdgeInsets.all(12),
                child: OmaniRialSymbol(size: 14),
              )
            : null,
        labelStyle: TextStyle(fontSize: 12, color: context.palette.muted),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        counterText: '',
      ),
      validator: (v) {
        if (required && (v ?? '').trim().isEmpty) {
          return tr(context, 'هذا الحقل مطلوب');
        }
        if (currency && parseBaisa(v ?? '') == null) {
          return tr(context, 'اكتب مبلغاً صحيحاً، حتى ٣ خانات عشرية');
        }
        return null;
      },
    ),
  );
  Widget dates() => Row(
    children: [
      Expanded(
        child: OutlinedButton.icon(
          onPressed: busy ? null : () => pickDate(false),
          icon: Icon(CupertinoIcons.calendar, size: 17),
          label: AppText(
            '${mode == 'expense' ? 'التاريخ' : 'الوصول'}\n${uiDate(context, dayKey(start))}',
            style: TextStyle(fontSize: 12),
          ),
        ),
      ),
      if (mode != 'expense') ...[
        SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: busy ? null : () => pickDate(true),
            icon: Icon(CupertinoIcons.calendar, size: 17),
            label: AppText(
              'المغادرة\n${uiDate(context, dayKey(end))}',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ),
      ],
    ],
  );
  Future<void> pickPhoto() async {
    try {
      final x = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 80,
      );
      if (x == null) return;
      final bytes = await x.readAsBytes();
      if (!mounted) return;
      if (bytes.length > 2000000) {
        setState(() => error = tr(context, 'اختر صورة أقل من ٢ ميجابايت'));
        return;
      }
      setState(() => photo = base64Encode(bytes));
    } catch (_) {
      if (mounted) {
        setState(
          () => error = tr(context, 'تعذر فتح الصور. تحقق من إذن الوصول'),
        );
      }
    }
  }

  Future<void> save() async {
    final photoSavedWarning = tr(
      context,
      'الشاليه محفوظ؛ تعذر رفع الصورة. يمكنك إضافتها لاحقاً.',
    );
    if (!form.currentState!.validate()) return;
    if ((mode == 'booking' || mode == 'season') && !end.isAfter(start)) {
      setState(
        () => error = tr(
          context,
          'المغادرة أو نهاية الموسم يجب أن تكون بعد البداية',
        ),
      );
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    String savedMessage = tr(context, 'تم الحفظ بنجاح');
    try {
      if (mode == 'property') {
        final body = <String, dynamic>{
          'name': name.text.trim(),
          'location': location.text.trim(),
          'weekday_baisa': parseBaisa(weekday.text),
          'weekend_baisa': parseBaisa(weekend.text),
        };
        if (widget.property != null) {
          body['photo_data'] = photo;
          await data.mutate(
            '/properties/${widget.property!.id}',
            method: 'PATCH',
            body: body,
          );
        } else {
          final p = await data.api.request(
            '/properties',
            method: 'POST',
            body: body,
          );
          if (photo != null) {
            try {
              await data.api.request(
                '/properties/${p['id']}',
                method: 'PATCH',
                body: {'photo_data': photo},
              );
            } catch (_) {
              savedMessage = photoSavedWarning;
            }
          }
          await data.refresh();
        }
      }
      if (mode == 'booking') {
        await data.mutate(
          widget.booking == null
              ? '/bookings'
              : '/bookings/${widget.booking!.id}',
          method: widget.booking == null ? 'POST' : 'PATCH',
          body: {
            'property_id': propertyId,
            'guest': name.text.trim(),
            'phone': phone.text.trim(),
            'start': dayKey(start),
            'end': dayKey(end),
            'amount_baisa': maintenance ? 0 : parseBaisa(amount.text),
            'kind': maintenance ? 'maintenance' : 'booking',
            'notes': notes.text.trim(),
          },
        );
      }
      if (mode == 'expense') {
        await data.mutate(
          widget.expense == null
              ? '/expenses'
              : '/expenses/${widget.expense!.id}',
          method: widget.expense == null ? 'POST' : 'PATCH',
          body: {
            'property_id': propertyId,
            'name': name.text.trim(),
            'category': category,
            'amount_baisa': parseBaisa(amount.text),
            'date': dayKey(start),
          },
        );
      }
      if (mode == 'season') {
        await data.mutate(
          '/price-rules',
          body: {
            'property_id': propertyId,
            'name': name.text.trim(),
            'start': dayKey(start),
            'end': dayKey(end),
            'nightly_baisa': parseBaisa(amount.text),
          },
        );
      }
      if (mounted) {
        Navigator.pop(context);
        success(context, savedMessage);
      }
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _expenseChoice({required bool property}) async {
    final c = context;
    final options = property
        ? {for (final p in data.properties) p.id: p.name}
        : {for (final value in expenseCategories) value: tr(c, value)};
    final chosen = await showCupertinoModalPopup<String>(
      context: c,
      builder: (sheet) => CupertinoActionSheet(
        title: AppText(property ? 'الشاليه' : 'نوع المصروف'),
        actions: options.entries
            .map(
              (entry) => CupertinoActionSheetAction(
                onPressed: () => Navigator.pop(sheet, entry.key),
                child: AppText(entry.value, translate: false),
              ),
            )
            .toList(),
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(sheet),
          child: const AppText('رجوع'),
        ),
      ),
    );
    if (chosen != null && mounted) {
      setState(() {
        if (property) {
          propertyId = chosen;
        } else {
          category = chosen;
        }
      });
      if (mode == 'booking' && !maintenance) loadQuote();
    }
  }

  Widget _expenseRow(
    BuildContext c, {
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback? onTap,
  }) => PressInkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 19, color: c.palette.green),
          const SizedBox(width: 10),
          AppText(label, style: TextStyle(fontSize: 14, color: c.palette.ink)),
          const SizedBox(width: 16),
          Expanded(
            child: AppText(
              value,
              translate: false,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: c.palette.muted),
            ),
          ),
          const SizedBox(width: 8),
          Icon(nextIcon(c), size: 13, color: c.palette.muted),
        ],
      ),
    ),
  );

  Widget _expenseForm(BuildContext c) {
    final propertyName = data.propertyName(propertyId);
    final plain = InputDecoration(
      filled: false,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      contentPadding: EdgeInsets.zero,
      counterText: '',
    );
    return Material(
      color: c.palette.canvas,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
        child: SingleChildScrollView(
          child: SafeArea(
            top: false,
            child: Form(
              key: form,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        AppIconButton(
                          onPressed: busy ? null : () => Navigator.pop(c),
                          tooltip: 'إغلاق',
                          icon: const Icon(CupertinoIcons.xmark, size: 17),
                        ),
                        Expanded(
                          child: AppText(
                            widget.expense == null
                                ? 'إضافة مصروف'
                                : 'تعديل المصروف',
                            textAlign: TextAlign.center,
                            style: Theme.of(c).textTheme.titleMedium,
                          ),
                        ),
                        TextButton(
                          onPressed: busy ? null : save,
                          child: busy
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: AdaptiveProgress(),
                                )
                              : const AppText('حفظ'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Surface(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        textDirection: TextDirection.ltr,
                        children: [
                          OmaniRialSymbol(size: 20, color: c.palette.muted),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppText(
                                  'المبلغ',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: c.palette.muted,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Semantics(
                                  label: tr(c, 'المبلغ (ر.ع)'),
                                  child: TextFormField(
                                    key: const ValueKey('expense-amount'),
                                    controller: amount,
                                    enabled: !busy,
                                    textDirection: TextDirection.ltr,
                                    style: TextStyle(
                                      fontSize: 28,
                                      height: 1.2,
                                      fontWeight: FontWeight.w500,
                                      color: c.palette.ink,
                                    ),
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    textInputAction: TextInputAction.next,
                                    maxLength: 14,
                                    decoration: plain.copyWith(
                                      hintText: '0.000',
                                      hintStyle: TextStyle(
                                        color: c.palette.muted.withValues(
                                          alpha: .55,
                                        ),
                                        fontSize: 28,
                                      ),
                                    ),
                                    validator: (value) =>
                                        parseBaisa(value ?? '') == null
                                        ? tr(
                                            c,
                                            'اكتب مبلغاً صحيحاً، حتى ٣ خانات عشرية',
                                          )
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Surface(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            CupertinoIcons.doc_text,
                            size: 19,
                            color: c.palette.muted,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              key: const ValueKey('expense-description'),
                              controller: name,
                              enabled: !busy,
                              maxLength: 100,
                              textInputAction: TextInputAction.done,
                              decoration: plain.copyWith(
                                labelText: tr(c, 'وصف المصروف'),
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.never,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                              style: TextStyle(
                                fontSize: 14,
                                color: c.palette.ink,
                              ),
                              validator: (value) => (value ?? '').trim().isEmpty
                                  ? tr(c, 'هذا الحقل مطلوب')
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Surface(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          _expenseRow(
                            c,
                            icon: CupertinoIcons.house,
                            label: 'الشاليه',
                            value: propertyName,
                            onTap: busy
                                ? null
                                : () => _expenseChoice(property: true),
                          ),
                          const Padding(
                            padding: EdgeInsetsDirectional.only(start: 43),
                            child: Divider(),
                          ),
                          _expenseRow(
                            c,
                            icon: CupertinoIcons.square_grid_2x2,
                            label: 'نوع المصروف',
                            value: tr(c, category),
                            onTap: busy
                                ? null
                                : () => _expenseChoice(property: false),
                          ),
                          const Padding(
                            padding: EdgeInsetsDirectional.only(start: 43),
                            child: Divider(),
                          ),
                          _expenseRow(
                            c,
                            icon: CupertinoIcons.calendar,
                            label: 'التاريخ',
                            value: uiDate(c, dayKey(start)),
                            onTap: busy ? null : () => pickDate(false),
                          ),
                        ],
                      ),
                    ),
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Semantics(
                          liveRegion: true,
                          child: AppText(
                            error!,
                            style: TextStyle(
                              color: c.palette.danger,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _formGroup(List<Widget> children) => Surface(
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: Divider(),
            ),
          children[i],
        ],
      ],
    ),
  );

  Widget _groupedForm(BuildContext c, String title) {
    final nameLabel = mode == 'property'
        ? 'اسم الشاليه أو المزرعة'
        : mode == 'booking'
        ? (maintenance ? 'سبب الحجب' : 'اسم الضيف')
        : 'اسم الموسم';
    return Material(
      color: c.palette.canvas,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
        child: SafeArea(
          top: false,
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      AppIconButton(
                        onPressed: busy ? null : () => Navigator.pop(c),
                        tooltip: 'إغلاق',
                        icon: const Icon(CupertinoIcons.xmark, size: 17),
                      ),
                      Expanded(
                        child: AppText(
                          title,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: Theme.of(c).textTheme.titleMedium,
                        ),
                      ),
                      TextButton(
                        onPressed: busy || quoting ? null : save,
                        child: busy
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: AdaptiveProgress(),
                              )
                            : const AppText('حفظ'),
                      ),
                    ],
                  ),
                ),
                if (quoting) const LinearProgressIndicator(minHeight: 2),
                Flexible(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (mode != 'property') ...[
                            _formGroup([
                              _expenseRow(
                                c,
                                icon: CupertinoIcons.house,
                                label: 'الشاليه',
                                value: data.propertyName(propertyId),
                                onTap: busy
                                    ? null
                                    : () => _expenseChoice(property: true),
                              ),
                              if (mode == 'booking' && widget.booking == null)
                                SwitchListTile.adaptive(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  dense: true,
                                  title: const AppText(
                                    'حجب فترة للصيانة',
                                    style: TextStyle(fontSize: 14),
                                  ),
                                  value: maintenance,
                                  onChanged: busy
                                      ? null
                                      : (value) {
                                          setState(() => maintenance = value);
                                          if (!value) loadQuote();
                                        },
                                ),
                            ]),
                            const SizedBox(height: 16),
                          ],
                          _formGroup([
                            input(tr(c, nameLabel), name),
                            if (mode == 'property')
                              input(tr(c, 'الولاية أو الموقع'), location),
                            if (mode == 'booking' && !maintenance)
                              input(
                                tr(c, 'رقم الهاتف (اختياري)'),
                                phone,
                                required: false,
                                keyboard: TextInputType.phone,
                              ),
                          ]),
                          const SizedBox(height: 16),
                          if (mode == 'property') ...[
                            _formGroup([
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: input(
                                      tr(c, 'سعر الليلة (ر.ع)'),
                                      weekday,
                                      currency: true,
                                    ),
                                  ),
                                  Expanded(
                                    child: input(
                                      tr(c, 'الجمعة والسبت (ر.ع)'),
                                      weekend,
                                      currency: true,
                                    ),
                                  ),
                                ],
                              ),
                            ]),
                            const SizedBox(height: 16),
                            _formGroup([
                              if (photo != null)
                                Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.memory(
                                      base64Decode(photo!),
                                      height: 118,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) =>
                                          const SizedBox.shrink(),
                                    ),
                                  ),
                                ),
                              _expenseRow(
                                c,
                                icon: CupertinoIcons.photo,
                                label: photo == null
                                    ? 'إضافة صورة للشاليه'
                                    : 'تغيير الصورة',
                                value: '',
                                onTap: busy ? null : pickPhoto,
                              ),
                            ]),
                          ] else ...[
                            _formGroup([
                              _expenseRow(
                                c,
                                icon: CupertinoIcons.calendar,
                                label: mode == 'season'
                                    ? 'بداية الموسم'
                                    : 'الوصول',
                                value: uiDate(c, dayKey(start)),
                                onTap: busy ? null : () => pickDate(false),
                              ),
                              _expenseRow(
                                c,
                                icon: CupertinoIcons.calendar,
                                label: mode == 'season'
                                    ? 'نهاية الموسم'
                                    : 'المغادرة',
                                value: uiDate(c, dayKey(end)),
                                onTap: busy ? null : () => pickDate(true),
                              ),
                            ]),
                            const SizedBox(height: 16),
                            if (!maintenance)
                              _formGroup([
                                input(
                                  tr(
                                    c,
                                    mode == 'season'
                                        ? 'سعر الليلة (ر.ع)'
                                        : 'قيمة الحجز كاملة (ر.ع)',
                                  ),
                                  amount,
                                  currency: true,
                                ),
                              ]),
                            if (!maintenance) const SizedBox(height: 12),
                            if (mode == 'booking' && !maintenance)
                              AppText(
                                'السعر مقترح حسب الليالي؛ يمكنك تعديله قبل الحفظ.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: c.palette.muted,
                                ),
                              ),
                            if (mode == 'season')
                              AppText(
                                'تاريخ النهاية غير مشمول. السعر الخاص يطبّق على الحجوزات الجديدة فقط.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: c.palette.muted,
                                ),
                              ),
                            if (mode == 'booking') ...[
                              const SizedBox(height: 16),
                              _formGroup([
                                input(
                                  tr(c, 'ملاحظات (اختياري)'),
                                  notes,
                                  required: false,
                                  lines: 2,
                                ),
                              ]),
                            ],
                          ],
                          if (error != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Semantics(
                                liveRegion: true,
                                child: AppText(
                                  error!,
                                  style: TextStyle(
                                    color: c.palette.danger,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (mode == 'expense') return _expenseForm(context);
    final title = switch (mode) {
      'property' =>
        widget.property == null ? 'إضافة شاليه' : 'تعديل الشاليه والأسعار',
      'booking' => widget.booking == null ? 'إضافة حجز' : 'تعديل الحجز',
      _ => 'أسعار موسم خاص',
    };
    return _groupedForm(context, tr(context, title));
  }
}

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
    success(context, 'أضف شاليهك أولاً');
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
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
    end = b != null
        ? DateTime.parse(b.end)
        : start.add(const Duration(days: 1));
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
    final chosen = await showDatePicker(
      context: context,
      initialDate: checkout ? end : start,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100, 12, 31),
      locale: const Locale('ar'),
    );
    if (chosen == null || !mounted) return;
    setState(() {
      if (checkout) {
        end = chosen;
      } else {
        start = chosen;
        if (!end.isAfter(start)) end = start.add(const Duration(days: 1));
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
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      controller: controller,
      enabled: !busy,
      maxLines: lines,
      keyboardType: currency
          ? const TextInputType.numberWithOptions(decimal: true)
          : keyboard,
      textInputAction: lines == 1
          ? TextInputAction.next
          : TextInputAction.newline,
      maxLength: currency
          ? 14
          : lines > 1
          ? 1000
          : 100,
      decoration: InputDecoration(labelText: label, counterText: ''),
      validator: (v) {
        if (required && (v ?? '').trim().isEmpty) return 'هذا الحقل مطلوب';
        if (currency && parseBaisa(v ?? '') == null) {
          return 'اكتب مبلغاً صحيحاً، حتى ٣ خانات عشرية';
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
          icon: const Icon(CupertinoIcons.calendar, size: 17),
          label: Text(
            '${mode == 'expense' ? 'التاريخ' : 'الوصول'}\n${displayDate(dayKey(start))}',
            style: const TextStyle(fontSize: 12),
          ),
        ),
      ),
      if (mode != 'expense') ...[
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: busy ? null : () => pickDate(true),
            icon: const Icon(CupertinoIcons.calendar, size: 17),
            label: Text(
              'المغادرة\n${displayDate(dayKey(end))}',
              style: const TextStyle(fontSize: 12),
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
        setState(() => error = 'اختر صورة أقل من ٢ ميجابايت');
        return;
      }
      setState(() => photo = base64Encode(bytes));
    } catch (_) {
      if (mounted) setState(() => error = 'تعذر فتح الصور. تحقق من إذن الوصول');
    }
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    if ((mode == 'booking' || mode == 'season') && !end.isAfter(start)) {
      setState(
        () => error = 'المغادرة أو نهاية الموسم يجب أن تكون بعد البداية',
      );
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    String savedMessage = 'تم الحفظ بنجاح';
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
              savedMessage =
                  'الشاليه محفوظ؛ تعذر رفع الصورة. يمكنك إضافتها لاحقاً.';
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

  @override
  Widget build(BuildContext context) {
    final title = switch (mode) {
      'property' =>
        widget.property == null ? 'إضافة شاليه' : 'تعديل الشاليه والأسعار',
      'booking' => widget.booking == null ? 'إضافة حجز' : 'تعديل الحجز',
      'expense' => widget.expense == null ? 'إضافة مصروف' : 'تعديل المصروف',
      _ => 'أسعار موسم خاص',
    };
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
        child: SafeArea(
          top: false,
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      onPressed: busy ? null : () => Navigator.pop(context),
                      tooltip: 'إغلاق',
                      icon: const Icon(CupertinoIcons.xmark, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (mode != 'property') ...[
                  DropdownButtonFormField<String>(
                    initialValue: propertyId,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'الشاليه'),
                    items: data.properties
                        .map(
                          (p) => DropdownMenuItem(
                            value: p.id,
                            child: Text(
                              p.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: busy
                        ? null
                        : (v) {
                            setState(() => propertyId = v!);
                            if (mode == 'booking' && !maintenance) loadQuote();
                          },
                  ),
                  const SizedBox(height: 16),
                ],
                if (mode == 'booking' && widget.booking == null) ...[
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'حجب فترة للصيانة',
                      style: TextStyle(fontSize: 14),
                    ),
                    value: maintenance,
                    onChanged: busy
                        ? null
                        : (v) {
                            setState(() => maintenance = v);
                            if (!v) loadQuote();
                          },
                  ),
                  const SizedBox(height: 10),
                ],
                input(
                  mode == 'property'
                      ? 'اسم الشاليه أو المزرعة'
                      : mode == 'booking'
                      ? (maintenance ? 'سبب الحجب' : 'اسم الضيف')
                      : mode == 'expense'
                      ? 'وصف المصروف'
                      : 'اسم الموسم',
                  name,
                ),
                if (mode == 'property') ...[
                  input('الولاية أو الموقع', location),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: input(
                          'سعر الليلة (ر.ع)',
                          weekday,
                          currency: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: input(
                          'الجمعة والسبت (ر.ع)',
                          weekend,
                          currency: true,
                        ),
                      ),
                    ],
                  ),
                  if (photo != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.memory(
                        base64Decode(photo!),
                        height: 130,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: busy ? null : pickPhoto,
                    icon: const Icon(CupertinoIcons.photo, size: 18),
                    label: Text(
                      photo == null ? 'إضافة صورة للشاليه' : 'تغيير الصورة',
                    ),
                  ),
                  const SizedBox(height: 15),
                ],
                if (mode == 'booking' && !maintenance)
                  input(
                    'رقم الهاتف (اختياري)',
                    phone,
                    required: false,
                    keyboard: TextInputType.phone,
                  ),
                if (mode == 'expense') ...[
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'نوع المصروف'),
                    items: expenseCategories
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: busy
                        ? null
                        : (v) => setState(() => category = v!),
                  ),
                  const SizedBox(height: 16),
                ],
                if (mode != 'property') ...[
                  dates(),
                  const SizedBox(height: 18),
                ],
                if (mode != 'property' && !maintenance)
                  input(
                    mode == 'season'
                        ? 'سعر الليلة (ر.ع)'
                        : mode == 'booking'
                        ? 'قيمة الحجز كاملة (ر.ع)'
                        : 'المبلغ (ر.ع)',
                    amount,
                    currency: true,
                  ),
                if (mode == 'season')
                  const Padding(
                    padding: EdgeInsets.only(bottom: 15),
                    child: Text(
                      'تاريخ النهاية غير مشمول. السعر الخاص يطبّق على الحجوزات الجديدة فقط.',
                      style: TextStyle(fontSize: 12, color: muted),
                    ),
                  ),
                if (mode == 'booking') ...[
                  if (quoting)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: LinearProgressIndicator(minHeight: 2),
                    ),
                  if (!maintenance)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 14),
                      child: Text(
                        'السعر مقترح حسب الليالي؛ يمكنك تعديله قبل الحفظ.',
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                    ),
                  input('ملاحظات (اختياري)', notes, required: false, lines: 2),
                ],
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Text(
                      error!,
                      style: const TextStyle(color: Color(0xffa44636)),
                      semanticsLabel: 'خطأ: $error',
                    ),
                  ),
                FilledButton.icon(
                  onPressed: busy || quoting ? null : save,
                  icon: busy
                      ? const SizedBox(
                          width: 17,
                          height: 17,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(CupertinoIcons.check_mark, size: 17),
                  label: Text(busy ? 'جاري الحفظ…' : 'حفظ'),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

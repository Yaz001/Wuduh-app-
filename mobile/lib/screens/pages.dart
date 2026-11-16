import 'dart:typed_data';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../controller.dart';
import '../models.dart';
import '../ui.dart';
import 'editors.dart';

class BookingTile extends StatelessWidget {
  final RawqController data;
  final Booking booking;
  const BookingTile(this.data, this.booking, {super.key});
  @override
  Widget build(BuildContext c) {
    final b = booking;
    final upcoming = b.start.compareTo(data.today) > 0;
    final finished = b.end.compareTo(data.today) <= 0;
    return PressInkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => bookingDetails(c, data, b),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Container(
              width: 45,
              padding: EdgeInsets.symmetric(vertical: 7),
              decoration: BoxDecoration(
                color: c.palette.softGreen,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  AppText(
                    '${DateTime.parse(b.start).day}',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.w500),
                  ),
                  AppText(
                    DateFormat(
                      'MMM',
                      language(c),
                    ).format(DateTime.parse(b.start)),
                    style: TextStyle(fontSize: 10, color: c.palette.muted),
                  ),
                ],
              ),
            ),
            SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    data.propertyName(b.propertyId),
                    translate: false,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  SizedBox(height: 3),
                  AppText(
                    b.guest,
                    translate: false,
                    style: TextStyle(fontSize: 12, color: c.palette.muted),
                  ),
                  AppText(
                    '${uiDate(c, b.start)} — ${uiDate(c, b.end)}',
                    style: TextStyle(fontSize: 10, color: c.palette.muted),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (!b.maintenance) MoneyText(b.amount, size: 16),
                SizedBox(height: 4),
                AppText(
                  !b.active
                      ? tr(c, 'ملغى')
                      : b.maintenance
                      ? tr(c, 'صيانة')
                      : finished
                      ? tr(c, 'إقامة منتهية')
                      : upcoming
                      ? tr(c, 'حجز قادم')
                      : tr(c, 'ضيف اليوم'),
                  style: TextStyle(
                    fontSize: 10,
                    color: !b.active ? c.palette.muted : c.palette.green,
                  ),
                ),
              ],
            ),
            SizedBox(width: 5),
            Icon(nextIcon(c), size: 13, color: c.palette.muted),
          ],
        ),
      ),
    );
  }
}

Future<void> bookingDetails(
  BuildContext context,
  RawqController data,
  Booking booking,
) async {
  await showRawqSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    sheetAnimationStyle: AnimationStyle(duration: motion(context, 220)),
    builder: (c) => SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(22, 0, 22, 24),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppText(
              booking.maintenance ? tr(c, 'فترة صيانة') : tr(c, 'تفاصيل الحجز'),
              style: Theme.of(c).textTheme.titleLarge,
            ),
            SizedBox(height: 8),
            AppText(
              data.propertyName(booking.propertyId),
              style: TextStyle(color: c.palette.muted),
            ),
            SizedBox(height: 20),
            Surface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    booking.guest,
                    translate: false,
                    style: Theme.of(c).textTheme.titleMedium,
                  ),
                  SizedBox(height: 14),
                  AppText('الوصول: ${uiDate(c, booking.start)}'),
                  AppText('المغادرة: ${uiDate(c, booking.end)}'),
                  if (booking.phone.isNotEmpty)
                    AppText('الهاتف: ${booking.phone}'),
                  if (!booking.maintenance) ...[
                    SizedBox(height: 12),
                    MoneyText(booking.amount),
                  ],
                  if (booking.notes.isNotEmpty) ...[
                    SizedBox(height: 12),
                    AppText(
                      booking.notes,
                      translate: false,
                      style: TextStyle(color: c.palette.muted),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: 20),
            if (booking.active) ...[
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(c);
                  editor(context, data, 'booking', booking: booking);
                },
                icon: Icon(CupertinoIcons.pencil, size: 17),
                label: AppText(tr(c, 'تعديل الحجز')),
              ),
              SizedBox(height: 8),
              TextButton(
                onPressed: () async {
                  final approved = await confirm(
                    c,
                    tr(c, 'إلغاء هذا الحجز؟'),
                    tr(
                      c,
                      'ستصبح الفترة متاحة مجدداً. يُحتفظ بالحجز الملغى في السجل.',
                    ),
                    action: tr(c, 'إلغاء الحجز'),
                  );
                  if (!approved || !c.mounted) return;
                  try {
                    await data.mutate(
                      '/bookings/${booking.id}',
                      method: 'PATCH',
                      body: {'status': 'cancelled'},
                    );
                    if (c.mounted) {
                      Navigator.pop(c);
                      if (context.mounted) {
                        success(
                          context,
                          tr(c, 'أُلغي الحجز وأصبحت الفترة متاحة'),
                        );
                      }
                    }
                  } catch (e) {
                    if (c.mounted) showError(c, e);
                  }
                },
                child: AppText(
                  tr(c, 'إلغاء الحجز'),
                  style: TextStyle(color: c.palette.danger),
                ),
              ),
            ] else
              AppText(
                tr(c, 'هذا الحجز ملغى'),
                style: TextStyle(color: c.palette.muted),
              ),
          ],
        ),
      ),
    ),
  );
}

class SummaryGrid extends StatelessWidget {
  final Report? report;
  final bool fitted;
  const SummaryGrid(this.report, {super.key, this.fitted = false});
  @override
  Widget build(BuildContext context) {
    final c = context;
    final r = report;
    final entries = [
      (
        tr(c, 'الإيراد المنفّذ'),
        r?.value('revenue_baisa') ?? 0,
        tr(c, 'حسب شهر المغادرة'),
        CupertinoIcons.creditcard,
        false,
      ),
      (
        tr(c, 'حجوزات الشهر'),
        r?.value('bookings') ?? 0,
        'قادم: ${money(r?.value('expected_baisa') ?? 0)} ر.ع',
        CupertinoIcons.calendar,
        false,
      ),
      (
        tr(c, 'المصاريف'),
        r?.value('expenses_baisa') ?? 0,
        tr(c, 'المصاريف المسجّلة'),
        CupertinoIcons.chart_bar,
        false,
      ),
      (
        tr(c, 'الفائض التشغيلي'),
        r?.value('profit_baisa') ?? 0,
        tr(c, 'الإيراد − المصاريف'),
        CupertinoIcons.leaf_arrow_circlepath,
        true,
      ),
    ];
    if (fitted) {
      Widget tile(int i) {
        final e = entries[i];
        return LayoutBuilder(
          builder: (c, bounds) {
            final tight = bounds.maxHeight < 140;
            return Container(
              padding: EdgeInsets.all(tight ? 9 : 14),
              decoration: BoxDecoration(
                color: e.$5 ? c.palette.softGreen : c.palette.surface,
                border: Border.all(color: c.palette.line),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AppText(
                          e.$1,
                          maxLines: tight ? 1 : 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: c.palette.muted,
                          ),
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(e.$4, size: 17, color: c.palette.green),
                    ],
                  ),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: e.$1 == tr(c, 'حجوزات الشهر')
                            ? AppText(
                                '${e.$2}',
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w500,
                                ),
                              )
                            : MoneyText(e.$2, size: 25),
                      ),
                    ),
                  ),
                  AppText(
                    e.$3,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10, color: c.palette.muted),
                  ),
                ],
              ),
            );
          },
        );
      }

      return Column(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tile(0)),
                SizedBox(width: 12),
                Expanded(child: tile(1)),
              ],
            ),
          ),
          SizedBox(height: 12),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tile(2)),
                SizedBox(width: 12),
                Expanded(child: tile(3)),
              ],
            ),
          ),
        ],
      );
    }
    return LayoutBuilder(
      builder: (c, constraints) {
        final width = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: entries
              .map(
                (e) => Container(
                  width: width,
                  padding: EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: e.$5 ? c.palette.softGreen : c.palette.surface,
                    border: Border.all(color: c.palette.line),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: AppText(
                              e.$1,
                              style: TextStyle(
                                fontSize: 11,
                                color: c.palette.muted,
                              ),
                            ),
                          ),
                          Icon(e.$4, size: 17, color: c.palette.green),
                        ],
                      ),
                      SizedBox(height: 10),
                      if (e.$1 == tr(c, 'حجوزات الشهر'))
                        AppText(
                          '${e.$2}',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w500,
                          ),
                        )
                      else
                        MoneyText(e.$2, size: 25),
                      SizedBox(height: 4),
                      AppText(
                        e.$3,
                        style: TextStyle(fontSize: 10, color: c.palette.muted),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class HomePage extends StatelessWidget {
  final RawqController data;
  final VoidCallback showBookings, showProperties;
  const HomePage(
    this.data, {
    super.key,
    required this.showBookings,
    required this.showProperties,
  });
  @override
  Widget build(BuildContext c) {
    final upcoming =
        data.bookings
            .where(
              (b) =>
                  b.active && !b.maintenance && b.end.compareTo(data.today) > 0,
            )
            .toList()
          ..sort((a, b) => a.start.compareTo(b.start));
    final arrivals = upcoming.where((b) => b.start == data.today).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(
          tr(c, 'صباح الراحة'),
          tr(c, 'كل تفاصيل شاليهاتك، بكل هدوء.'),
          action: tr(c, 'إضافة حجز'),
          onAction: () => editor(c, data, 'booking'),
        ),
        if (data.properties.isEmpty)
          Surface(
            child: EmptyState(
              icon: CupertinoIcons.house,
              title: tr(c, 'نبدأ بشاليهك الأول؟'),
              description: tr(c, 'أضف اسمه وأسعاره، ثم سجّل أول حجز.'),
              action: tr(c, 'إضافة شاليه'),
              onAction: () => editor(c, data, 'property'),
            ),
          )
        else ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/chalet.jpg',
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.centerStart,
                        end: AlignmentDirectional.centerEnd,
                        colors: [
                          const Color(0xff173f30).withValues(alpha: .96),
                          const Color(0xff173f30).withValues(alpha: .76),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        arrivals > 0
                            ? 'عندك $arrivals وصول اليوم'
                            : tr(c, 'يومك مرتب.'),
                        style: TextStyle(
                          fontSize: 22,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 5),
                      AppText(
                        'حجوزاتك القادمة: ${upcoming.length}',
                        style: TextStyle(
                          color: Color(0xffe0e9dc),
                          fontSize: 12,
                        ),
                      ),
                      SizedBox(height: 12),
                      FilledButton(
                        onPressed: showBookings,
                        style: FilledButton.styleFrom(
                          backgroundColor: Color(0xfff5f5e9),
                          foregroundColor: const Color(0xff18392e),
                          minimumSize: Size(0, 36),
                        ),
                        child: AppText(tr(c, 'شاهد جدول الحجوزات')),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 18),
          if (data.report?.month == monthKey(DateTime.parse(data.today)))
            SummaryGrid(data.report),
          SizedBox(height: 22),
          Surface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: AppText(
                        tr(c, 'الحجوزات القادمة'),
                        style: Theme.of(c).textTheme.titleLarge,
                      ),
                    ),
                    TextButton(
                      onPressed: showBookings,
                      child: AppText(tr(c, 'الكل')),
                    ),
                  ],
                ),
                if (upcoming.isEmpty)
                  EmptyState(
                    title: tr(c, 'ما عندك حجوزات قادمة'),
                    description: tr(
                      c,
                      'أضف الحجز عندما يصلك عبر اتصال أو واتساب.',
                    ),
                  )
                else
                  ...upcoming.take(4).map((b) => BookingTile(data, b)),
              ],
            ),
          ),
          SizedBox(height: 18),
          Surface(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: AppText(
                        tr(c, 'شاليهاتك'),
                        style: Theme.of(c).textTheme.titleLarge,
                      ),
                    ),
                    TextButton(
                      onPressed: showProperties,
                      child: AppText(tr(c, 'إدارة')),
                    ),
                  ],
                ),
                ...data.properties
                    .take(3)
                    .map(
                      (p) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: 58,
                            height: 56,
                            child: PropertyPhoto(p, height: 56),
                          ),
                        ),
                        title: AppText(
                          p.name,
                          translate: false,
                          style: TextStyle(fontSize: 14),
                        ),
                        subtitle: AppText(
                          language(c) == 'en'
                              ? '${p.location} · from ${money(p.weekday)} OMR'
                              : '${p.location} · من ${money(p.weekday)} ر.ع',
                          style: TextStyle(fontSize: 11),
                        ),
                        trailing: Icon(CupertinoIcons.chevron_back, size: 14),
                        onTap: () => editor(c, data, 'property', property: p),
                      ),
                    ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class CalendarPage extends StatefulWidget {
  final RawqController data;
  const CalendarPage(this.data, {super.key});
  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late DateTime month;
  String filter = 'all';
  String query = '';
  RawqController get data => widget.data;
  @override
  void initState() {
    super.initState();
    final n = muscatToday();
    month = DateTime(n.year, n.month, 1);
  }

  void changeMonth(int delta) =>
      setState(() => month = DateTime(month.year, month.month + delta, 1));
  void dayDetails(DateTime date) {
    final key = dayKey(date),
        bs = data.bookings
            .where(
              (b) =>
                  b.covers(key) && (filter == 'all' || b.propertyId == filter),
            )
            .toList();
    showRawqSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (c) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppText(uiDate(c, key), style: Theme.of(c).textTheme.titleLarge),
              SizedBox(height: 12),
              if (bs.isEmpty)
                Padding(
                  padding: EdgeInsets.all(20),
                  child: AppText(tr(c, 'هذا اليوم متاح.')),
                )
              else
                ...bs.map((b) => BookingTile(data, b)),
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(c);
                  editor(
                    context,
                    data,
                    'booking',
                    initialDate: date,
                    property: data.properties
                        .where((p) => p.id == filter)
                        .firstOrNull,
                  );
                },
                icon: Icon(CupertinoIcons.add, size: 17),
                label: AppText(tr(c, 'إضافة حجز لهذا اليوم')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext c) {
    if (filter != 'all' && !data.properties.any((p) => p.id == filter)) {
      filter = 'all';
    }
    final count = DateTime(month.year, month.month + 1, 0).day,
        offset = month.weekday % 7 == 6 ? 0 : (month.weekday + 1) % 7;
    final visible = data.bookings
        .where(
          (b) =>
              b.active &&
              (filter == 'all' || b.propertyId == filter) &&
              b.start.substring(0, 7) == monthKey(month) &&
              (query.isEmpty ||
                  '${b.guest} ${b.phone} ${data.propertyName(b.propertyId)}'
                      .toLowerCase()
                      .contains(query.toLowerCase())),
        )
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(
          tr(c, 'الحجوزات'),
          tr(c, 'المتاح والمحجوز، بنظرة واحدة.'),
          action: tr(c, 'إضافة حجز'),
          onAction: () => editor(c, data, 'booking'),
        ),
        Surface(
          padding: EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  AppIconButton(
                    onPressed: () => changeMonth(-1),
                    tooltip: tr(c, 'الشهر السابق'),
                    icon: Icon(previousIcon(c), size: 17),
                  ),
                  Expanded(
                    child: AppText(
                      DateFormat('MMMM yyyy', language(c)).format(month),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  AppIconButton(
                    onPressed: () => changeMonth(1),
                    tooltip: tr(c, 'الشهر التالي'),
                    icon: Icon(nextIcon(c), size: 17),
                  ),
                ],
              ),
              SizedBox(height: 7),
              AppSelect<String>(
                initialValue: filter,
                isExpanded: true,
                decoration: InputDecoration(labelText: tr(c, 'عرض الشاليه')),
                items: [
                  DropdownMenuItem(
                    value: 'all',
                    child: AppText(tr(c, 'كل الشاليهات')),
                  ),
                  ...data.properties.map(
                    (p) => DropdownMenuItem(
                      value: p.id,
                      child: AppText(p.name, translate: false),
                    ),
                  ),
                ],
                onChanged: (v) => setState(() => filter = v!),
              ),
              SizedBox(height: 20),
              Row(
                children:
                    [
                          tr(c, 'س'),
                          tr(c, 'أ'),
                          tr(c, 'إ'),
                          tr(c, 'ث'),
                          tr(c, 'أ'),
                          tr(c, 'خ'),
                          tr(c, 'ج'),
                        ]
                        .map(
                          (d) => Expanded(
                            child: AppText(
                              d,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                color: c.palette.muted,
                              ),
                            ),
                          ),
                        )
                        .toList(),
              ),
              SizedBox(height: 8),
              AnimatedSwitcher(
                duration: motion(c),
                child: GridView.builder(
                  key: ValueKey('${monthKey(month)}-$filter'),
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    crossAxisSpacing: 4,
                    mainAxisSpacing: 5,
                    childAspectRatio: .76,
                  ),
                  itemCount: offset + count,
                  itemBuilder: (c, index) {
                    if (index < offset) return SizedBox.shrink();
                    final day = index - offset + 1,
                        date = DateTime(month.year, month.month, day),
                        key = dayKey(date),
                        bs = data.bookings
                            .where(
                              (b) =>
                                  b.covers(key) &&
                                  (filter == 'all' || b.propertyId == filter),
                            )
                            .toList(),
                        isToday = key == data.today;
                    return Semantics(
                      label: '${uiDate(c, key)}، ${bs.length} حجوزات',
                      button: true,
                      child: PressInkWell(
                        onTap: () => dayDetails(date),
                        borderRadius: BorderRadius.circular(9),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isToday
                                ? c.palette.softGreen
                                : c.palette.canvas,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: isToday ? c.palette.green : c.palette.line,
                              width: isToday ? 1.5 : 1,
                            ),
                          ),
                          padding: EdgeInsets.all(3),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AppText(
                                '$day',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isToday
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                ),
                              ),
                              if (bs.isNotEmpty) ...[
                                SizedBox(height: 4),
                                Container(
                                  width: 20,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: bs.every((b) => b.maintenance)
                                        ? Color(0xffb99862)
                                        : c.palette.green.withValues(alpha: .5),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 12),
              AppText(
                tr(c, 'اضغط على يوم لعرض حجوزاته أو إضافة حجز.'),
                style: TextStyle(fontSize: 11, color: c.palette.muted),
              ),
            ],
          ),
        ),
        SizedBox(height: 20),
        CupertinoSearchTextField(
          placeholder: tr(c, 'بحث في الحجوزات'),
          placeholderStyle: TextStyle(
            fontFamily: language(c) == 'ar'
                ? 'RawqArabic'
                : 'CupertinoSystemText',
            fontFamilyFallback: const ['RawqArabic', 'Roboto'],
            color: c.palette.muted,
            fontSize: 14,
          ),
          backgroundColor: c.palette.surface,
          borderRadius: BorderRadius.circular(14),
          padding: const EdgeInsets.all(14),
          style: TextStyle(color: c.palette.ink, fontSize: 14),
          onChanged: (value) => setState(() => query = value.trim()),
        ),
        const SizedBox(height: 14),
        Surface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppText(
                'حجوزات ${DateFormat('MMMM', language(c)).format(month)}',
                style: Theme.of(c).textTheme.titleLarge,
              ),
              if (visible.isEmpty)
                EmptyState(
                  title: tr(c, 'لا توجد حجوزات لهذا الشهر'),
                  description: tr(c, 'تنقّل بين الأشهر أو أضف حجزاً جديداً.'),
                )
              else
                ...visible.map((b) => BookingTile(data, b)),
            ],
          ),
        ),
      ],
    );
  }
}

class PropertiesPage extends StatefulWidget {
  final RawqController data;
  const PropertiesPage(this.data, {super.key});
  @override
  State<PropertiesPage> createState() => _PropertiesPageState();
}

class _PropertiesPageState extends State<PropertiesPage> {
  int index = 0;
  Widget _menu(
    BuildContext c,
    RawqController data,
    Property p,
  ) => AppMenu<String>(
    tooltip: tr(c, 'خيارات الشاليه'),
    onSelected: (v) async {
      if (v == 'season') {
        editor(c, data, 'season', property: p);
      } else if (v == 'rules') {
        showRules(c, data, p);
      } else {
        if (await confirm(
              c,
              tr(c, 'حذف الشاليه؟'),
              tr(c, 'يمكن حذف شاليه بلا حجوزات أو مصاريف فقط.'),
              action: tr(c, 'حذف'),
            ) &&
            c.mounted) {
          try {
            await data.mutate('/properties/${p.id}', method: 'DELETE');
            if (c.mounted) {
              success(c, tr(c, 'تم حذف الشاليه'));
            }
          } catch (e) {
            if (c.mounted) showError(c, e);
          }
        }
      }
    },
    itemBuilder: (_) => [
      PopupMenuItem(value: 'season', child: AppText(tr(c, 'إضافة سعر موسمي'))),
      PopupMenuItem(value: 'rules', child: AppText(tr(c, 'المواسم المسجّلة'))),
      PopupMenuItem(value: 'delete', child: AppText(tr(c, 'حذف الشاليه'))),
    ],
  );
  Widget _compactCard(BuildContext c, RawqController data, Property p) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  p.name,
                  translate: false,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(c).textTheme.titleMedium,
                ),
              ),
              AppIconButton(
                tooltip: 'تعديل الشاليه والأسعار',
                onPressed: () => editor(c, data, 'property', property: p),
                icon: const Icon(CupertinoIcons.pencil, size: 18),
              ),
              _menu(c, data, p),
            ],
          ),
          AppText(
            p.location,
            translate: false,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: c.palette.muted),
          ),
          Expanded(
            child: Row(
              children: [
                for (final rate in [
                  ('أيام الأسبوع', p.weekday),
                  ('الجمعة والسبت', p.weekend),
                ])
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppText(
                            rate.$1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              color: c.palette.muted,
                            ),
                          ),
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: MoneyText(rate.$2, size: 20),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          FilledButton.icon(
            onPressed: () => editor(c, data, 'booking', property: p),
            icon: const Icon(CupertinoIcons.add, size: 16),
            label: const AppText('إضافة حجز'),
          ),
        ],
      );
  @override
  Widget build(BuildContext c) {
    final data = widget.data;
    final count = data.properties.length;
    if (index >= count) index = count == 0 ? 0 : count - 1;
    final p = count == 0 ? null : data.properties[index];
    return LayoutBuilder(
      builder: (c, bounds) {
        final compact = bounds.maxHeight < 440;
        final showPhoto =
            bounds.maxHeight > 510 && MediaQuery.textScalerOf(c).scale(1) < 1.5;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: AppText(
                    tr(c, 'شاليهاتي'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(c).textTheme.headlineMedium,
                  ),
                ),
                AppIconButton(
                  onPressed: data.loading ? null : data.refresh,
                  tooltip: tr(c, 'تحديث'),
                  icon: Icon(CupertinoIcons.refresh, size: 20),
                ),
                TextButton.icon(
                  onPressed: () => editor(c, data, 'property'),
                  icon: Icon(CupertinoIcons.add, size: 17),
                  label: AppText(tr(c, 'إضافة')),
                ),
              ],
            ),
            SizedBox(height: 8),
            if (p == null)
              Expanded(
                child: Center(
                  child: EmptyState(
                    icon: CupertinoIcons.house,
                    title: tr(c, 'أضف أول شاليه'),
                    description: tr(c, 'ابدأ من زر إضافة شاليه بالأعلى.'),
                  ),
                ),
              )
            else ...[
              Expanded(
                child: Surface(
                  padding: EdgeInsets.all(compact ? 8 : 16),
                  child: compact
                      ? _compactCard(c, data, p)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (showPhoto)
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: PropertyPhoto(
                                    p,
                                    height: double.infinity,
                                  ),
                                ),
                              ),
                            if (showPhoto) SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: AppText(
                                    p.name,
                                    translate: false,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(c).textTheme.titleLarge,
                                  ),
                                ),
                                _menu(c, data, p),
                              ],
                            ),
                            AppText(
                              p.location,
                              translate: false,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: c.palette.muted),
                            ),
                            SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _PropertyPrice(
                                    tr(c, 'أيام الأسبوع'),
                                    p.weekday,
                                  ),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: _PropertyPrice(
                                    tr(c, 'الجمعة والسبت'),
                                    p.weekend,
                                  ),
                                ),
                              ],
                            ),
                            if (!showPhoto) Spacer(),
                            SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: () =>
                                  editor(c, data, 'property', property: p),
                              icon: Icon(CupertinoIcons.pencil, size: 16),
                              label: AppText(
                                tr(c, 'تعديل وأسعار'),
                                style: TextStyle(fontSize: 13),
                              ),
                            ),
                            SizedBox(height: 6),
                            FilledButton.icon(
                              onPressed: () =>
                                  editor(c, data, 'booking', property: p),
                              icon: Icon(CupertinoIcons.add, size: 17),
                              label: AppText(tr(c, 'إضافة حجز')),
                            ),
                          ],
                        ),
                ),
              ),
              _PageStepper(
                index: index,
                count: count,
                label: tr(c, 'شاليه'),
                onChanged: (v) => setState(() => index = v),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _PropertyPrice extends StatelessWidget {
  final String label;
  final int amount;
  const _PropertyPrice(this.label, this.amount);
  @override
  Widget build(BuildContext c) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AppText(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 12, color: c.palette.muted),
      ),
      SizedBox(height: 4),
      MoneyText(amount, size: 21),
    ],
  );
}

class _PageStepper extends StatelessWidget {
  final int index, count;
  final String label;
  final ValueChanged<int> onChanged;
  const _PageStepper({
    required this.index,
    required this.count,
    required this.label,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext c) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      AppIconButton(
        tooltip: '$label السابق',
        onPressed: index > 0 ? () => onChanged(index - 1) : null,
        icon: Icon(previousIcon(c), size: 18),
      ),
      Expanded(
        child: AppText(
          language(c) == 'en'
              ? 'Property ${index + 1} of $count'
              : '$label ${index + 1} من $count',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: c.palette.muted),
        ),
      ),
      AppIconButton(
        tooltip: '$label التالي',
        onPressed: index + 1 < count ? () => onChanged(index + 1) : null,
        icon: Icon(nextIcon(c), size: 18),
      ),
    ],
  );
}

void showRules(BuildContext context, RawqController data, Property property) {
  showRawqSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (c) => AnimatedBuilder(
      animation: data,
      builder: (c, _) {
        final rules = data.priceRules
            .where((r) => r.propertyId == property.id)
            .toList();
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 25),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppText(
                  'المواسم · ${property.name}',
                  style: Theme.of(c).textTheme.titleLarge,
                ),
                SizedBox(height: 16),
                if (rules.isEmpty)
                  AppText(
                    tr(c, 'لا توجد أسعار موسمية مسجّلة.'),
                    style: TextStyle(color: c.palette.muted),
                  ),
                ...rules.map(
                  (r) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: AppText(r.name, translate: false),
                    subtitle: AppText(
                      '${uiDate(c, r.start)} — ${uiDate(c, r.end)}\n${money(r.amount)} ر.ع / ليلة',
                    ),
                    trailing: AppIconButton(
                      tooltip: tr(c, 'حذف الموسم'),
                      icon: Icon(CupertinoIcons.trash, size: 19),
                      onPressed: () async {
                        if (await confirm(
                              c,
                              tr(c, 'حذف الموسم؟'),
                              tr(
                                c,
                                'تُستخدم الأسعار العادية في الحجوزات الجديدة.',
                              ),
                              action: tr(c, 'حذف'),
                            ) &&
                            c.mounted) {
                          try {
                            await data.mutate(
                              '/price-rules/${r.id}',
                              method: 'DELETE',
                            );
                          } catch (e) {
                            if (c.mounted) showError(c, e);
                          }
                        }
                      },
                    ),
                  ),
                ),
                SizedBox(height: 15),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(c);
                    editor(context, data, 'season', property: property);
                  },
                  child: AppText(tr(c, 'إضافة موسم')),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class ExpensesPage extends StatefulWidget {
  final RawqController data;
  const ExpensesPage(this.data, {super.key});
  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  RawqController get data => widget.data;
  String query = '';
  void details(BuildContext context, Expense expense) {
    showRawqSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (c) => Padding(
        padding: EdgeInsets.fromLTRB(22, 0, 22, 25),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppText(
                expense.name,
                translate: false,
                style: Theme.of(c).textTheme.titleLarge,
              ),
              SizedBox(height: 8),
              AppText(
                '${data.propertyName(expense.propertyId)} · ${uiDate(c, expense.date)}',
                style: TextStyle(color: c.palette.muted),
              ),
              SizedBox(height: 18),
              MoneyText(expense.amount),
              SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  Navigator.pop(c);
                  editor(context, data, 'expense', expense: expense);
                },
                child: AppText(tr(c, 'تعديل المصروف')),
              ),
              TextButton(
                onPressed: () async {
                  if (await confirm(
                        c,
                        tr(c, 'حذف المصروف؟'),
                        tr(c, 'سيُحدّث التقرير بعد الحذف.'),
                        action: tr(c, 'حذف'),
                      ) &&
                      c.mounted) {
                    try {
                      await data.mutate(
                        '/expenses/${expense.id}',
                        method: 'DELETE',
                      );
                      if (c.mounted) Navigator.pop(c);
                    } catch (e) {
                      if (c.mounted) showError(c, e);
                    }
                  }
                },
                child: AppText(
                  tr(c, 'حذف المصروف'),
                  style: TextStyle(color: c.palette.danger),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext c) {
    final current = data.today.substring(0, 7),
        monthExpenses = data.expenses
            .where((e) => e.date.startsWith(current))
            .toList(),
        sum = monthExpenses.fold<int>(0, (a, e) => a + e.amount);
    final filtered = data.expenses
        .where(
          (e) =>
              query.isEmpty ||
              '${e.name} ${data.propertyName(e.propertyId)} ${tr(c, e.category)}'
                  .toLowerCase()
                  .contains(query.toLowerCase()),
        )
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(
          tr(c, 'المصاريف'),
          tr(c, 'كل مصروف، في مكانه.'),
          action: tr(c, 'إضافة مصروف'),
          onAction: () => editor(c, data, 'expense'),
        ),
        Padding(
          padding: EdgeInsets.only(top: 2, bottom: 22),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      tr(c, 'إجمالي هذا الشهر'),
                      style: TextStyle(fontSize: 15),
                    ),
                    SizedBox(height: 4),
                    AppText(
                      DateFormat(
                        'MMMM yyyy',
                        language(c),
                      ).format(DateTime.parse(data.today)),
                      style: TextStyle(fontSize: 11, color: c.palette.muted),
                    ),
                  ],
                ),
              ),
              MoneyText(sum, size: 28),
            ],
          ),
        ),
        Divider(),
        SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: AppText(
                tr(c, 'المصاريف المسجّلة'),
                style: TextStyle(fontSize: 13, color: c.palette.muted),
              ),
            ),
            AppText(
              '${filtered.length} مصاريف',
              style: TextStyle(fontSize: 11, color: c.palette.muted),
            ),
          ],
        ),
        const SizedBox(height: 14),
        CupertinoSearchTextField(
          placeholder: tr(c, 'بحث في المصاريف'),
          placeholderStyle: TextStyle(
            fontFamily: language(c) == 'ar'
                ? 'RawqArabic'
                : 'CupertinoSystemText',
            fontFamilyFallback: const ['RawqArabic', 'Roboto'],
            color: c.palette.muted,
            fontSize: 14,
          ),
          backgroundColor: c.palette.surface,
          borderRadius: BorderRadius.circular(14),
          padding: const EdgeInsets.all(14),
          style: TextStyle(color: c.palette.ink, fontSize: 14),
          onChanged: (value) => setState(() => query = value.trim()),
        ),
        const SizedBox(height: 14),
        Surface(
          padding: EdgeInsets.symmetric(horizontal: 15),
          child: filtered.isEmpty
              ? EmptyState(
                  icon: CupertinoIcons.creditcard,
                  title: tr(
                    c,
                    query.isEmpty ? 'ما عندك مصاريف مسجّلة' : 'لا توجد نتائج',
                  ),
                  description: tr(
                    c,
                    'سجّل فواتير الماء والكهرباء والعامل وغيرها.',
                  ),
                )
              : Column(
                  children: List.generate(filtered.length, (i) {
                    final e = filtered[i];
                    return Column(
                      children: [
                        if (i > 0) Divider(),
                        PressInkWell(
                          onTap: () => details(c, e),
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Row(
                              children: [
                                Icon(
                                  expenseIcon(e.category),
                                  size: 20,
                                  color: c.palette.green,
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      AppText(
                                        e.name,
                                        translate: false,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      AppText(
                                        '${data.propertyName(e.propertyId)} · ${uiDate(c, e.date)}',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: c.palette.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 9),
                                MoneyText(e.amount, size: 18),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
        ),
        SizedBox(height: 18),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(CupertinoIcons.info, size: 16, color: c.palette.muted),
            SizedBox(width: 8),
            Expanded(
              child: AppText(
                tr(
                  c,
                  'أضف المصروف على الشاليه الذي يخصّه.\nستجده محسوباً تلقائياً في التقارير.',
                ),
                style: TextStyle(
                  fontSize: 11,
                  color: c.palette.muted,
                  height: 1.8,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 24),
      ],
    );
  }
}

class ReportsPage extends StatefulWidget {
  final RawqController data;
  const ReportsPage(this.data, {super.key});
  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  RawqController get data => widget.data;
  Future<void> share(BuildContext c) async {
    try {
      final bytes = Uint8List.fromList(
        csvBytes(csvReport(data.bookings, data.expenses, data.propertyName)),
      );
      final box = c.findRenderObject() as RenderBox?;
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              bytes,
              mimeType: 'text/csv',
              name: 'rawq-report.csv',
            ),
          ],
          fileNameOverrides: ['rawq-report.csv'],
          sharePositionOrigin: box == null
              ? Rect.fromLTWH(0, 0, 1, 1)
              : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (e) {
      if (c.mounted) showError(c, tr(c, 'تعذر تصدير التقرير. حاول مجدداً'));
    }
  }

  @override
  Widget build(BuildContext c) {
    return LayoutBuilder(
      builder: (c, bounds) {
        final compact = bounds.maxHeight < 420;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: AppText(
                    tr(c, 'التقارير'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(c).textTheme.headlineMedium,
                  ),
                ),
                if (compact)
                  AppIconButton(
                    tooltip: 'تصدير كل السجلات CSV',
                    onPressed: () => share(c),
                    icon: const Icon(CupertinoIcons.square_arrow_up, size: 20),
                  ),
                AppIconButton(
                  onPressed: data.loading ? null : data.refresh,
                  tooltip: tr(c, 'تحديث'),
                  icon: Icon(CupertinoIcons.refresh, size: 20),
                ),
                AppIconButton(
                  onPressed: () => showDialog<void>(
                    context: c,
                    builder: (context) => AlertDialog(
                      title: AppText(tr(c, 'كيف نقرأ التقرير؟')),
                      content: AppText(
                        tr(
                          c,
                          'الفائض التشغيلي = إيراد الإقامات المنتهية في الشهر − مصاريف الشهر، قبل التمويل والإهلاك والضرائب وأي مصروف غير مسجّل. قيمة الحجوزات القادمة تظهر منفصلة.',
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: AppText(tr(c, 'فهمت')),
                        ),
                      ],
                    ),
                  ),
                  tooltip: tr(c, 'شرح الأرقام'),
                  icon: Icon(CupertinoIcons.info, size: 20),
                ),
              ],
            ),
            Row(
              children: [
                AppIconButton(
                  onPressed: data.loading
                      ? null
                      : () => data.selectReportMonth(
                          DateTime(
                            data.reportMonth.year,
                            data.reportMonth.month - 1,
                          ),
                        ),
                  tooltip: tr(c, 'الشهر السابق'),
                  icon: Icon(previousIcon(c), size: 18),
                ),
                Expanded(
                  child: AppText(
                    DateFormat(
                      'MMMM yyyy',
                      language(c),
                    ).format(data.reportMonth),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
                AppIconButton(
                  onPressed: data.loading
                      ? null
                      : () => data.selectReportMonth(
                          DateTime(
                            data.reportMonth.year,
                            data.reportMonth.month + 1,
                          ),
                        ),
                  tooltip: tr(c, 'الشهر التالي'),
                  icon: Icon(nextIcon(c), size: 18),
                ),
              ],
            ),
            SizedBox(height: 8),
            Expanded(child: SummaryGrid(data.report, fitted: true)),
            SizedBox(height: 12),
            Surface(
              padding: EdgeInsets.zero,
              child: ListTile(
                dense: compact,
                minVerticalPadding: compact ? 4 : 12,
                title: AppText(
                  tr(c, 'أداء الشاليهات'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                leading: Icon(
                  CupertinoIcons.house,
                  color: c.palette.green,
                  size: 22,
                ),
                trailing: Icon(nextIcon(c), size: 17),
                onTap: () => showRawqSheet<void>(
                  context: c,
                  isScrollControlled: true,
                  useSafeArea: true,
                  builder: (_) => FractionallySizedBox(
                    heightFactor: .85,
                    child: _PropertyReportSheet(data),
                  ),
                ),
              ),
            ),
            SizedBox(height: 6),
            if (!compact)
              OutlinedButton.icon(
                onPressed: () => share(c),
                icon: Icon(CupertinoIcons.square_arrow_up, size: 18),
                label: AppText(tr(c, 'تصدير كل السجلات CSV')),
              ),
          ],
        );
      },
    );
  }
}

class _PropertyReportSheet extends StatefulWidget {
  final RawqController data;
  const _PropertyReportSheet(this.data);
  @override
  State<_PropertyReportSheet> createState() => _PropertyReportSheetState();
}

class _PropertyReportSheetState extends State<_PropertyReportSheet> {
  int index = 0;
  @override
  Widget build(BuildContext c) => AnimatedBuilder(
    animation: widget.data,
    builder: (c, _) {
      final properties = widget.data.report?.properties ?? <Json>[];
      if (index >= properties.length) {
        index = properties.isEmpty ? 0 : properties.length - 1;
      }
      final p = properties.isEmpty ? null : properties[index];
      return Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: AppText(
                    tr(c, 'أداء الشاليهات'),
                    style: Theme.of(c).textTheme.titleLarge,
                  ),
                ),
                AppIconButton(
                  tooltip: tr(c, 'إغلاق'),
                  onPressed: () => Navigator.pop(c),
                  icon: Icon(CupertinoIcons.xmark, size: 18),
                ),
              ],
            ),
            AppText(
              DateFormat(
                'MMMM yyyy',
                language(c),
              ).format(widget.data.reportMonth),
              style: TextStyle(color: c.palette.muted, fontSize: 12),
            ),
            SizedBox(height: 12),
            if (p == null)
              Expanded(
                child: Center(
                  child: AppText(tr(c, 'أضف شاليهك لتبدأ التقارير.')),
                ),
              )
            else ...[
              AppText(
                p['name'],
                translate: false,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(c).textTheme.titleLarge,
              ),
              SizedBox(height: 12),
              Expanded(
                child: SummaryGrid(
                  Report.fromJson({
                    'month': monthKey(widget.data.reportMonth),
                    'totals': p,
                    'properties': <Json>[],
                  }),
                  fitted: true,
                ),
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: AppText(
                      tr(c, 'الإشغال'),
                      style: TextStyle(color: c.palette.muted),
                    ),
                  ),
                  AppText(
                    "${p['occupancy_percent'] ?? 0}٪",
                    style: TextStyle(
                      color: c.palette.green,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6),
              LinearProgressIndicator(
                value:
                    ((p['occupancy_percent'] as num?)?.toDouble() ?? 0) / 100,
                minHeight: 4,
                backgroundColor: c.palette.softGreen,
                color: c.palette.green,
                borderRadius: BorderRadius.circular(4),
              ),
              _PageStepper(
                index: index,
                count: properties.length,
                label: tr(c, 'شاليه'),
                onChanged: (v) => setState(() => index = v),
              ),
            ],
          ],
        ),
      );
    },
  );
}

class NoticesPage extends StatefulWidget {
  final RawqController data;
  const NoticesPage(this.data, {super.key});
  @override
  State<NoticesPage> createState() => _NoticesPageState();
}

class _NoticesPageState extends State<NoticesPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await widget.data.mutate('/notifications/read', body: {});
      } catch (e) {
        if (mounted) showError(context, e);
      }
    });
  }

  @override
  Widget build(BuildContext c) {
    final data = widget.data;
    return Scaffold(
      appBar: AppBar(
        title: AppText(tr(c, 'الإشعارات')),
        backgroundColor: c.palette.canvas,
      ),
      body: AnimatedBuilder(
        animation: data,
        builder: (c, _) => RefreshIndicator(
          onRefresh: data.refresh,
          child: ListView(
            padding: EdgeInsets.all(20),
            physics: AlwaysScrollableScrollPhysics(),
            children: [
              ...data.bookings
                  .where(
                    (b) => b.active && !b.maintenance && b.start == data.today,
                  )
                  .map(
                    (b) => Surface(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            tr(c, 'وصول ضيف اليوم'),
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                          BookingTile(data, b),
                        ],
                      ),
                    ),
                  ),
              if (data.notices.isEmpty)
                EmptyState(
                  icon: CupertinoIcons.bell,
                  title: tr(c, 'أنت متابع كل شيء'),
                  description: tr(c, 'ستظهر هنا تحديثات الحجوزات.'),
                )
              else
                ...data.notices.map(
                  (n) => ListTile(
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 0,
                    ),
                    leading: Icon(
                      CupertinoIcons.bell,
                      size: 21,
                      color: c.palette.green,
                    ),
                    title: AppText(
                      n.title,
                      translate: false,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: AppText(
                      n.body,
                      translate: false,
                      style: TextStyle(fontSize: 12, color: c.palette.muted),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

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
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => bookingDetails(c, data, b),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Container(
              width: 45,
              padding: const EdgeInsets.symmetric(vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xfff2f5ed),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    '${DateTime.parse(b.start).day}',
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    DateFormat('MMM', 'ar').format(DateTime.parse(b.start)),
                    style: const TextStyle(fontSize: 10, color: muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.propertyName(b.propertyId),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    b.guest,
                    style: const TextStyle(fontSize: 12, color: muted),
                  ),
                  Text(
                    '${displayDate(b.start)} — ${displayDate(b.end)}',
                    style: const TextStyle(fontSize: 10, color: muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (!b.maintenance) MoneyText(b.amount, size: 16),
                const SizedBox(height: 4),
                Text(
                  !b.active
                      ? 'ملغى'
                      : b.maintenance
                      ? 'صيانة'
                      : finished
                      ? 'إقامة منتهية'
                      : upcoming
                      ? 'حجز قادم'
                      : 'ضيف اليوم',
                  style: TextStyle(
                    fontSize: 10,
                    color: !b.active ? muted : green,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 5),
            const Icon(CupertinoIcons.chevron_back, size: 13, color: muted),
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
  await showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    sheetAnimationStyle: AnimationStyle(duration: motion(context, 220)),
    builder: (c) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              booking.maintenance ? 'فترة صيانة' : 'تفاصيل الحجز',
              style: Theme.of(c).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              data.propertyName(booking.propertyId),
              style: const TextStyle(color: muted),
            ),
            const SizedBox(height: 20),
            Surface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(booking.guest, style: Theme.of(c).textTheme.titleMedium),
                  const SizedBox(height: 14),
                  Text('الوصول: ${displayDate(booking.start)}'),
                  Text('المغادرة: ${displayDate(booking.end)}'),
                  if (booking.phone.isNotEmpty)
                    Text('الهاتف: ${booking.phone}'),
                  if (!booking.maintenance) ...[
                    const SizedBox(height: 12),
                    MoneyText(booking.amount),
                  ],
                  if (booking.notes.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(booking.notes, style: const TextStyle(color: muted)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (booking.active) ...[
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(c);
                  editor(context, data, 'booking', booking: booking);
                },
                icon: const Icon(CupertinoIcons.pencil, size: 17),
                label: const Text('تعديل الحجز'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () async {
                  final approved = await confirm(
                    c,
                    'إلغاء هذا الحجز؟',
                    'ستصبح الفترة متاحة مجدداً. يُحتفظ بالحجز الملغى في السجل.',
                    action: 'إلغاء الحجز',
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
                        success(context, 'أُلغي الحجز وأصبحت الفترة متاحة');
                      }
                    }
                  } catch (e) {
                    if (c.mounted) showError(c, e);
                  }
                },
                child: const Text(
                  'إلغاء الحجز',
                  style: TextStyle(color: Color(0xffa45f4b)),
                ),
              ),
            ] else
              const Text('هذا الحجز ملغى', style: TextStyle(color: muted)),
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
    final r = report;
    final entries = [
      (
        'الإيراد المنفّذ',
        r?.value('revenue_baisa') ?? 0,
        'حسب شهر المغادرة',
        CupertinoIcons.creditcard,
        false,
      ),
      (
        'حجوزات الشهر',
        r?.value('bookings') ?? 0,
        'قادم: ${money(r?.value('expected_baisa') ?? 0)} ر.ع',
        CupertinoIcons.calendar,
        false,
      ),
      (
        'المصاريف',
        r?.value('expenses_baisa') ?? 0,
        'المصاريف المسجّلة',
        CupertinoIcons.chart_bar,
        false,
      ),
      (
        'الفائض التشغيلي',
        r?.value('profit_baisa') ?? 0,
        'الإيراد − المصاريف',
        CupertinoIcons.leaf_arrow_circlepath,
        true,
      ),
    ];
    if (fitted) {
      Widget tile(int i) {
        final e = entries[i];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: e.$5 ? const Color(0xffedf3e9) : Colors.white,
            border: Border.all(color: line),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      e.$1,
                      maxLines: 2,
                      style: const TextStyle(fontSize: 11, color: muted),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(e.$4, size: 17, color: const Color(0xff7a8d6f)),
                ],
              ),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: e.$1 == 'حجوزات الشهر'
                        ? Text(
                            '${e.$2}',
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w500,
                            ),
                          )
                        : MoneyText(e.$2, size: 25),
                  ),
                ),
              ),
              Text(
                e.$3,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 10, color: muted),
              ),
            ],
          ),
        );
      }

      return Column(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tile(0)),
                const SizedBox(width: 12),
                Expanded(child: tile(1)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tile(2)),
                const SizedBox(width: 12),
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
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: e.$5 ? const Color(0xffedf3e9) : Colors.white,
                    border: Border.all(color: line),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              e.$1,
                              style: const TextStyle(
                                fontSize: 11,
                                color: muted,
                              ),
                            ),
                          ),
                          Icon(e.$4, size: 17, color: const Color(0xff7a8d6f)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (e.$1 == 'حجوزات الشهر')
                        Text(
                          '${e.$2}',
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w500,
                          ),
                        )
                      else
                        MoneyText(e.$2, size: 25),
                      const SizedBox(height: 4),
                      Text(
                        e.$3,
                        style: const TextStyle(fontSize: 10, color: muted),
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
          'صباح الراحة',
          'كل تفاصيل شاليهاتك، بكل هدوء.',
          action: 'إضافة حجز',
          onAction: () => editor(c, data, 'booking'),
        ),
        if (data.properties.isEmpty)
          Surface(
            child: EmptyState(
              icon: CupertinoIcons.house,
              title: 'نبدأ بشاليهك الأول؟',
              description: 'أضف اسمه وأسعاره، ثم سجّل أول حجز.',
              action: 'إضافة شاليه',
              onAction: () => editor(c, data, 'property'),
            ),
          )
        else ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              children: [
                Image.asset(
                  'assets/images/chalet.jpg',
                  height: 168,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                        colors: [
                          green.withValues(alpha: .96),
                          green.withValues(alpha: .25),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        arrivals > 0
                            ? 'عندك $arrivals وصول اليوم'
                            : 'يومك مرتب.',
                        style: const TextStyle(
                          fontSize: 22,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'حجوزاتك القادمة: ${upcoming.length}',
                        style: const TextStyle(
                          color: Color(0xffe0e9dc),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: showBookings,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xfff5f5e9),
                          foregroundColor: ink,
                          minimumSize: const Size(0, 36),
                        ),
                        child: const Text('شاهد جدول الحجوزات'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (data.report?.month == monthKey(DateTime.parse(data.today)))
            SummaryGrid(data.report),
          const SizedBox(height: 22),
          Surface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'الحجوزات القادمة',
                        style: Theme.of(c).textTheme.titleLarge,
                      ),
                    ),
                    TextButton(
                      onPressed: showBookings,
                      child: const Text('الكل'),
                    ),
                  ],
                ),
                if (upcoming.isEmpty)
                  const EmptyState(
                    title: 'ما عندك حجوزات قادمة',
                    description: 'أضف الحجز عندما يصلك عبر اتصال أو واتساب.',
                  )
                else
                  ...upcoming.take(4).map((b) => BookingTile(data, b)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Surface(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'شاليهاتك',
                        style: Theme.of(c).textTheme.titleLarge,
                      ),
                    ),
                    TextButton(
                      onPressed: showProperties,
                      child: const Text('إدارة'),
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
                        title: Text(
                          p.name,
                          style: const TextStyle(fontSize: 14),
                        ),
                        subtitle: Text(
                          '${p.location} · من ${money(p.weekday)} ر.ع',
                          style: const TextStyle(fontSize: 11),
                        ),
                        trailing: const Icon(
                          CupertinoIcons.chevron_back,
                          size: 14,
                        ),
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
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (c) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(displayDate(key), style: Theme.of(c).textTheme.titleLarge),
              const SizedBox(height: 12),
              if (bs.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('هذا اليوم متاح.'),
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
                icon: const Icon(CupertinoIcons.add, size: 17),
                label: const Text('إضافة حجز لهذا اليوم'),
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
              b.start.substring(0, 7) == monthKey(month),
        )
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(
          'الحجوزات',
          'المتاح والمحجوز، بنظرة واحدة.',
          action: 'إضافة حجز',
          onAction: () => editor(c, data, 'booking'),
        ),
        Surface(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => changeMonth(-1),
                    tooltip: 'الشهر السابق',
                    icon: const Icon(CupertinoIcons.chevron_forward, size: 17),
                  ),
                  Expanded(
                    child: Text(
                      DateFormat('MMMM yyyy', 'ar').format(month),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => changeMonth(1),
                    tooltip: 'الشهر التالي',
                    icon: const Icon(CupertinoIcons.chevron_back, size: 17),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              DropdownButtonFormField<String>(
                initialValue: filter,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'عرض الشاليه'),
                items: [
                  const DropdownMenuItem(
                    value: 'all',
                    child: Text('كل الشاليهات'),
                  ),
                  ...data.properties.map(
                    (p) => DropdownMenuItem(value: p.id, child: Text(p.name)),
                  ),
                ],
                onChanged: (v) => setState(() => filter = v!),
              ),
              const SizedBox(height: 20),
              Row(
                children: ['س', 'أ', 'إ', 'ث', 'أ', 'خ', 'ج']
                    .map(
                      (d) => Expanded(
                        child: Text(
                          d,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 11, color: muted),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 8),
              AnimatedSwitcher(
                duration: motion(c),
                child: GridView.builder(
                  key: ValueKey('${monthKey(month)}-$filter'),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    crossAxisSpacing: 4,
                    mainAxisSpacing: 5,
                    childAspectRatio: .76,
                  ),
                  itemCount: offset + count,
                  itemBuilder: (c, index) {
                    if (index < offset) return const SizedBox.shrink();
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
                      label: '${displayDate(key)}، ${bs.length} حجوزات',
                      button: true,
                      child: InkWell(
                        onTap: () => dayDetails(date),
                        borderRadius: BorderRadius.circular(9),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isToday ? softGreen : canvas,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: isToday ? green : line,
                              width: isToday ? 1.5 : 1,
                            ),
                          ),
                          padding: const EdgeInsets.all(3),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$day',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isToday
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                ),
                              ),
                              if (bs.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Container(
                                  width: 20,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: bs.every((b) => b.maintenance)
                                        ? const Color(0xffb99862)
                                        : green.withValues(alpha: .5),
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
              const SizedBox(height: 12),
              const Text(
                'اضغط على يوم لعرض حجوزاته أو إضافة حجز.',
                style: TextStyle(fontSize: 11, color: muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Surface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'حجوزات ${DateFormat('MMMM', 'ar').format(month)}',
                style: Theme.of(c).textTheme.titleLarge,
              ),
              if (visible.isEmpty)
                const EmptyState(
                  title: 'لا توجد حجوزات لهذا الشهر',
                  description: 'تنقّل بين الأشهر أو أضف حجزاً جديداً.',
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
  @override
  Widget build(BuildContext c) {
    final data = widget.data;
    final count = data.properties.length;
    if (index >= count) index = count == 0 ? 0 : count - 1;
    final p = count == 0 ? null : data.properties[index];
    return LayoutBuilder(
      builder: (c, bounds) {
        final showPhoto =
            bounds.maxHeight > 510 && MediaQuery.textScalerOf(c).scale(1) < 1.5;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'شاليهاتي',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(c).textTheme.headlineMedium,
                  ),
                ),
                IconButton(
                  onPressed: data.loading ? null : data.refresh,
                  tooltip: 'تحديث',
                  icon: const Icon(CupertinoIcons.refresh, size: 20),
                ),
                TextButton.icon(
                  onPressed: () => editor(c, data, 'property'),
                  icon: const Icon(CupertinoIcons.add, size: 17),
                  label: const Text('إضافة'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (p == null)
              const Expanded(
                child: Center(
                  child: EmptyState(
                    icon: CupertinoIcons.house,
                    title: 'أضف أول شاليه',
                    description: 'ابدأ من زر إضافة شاليه بالأعلى.',
                  ),
                ),
              )
            else ...[
              Expanded(
                child: Surface(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (showPhoto)
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: PropertyPhoto(p, height: double.infinity),
                          ),
                        ),
                      if (showPhoto) const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              p.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(c).textTheme.titleLarge,
                            ),
                          ),
                          PopupMenuButton<String>(
                            tooltip: 'خيارات الشاليه',
                            onSelected: (v) async {
                              if (v == 'season') {
                                editor(c, data, 'season', property: p);
                              } else if (v == 'rules') {
                                showRules(c, data, p);
                              } else {
                                if (await confirm(
                                      c,
                                      'حذف الشاليه؟',
                                      'يمكن حذف شاليه بلا حجوزات أو مصاريف فقط.',
                                      action: 'حذف',
                                    ) &&
                                    c.mounted) {
                                  try {
                                    await data.mutate(
                                      '/properties/${p.id}',
                                      method: 'DELETE',
                                    );
                                    if (c.mounted) {
                                      success(c, 'تم حذف الشاليه');
                                    }
                                  } catch (e) {
                                    if (c.mounted) showError(c, e);
                                  }
                                }
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: 'season',
                                child: Text('إضافة سعر موسمي'),
                              ),
                              PopupMenuItem(
                                value: 'rules',
                                child: Text('المواسم المسجّلة'),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('حذف الشاليه'),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Text(
                        p.location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: muted),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _PropertyPrice('أيام الأسبوع', p.weekday),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _PropertyPrice('الجمعة والسبت', p.weekend),
                          ),
                        ],
                      ),
                      if (!showPhoto) const Spacer(),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () =>
                            editor(c, data, 'property', property: p),
                        icon: const Icon(CupertinoIcons.pencil, size: 16),
                        label: const Text(
                          'تعديل وأسعار',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                      const SizedBox(height: 6),
                      FilledButton.icon(
                        onPressed: () =>
                            editor(c, data, 'booking', property: p),
                        icon: const Icon(CupertinoIcons.add, size: 17),
                        label: const Text('إضافة حجز'),
                      ),
                    ],
                  ),
                ),
              ),
              _PageStepper(
                index: index,
                count: count,
                label: 'شاليه',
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
      Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12, color: muted),
      ),
      const SizedBox(height: 4),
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
      IconButton(
        tooltip: '$label السابق',
        onPressed: index > 0 ? () => onChanged(index - 1) : null,
        icon: const Icon(CupertinoIcons.chevron_forward, size: 18),
      ),
      Text(
        '$label ${index + 1} من $count',
        style: const TextStyle(fontSize: 13, color: muted),
      ),
      IconButton(
        tooltip: '$label التالي',
        onPressed: index + 1 < count ? () => onChanged(index + 1) : null,
        icon: const Icon(CupertinoIcons.chevron_back, size: 18),
      ),
    ],
  );
}

void showRules(BuildContext context, RawqController data, Property property) {
  showModalBottomSheet<void>(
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
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 25),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'المواسم · ${property.name}',
                  style: Theme.of(c).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                if (rules.isEmpty)
                  const Text(
                    'لا توجد أسعار موسمية مسجّلة.',
                    style: TextStyle(color: muted),
                  ),
                ...rules.map(
                  (r) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(r.name),
                    subtitle: Text(
                      '${displayDate(r.start)} — ${displayDate(r.end)}\n${money(r.amount)} ر.ع / ليلة',
                    ),
                    trailing: IconButton(
                      tooltip: 'حذف الموسم',
                      icon: const Icon(CupertinoIcons.trash, size: 19),
                      onPressed: () async {
                        if (await confirm(
                              c,
                              'حذف الموسم؟',
                              'تُستخدم الأسعار العادية في الحجوزات الجديدة.',
                              action: 'حذف',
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
                const SizedBox(height: 15),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(c);
                    editor(context, data, 'season', property: property);
                  },
                  child: const Text('إضافة موسم'),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class ExpensesPage extends StatelessWidget {
  final RawqController data;
  const ExpensesPage(this.data, {super.key});
  void details(BuildContext context, Expense expense) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (c) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 25),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(expense.name, style: Theme.of(c).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                '${data.propertyName(expense.propertyId)} · ${displayDate(expense.date)}',
                style: const TextStyle(color: muted),
              ),
              const SizedBox(height: 18),
              MoneyText(expense.amount),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  Navigator.pop(c);
                  editor(context, data, 'expense', expense: expense);
                },
                child: const Text('تعديل المصروف'),
              ),
              TextButton(
                onPressed: () async {
                  if (await confirm(
                        c,
                        'حذف المصروف؟',
                        'سيُحدّث التقرير بعد الحذف.',
                        action: 'حذف',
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
                child: const Text(
                  'حذف المصروف',
                  style: TextStyle(color: Color(0xffa45f4b)),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(
          'المصاريف',
          'كل مصروف، في مكانه.',
          action: 'إضافة مصروف',
          onAction: () => editor(c, data, 'expense'),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 2, bottom: 22),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'إجمالي هذا الشهر',
                      style: TextStyle(fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat(
                        'MMMM yyyy',
                        'ar',
                      ).format(DateTime.parse(data.today)),
                      style: const TextStyle(fontSize: 11, color: muted),
                    ),
                  ],
                ),
              ),
              MoneyText(sum, size: 28),
            ],
          ),
        ),
        const Divider(),
        const SizedBox(height: 22),
        Row(
          children: [
            const Expanded(
              child: Text(
                'المصاريف المسجّلة',
                style: TextStyle(fontSize: 13, color: muted),
              ),
            ),
            Text(
              '${data.expenses.length} مصاريف',
              style: const TextStyle(fontSize: 11, color: muted),
            ),
          ],
        ),
        const SizedBox(height: 11),
        Surface(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: data.expenses.isEmpty
              ? const EmptyState(
                  icon: CupertinoIcons.creditcard,
                  title: 'ما عندك مصاريف مسجّلة',
                  description: 'سجّل فواتير الماء والكهرباء والعامل وغيرها.',
                )
              : Column(
                  children: List.generate(data.expenses.length, (i) {
                    final e = data.expenses[i];
                    return Column(
                      children: [
                        if (i > 0) const Divider(),
                        InkWell(
                          onTap: () => details(c, e),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Row(
                              children: [
                                Icon(
                                  expenseIcon(e.category),
                                  size: 20,
                                  color: const Color(0xff758775),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        e.name,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${data.propertyName(e.propertyId)} · ${displayDate(e.date)}',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 9),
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
        const SizedBox(height: 18),
        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(CupertinoIcons.info, size: 16, color: muted),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'أضف المصروف على الشاليه الذي يخصّه.\nستجده محسوباً تلقائياً في التقارير.',
                style: TextStyle(fontSize: 11, color: muted, height: 1.8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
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
              ? const Rect.fromLTWH(0, 0, 1, 1)
              : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (e) {
      if (c.mounted) showError(c, 'تعذر تصدير التقرير. حاول مجدداً');
    }
  }

  @override
  Widget build(BuildContext c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'التقارير',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(c).textTheme.headlineMedium,
              ),
            ),
            IconButton(
              onPressed: data.loading ? null : data.refresh,
              tooltip: 'تحديث',
              icon: const Icon(CupertinoIcons.refresh, size: 20),
            ),
            IconButton(
              onPressed: () => showDialog<void>(
                context: c,
                builder: (context) => AlertDialog(
                  title: const Text('كيف نقرأ التقرير؟'),
                  content: const Text(
                    'الفائض التشغيلي = إيراد الإقامات المنتهية في الشهر − مصاريف الشهر، قبل التمويل والإهلاك والضرائب وأي مصروف غير مسجّل. قيمة الحجوزات القادمة تظهر منفصلة.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('فهمت'),
                    ),
                  ],
                ),
              ),
              tooltip: 'شرح الأرقام',
              icon: const Icon(CupertinoIcons.info, size: 20),
            ),
          ],
        ),
        Row(
          children: [
            IconButton(
              onPressed: data.loading
                  ? null
                  : () => data.selectReportMonth(
                      DateTime(
                        data.reportMonth.year,
                        data.reportMonth.month - 1,
                      ),
                    ),
              tooltip: 'الشهر السابق',
              icon: const Icon(CupertinoIcons.chevron_forward, size: 18),
            ),
            Expanded(
              child: Text(
                DateFormat('MMMM yyyy', 'ar').format(data.reportMonth),
                textAlign: TextAlign.center,
              ),
            ),
            IconButton(
              onPressed: data.loading
                  ? null
                  : () => data.selectReportMonth(
                      DateTime(
                        data.reportMonth.year,
                        data.reportMonth.month + 1,
                      ),
                    ),
              tooltip: 'الشهر التالي',
              icon: const Icon(CupertinoIcons.chevron_back, size: 18),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(child: SummaryGrid(data.report, fitted: true)),
        const SizedBox(height: 12),
        Surface(
          padding: EdgeInsets.zero,
          child: ListTile(
            title: const Text('أداء الشاليهات'),
            leading: const Icon(CupertinoIcons.house, color: green, size: 22),
            trailing: const Icon(CupertinoIcons.chevron_back, size: 17),
            onTap: () => showModalBottomSheet<void>(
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
        const SizedBox(height: 6),
        OutlinedButton.icon(
          onPressed: () => share(c),
          icon: const Icon(CupertinoIcons.square_arrow_up, size: 18),
          label: const Text('تصدير كل السجلات CSV'),
        ),
      ],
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
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'أداء الشاليهات',
                    style: Theme.of(c).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'إغلاق',
                  onPressed: () => Navigator.pop(c),
                  icon: const Icon(CupertinoIcons.xmark, size: 18),
                ),
              ],
            ),
            Text(
              DateFormat('MMMM yyyy', 'ar').format(widget.data.reportMonth),
              style: const TextStyle(color: muted, fontSize: 12),
            ),
            const SizedBox(height: 12),
            if (p == null)
              const Expanded(
                child: Center(child: Text('أضف شاليهك لتبدأ التقارير.')),
              )
            else ...[
              Text(
                p['name'],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(c).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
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
              const SizedBox(height: 12),
              Row(
                children: [
                  const Expanded(
                    child: Text('الإشغال', style: TextStyle(color: muted)),
                  ),
                  Text(
                    '${p['occupancy_percent'] ?? 0}٪',
                    style: const TextStyle(
                      color: green,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value:
                    ((p['occupancy_percent'] as num?)?.toDouble() ?? 0) / 100,
                minHeight: 4,
                backgroundColor: softGreen,
                color: green,
                borderRadius: BorderRadius.circular(4),
              ),
              _PageStepper(
                index: index,
                count: properties.length,
                label: 'شاليه',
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
      appBar: AppBar(title: const Text('الإشعارات'), backgroundColor: canvas),
      body: AnimatedBuilder(
        animation: data,
        builder: (c, _) => RefreshIndicator(
          onRefresh: data.refresh,
          child: ListView(
            padding: const EdgeInsets.all(20),
            physics: const AlwaysScrollableScrollPhysics(),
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
                          const Text(
                            'وصول ضيف اليوم',
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                          BookingTile(data, b),
                        ],
                      ),
                    ),
                  ),
              if (data.notices.isEmpty)
                const EmptyState(
                  icon: CupertinoIcons.bell,
                  title: 'أنت متابع كل شيء',
                  description: 'ستظهر هنا تحديثات الحجوزات.',
                )
              else
                ...data.notices.map(
                  (n) => ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 0,
                    ),
                    leading: const Icon(
                      CupertinoIcons.bell,
                      size: 21,
                      color: green,
                    ),
                    title: Text(
                      n.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      n.body,
                      style: const TextStyle(fontSize: 12, color: muted),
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

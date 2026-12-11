import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/models.dart';
import '../data/store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'cart.dart';
import 'provider_detail.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});
  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  bool _active = true;
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
            backgroundColor: AppColors.bg,
            leading: const BackBtn(),
            title: const Text('My Orders')),
        body: ListenableBuilder(
          listenable: AppState.instance,
          builder: (context, _) {
            final list = AppState.instance.orders
                .where((o) => o.active == _active)
                .toList();
            return Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: AppColors.line)),
                  child: Row(children: [
                    for (final (label, v) in [
                      ('Active', true),
                      ('History', false)
                    ])
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _active = v),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            height: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _active == v
                                  ? AppColors.primary
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Text(label,
                                style: txt(14,
                                    w: FontWeight.w700,
                                    c: _active == v
                                        ? Colors.white
                                        : AppColors.body)),
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
              Expanded(
                child: list.isEmpty
                    ? EmptyState(
                        icon: PhosphorIconsDuotone.receipt,
                        title: _active ? 'No active orders' : 'No past orders',
                        body: _active
                            ? 'Your ongoing orders will show up here.'
                            : 'Completed and cancelled orders appear here.')
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                        itemCount: list.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, i) => OrderCard(list[i]),
                      ),
              ),
            ]);
          },
        ),
      );
}

class OrderCard extends StatelessWidget {
  const OrderCard(this.o, {super.key});
  final Order o;
  @override
  Widget build(BuildContext context) => Panel(
        onTap: () => push(context, OrderTrackingPage(o)),
        child: Column(children: [
          Row(children: [
            SizedBox(
                width: 48,
                height: 48,
                child: ProviderArt(o.provider, radius: 12, iconSize: 22)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(o.provider.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: txt(14.5, w: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text('#${o.id} • ${o.items} items • ${fmtDay(o.pickup)}',
                        style: txt(12, c: AppColors.body)),
                  ]),
            ),
          ]),
          const Padding(
              padding: EdgeInsets.symmetric(vertical: 12), child: Divider()),
          Row(children: [
            Pill(o.status.label,
                bg: o.status.color.withValues(alpha: .1),
                fg: o.status.color,
                icon: o.status.icon),
            const Spacer(),
            Text(money(o.total), style: txt(16, w: FontWeight.w800)),
          ]),
          if (!o.active) ...[
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => push(
                      context, ProviderDetailPage(o.provider, initialTab: 1)),
                  style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
                  child: Text('Reorder',
                      style:
                          txt(13.5, w: FontWeight.w700, c: AppColors.primary)),
                ),
              ),
              if (o.status == OrderStatus.delivered) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () => showRateSheet(context, o),
                    style: FilledButton.styleFrom(shape: const StadiumBorder()),
                    child: Text('Rate',
                        style: txt(13.5, w: FontWeight.w700, c: Colors.white)),
                  ),
                ),
              ],
            ]),
          ],
        ]),
      );
}

class OrderTrackingPage extends StatelessWidget {
  const OrderTrackingPage(this.o, {super.key});
  final Order o;

  @override
  Widget build(BuildContext context) {
    final steps =
        OrderStatus.values.where((s) => s != OrderStatus.cancelled).toList();
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final cur = steps.indexOf(o.status);
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            backgroundColor: AppColors.bg,
            leading: const BackBtn(),
            title: Text('Order #${o.id}'),
            actions: [
              IconButton(
                  onPressed: () => push(context, const _HelpStub()),
                  icon: const Icon(PhosphorIconsBold.question)),
            ],
          ),
          body: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: o.status == OrderStatus.cancelled
                          ? [const Color(0xFFF87171), AppColors.red]
                          : [const Color(0xFF3B82F6), AppColors.primary],
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(children: [
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                o.status == OrderStatus.delivered
                                    ? 'Delivered'
                                    : o.active
                                        ? 'Estimated delivery'
                                        : 'Order cancelled',
                                style: txt(13, c: Colors.white70)),
                            const SizedBox(height: 4),
                            Text(
                                o.active
                                    ? 'Today, ${o.slot.split('–').last.trim()}'
                                    : fmtDay(o.pickup),
                                style: txt(22,
                                    w: FontWeight.w800, c: Colors.white)),
                            const SizedBox(height: 8),
                            Text(o.status.label,
                                style: txt(13,
                                    w: FontWeight.w600, c: Colors.white)),
                          ]),
                    ),
                    Icon(o.status.icon,
                        size: 64, color: Colors.white.withValues(alpha: .9)),
                  ]),
                ),
                if (o.status == OrderStatus.outForDelivery) ...[
                  const SizedBox(height: 14),
                  Panel(
                    child: Row(children: [
                      const Avatar('Ryan Cole',
                          size: 46, color: AppColors.orange),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Ryan Cole',
                                  style: txt(15, w: FontWeight.w700)),
                              Text('Your delivery partner • ★ 4.9',
                                  style: txt(12.5, c: AppColors.body)),
                            ]),
                      ),
                      CircleBtn(PhosphorIconsBold.chatCircleDots,
                          size: 42,
                          onTap: () => toast(context, 'Opening chat…')),
                      const SizedBox(width: 8),
                      CircleBtn(PhosphorIconsFill.phone,
                          size: 42,
                          bg: AppColors.primary,
                          color: Colors.white,
                          border: false,
                          onTap: () => toast(context, 'Calling Ryan…')),
                    ]),
                  ),
                ],
                const SizedBox(height: 20),
                Text('Order status', style: txt(16, w: FontWeight.w700)),
                const SizedBox(height: 12),
                Panel(
                  child: Column(children: [
                    for (var i = 0; i < steps.length; i++)
                      _TimelineRow(
                        step: steps[i],
                        done: o.status != OrderStatus.cancelled && i <= cur,
                        current: i == cur && o.active,
                        last: i == steps.length - 1,
                        time: i <= cur ? _time(i) : null,
                      ),
                  ]),
                ),
                const SizedBox(height: 20),
                Text('Items', style: txt(16, w: FontWeight.w700)),
                const SizedBox(height: 12),
                Panel(
                  child: Column(children: [
                    for (final l in o.lines)
                      SummaryRow(
                          '${l.qty} × ${l.service.name}', money(l.total)),
                    const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Divider()),
                    SummaryRow('Paid with', o.payment),
                    SummaryRow('Total', money(o.total), bold: true),
                  ]),
                ),
                const SizedBox(height: 20),
                Text('Pickup & delivery address',
                    style: txt(16, w: FontWeight.w700)),
                const SizedBox(height: 12),
                Panel(
                  child: Row(children: [
                    Icon(o.address.icon, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text(o.address.line,
                            style: txt(13.5, c: AppColors.body, h: 1.4))),
                  ]),
                ),
                const SizedBox(height: 24),
                if (o.status == OrderStatus.placed ||
                    o.status == OrderStatus.pickedUp)
                  GhostButton('Cancel Order',
                      color: AppColors.red,
                      onTap: () => _confirmCancel(context)),
                if (o.status == OrderStatus.delivered)
                  PrimaryButton('Rate Your Experience',
                      icon: PhosphorIconsBold.star,
                      onTap: () => showRateSheet(context, o)),
              ]),
        );
      },
    );
  }

  String _time(int i) => const [
        '09:12 AM',
        '10:05 AM',
        '01:40 PM',
        '04:20 PM',
        '05:48 PM',
        '06:31 PM'
      ][i];

  void _confirmCancel(BuildContext context) => showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Cancel this order?', style: txt(18, w: FontWeight.w700)),
          content: Text(
              'You’ll get a full refund to your original payment method.',
              style: txt(14, c: AppColors.body)),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Keep Order')),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.red),
              onPressed: () {
                AppState.instance.cancel(o);
                Navigator.pop(ctx);
                toast(context, 'Order cancelled');
              },
              child: const Text('Cancel Order'),
            ),
          ],
        ),
      );
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow(
      {required this.step,
      required this.done,
      required this.current,
      required this.last,
      this.time});
  final OrderStatus step;
  final bool done;
  final bool current;
  final bool last;
  final String? time;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Column(children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? AppColors.primary : AppColors.bg,
                border: current
                    ? Border.all(color: AppColors.primarySoft, width: 4)
                    : null,
              ),
              child: Icon(step.icon,
                  size: 16, color: done ? Colors.white : AppColors.faint),
            ),
            if (!last)
              Expanded(
                child: Container(
                  width: 2,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  color: done ? AppColors.primary : AppColors.line,
                ),
              ),
          ]),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 6, bottom: last ? 0 : 20),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(step.label,
                        style: txt(14.5,
                            w: FontWeight.w700,
                            c: done ? AppColors.ink : AppColors.faint)),
                    if (time != null)
                      Text(time!, style: txt(12, c: AppColors.body)),
                  ]),
            ),
          ),
          if (current)
            const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Pill('Now',
                    bg: AppColors.primarySoft, fg: AppColors.primary)),
        ]),
      );
}

Future<void> showRateSheet(BuildContext context, Order o) {
  var stars = 5;
  final tags = <String>{};
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => Padding(
        padding: EdgeInsets.fromLTRB(
            24,
            20,
            24,
            20 +
                MediaQuery.viewInsetsOf(ctx).bottom +
                MediaQuery.paddingOf(ctx).bottom),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
              width: 64,
              height: 64,
              child: ProviderArt(o.provider, radius: 18, iconSize: 30)),
          const SizedBox(height: 14),
          Text('How was ${o.provider.name}?',
              textAlign: TextAlign.center, style: txt(18, w: FontWeight.w800)),
          const SizedBox(height: 14),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 1; i <= 5; i++)
              IconButton(
                onPressed: () => set(() => stars = i),
                icon: Icon(
                    i <= stars
                        ? PhosphorIconsFill.star
                        : PhosphorIconsBold.star,
                    size: 36,
                    color: AppColors.star),
              ),
          ]),
          const SizedBox(height: 10),
          Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final t in [
                  'On time',
                  'Fresh smell',
                  'Neatly folded',
                  'Friendly',
                  'Great value'
                ])
                  FilterChip(
                    label: Text(t),
                    selected: tags.contains(t),
                    onSelected: (v) =>
                        set(() => v ? tags.add(t) : tags.remove(t)),
                    labelStyle: txt(13,
                        w: FontWeight.w600,
                        c: tags.contains(t)
                            ? AppColors.primary
                            : AppColors.ink),
                    selectedColor: AppColors.primarySoft,
                    checkmarkColor: AppColors.primary,
                    backgroundColor: Colors.white,
                    shape: const StadiumBorder(
                        side: BorderSide(color: AppColors.line)),
                  ),
              ]),
          const SizedBox(height: 16),
          const TextField(
              maxLines: 3,
              decoration: InputDecoration(hintText: 'Tell us more (optional)')),
          const SizedBox(height: 18),
          PrimaryButton('Submit Review', onTap: () {
            Navigator.pop(ctx);
            toast(context, 'Thanks for your feedback!');
          }),
        ]),
      ),
    ),
  );
}

class _HelpStub extends StatelessWidget {
  const _HelpStub();
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar:
            AppBar(leading: const BackBtn(), title: const Text('Order Help')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          for (final (i, t) in [
            (PhosphorIconsDuotone.clock, 'My order is late'),
            (PhosphorIconsDuotone.tShirt, 'An item is missing or damaged'),
            (PhosphorIconsDuotone.creditCard, 'Payment or refund issue'),
            (PhosphorIconsDuotone.mapPin, 'Change pickup address'),
            (PhosphorIconsDuotone.chatCircleText, 'Something else'),
          ])
            Panel(
              margin: const EdgeInsets.only(bottom: 10),
              onTap: () =>
                  toast(context, 'A support agent will reach out shortly'),
              child: Row(children: [
                Icon(i, color: AppColors.primary, size: 26),
                const SizedBox(width: 12),
                Expanded(child: Text(t, style: txt(14.5, w: FontWeight.w600))),
                const Icon(PhosphorIconsBold.caretRight,
                    size: 16, color: AppColors.faint),
              ]),
            ),
        ]),
      );
}

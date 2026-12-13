import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../theme.dart';
import '../../widgets/common.dart';
import '../data.dart';
import '../ui.dart';
import '../motion.dart';
import 'home_page.dart';
import 'order_page.dart';
import 'shell.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});
  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  bool _past = false;

  @override
  Widget build(BuildContext context) {
    final live = Live.of(context);
    final all = live.orders;
    final list =
        (all ?? const <AppOrder>[]).where((o) => o.active != _past).toList();
    final activeN = (all ?? const <AppOrder>[]).where((o) => o.active).length;
    return Scaffold(
      body: Column(children: [
        BlueHeader(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            PageTitle('My orders',
                sub: all == null
                    ? 'Loading…'
                    : activeN == 0
                        ? 'Nothing on the way right now'
                        : '$activeN on the way · tap one to track it'),
            const SizedBox(height: 12),
            Segmented(
              const ['Active', 'Past'],
              index: _past ? 1 : 0,
              onChanged: (i) => setState(() => _past = i == 1),
            ),
          ]),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            child: KeyedSubtree(
              key: ValueKey('$_past|${all == null}|${list.isEmpty}'),
              child: live.ordersError != null
                  ? Center(child: LoadError(live.ordersError))
                  : all == null
                      ? const SkeletonList()
                      : list.isEmpty
                          ? EmptyState(
                              artwork: _past
                                  ? 'assets/illustrations/past-orders.webp'
                                  : 'assets/illustrations/active-orders.webp',
                              title:
                                  _past ? 'No past orders' : 'No active orders',
                              body: _past
                                  ? 'Delivered and cancelled orders show here.'
                                  : 'Book a pickup and follow it here, step by step.',
                              action: _past ? null : 'Book a pickup',
                              onAction:
                                  _past ? null : () => HomePage.book(context),
                            )
                          : ListView.separated(
                              physics: const BouncingScrollPhysics(
                                  parent: AlwaysScrollableScrollPhysics()),
                              padding: const EdgeInsets.fromLTRB(
                                  Sz.pad, 10, Sz.pad, 20),
                              itemCount: list.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: Sz.gap),
                              itemBuilder: (_, i) =>
                                  Reveal(index: i, child: OrderTile(list[i])),
                            ),
            ),
          ),
        ),
      ]),
    );
  }
}

class OrderTile extends StatelessWidget {
  const OrderTile(this.o, {super.key});
  final AppOrder o;

  @override
  Widget build(BuildContext context) {
    final st = o.stage;
    final otp = o.otpNow(Live.of(context).shop);
    return Panel(
      onTap: () => push(context, OrderPage(shop: o.shop, id: o.id)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          IconTile(st.icon, color: st.color, size: 42),
          const SizedBox(width: 10),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Order #${o.ref}', style: txt(Sz.h3, w: FontWeight.w700)),
              const SizedBox(height: 1),
              Text(
                  [
                    o.what.isEmpty ? 'Laundry pickup' : o.what,
                    if (o.createdAt != null) dayLabel(o.createdAt!),
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: txt(Sz.small, c: AppColors.body)),
            ]),
          ),
          const SizedBox(width: 8),
          StatusPill(st.label, st.color),
        ]),
        if (o.active) ...[
          const SizedBox(height: 14),
          StepBar(done: st.index.clamp(0, 6), of: 6, color: st.color),
        ],
        const SizedBox(height: 12),
        const Divider(height: 1, color: kHairline),
        const SizedBox(height: 10),
        Row(children: [
          if (o.hasBill) ...[
            Text(rupees(o.billTotal), style: txt(Sz.h3, w: FontWeight.w800)),
            const SizedBox(width: 6),
            Text(
                o.billBalance > 0.005 ? '${rupees(o.billBalance)} due' : 'Paid',
                style: txt(11.5,
                    w: FontWeight.w700,
                    c: o.billBalance > 0.005
                        ? AppColors.red
                        : AppColors.green)),
          ] else
            Text('Bill after pickup', style: txt(Sz.small, c: AppColors.body)),
          const Spacer(),
          if (otp case (final what, final code)) ...[
            Text('$what  ', style: txt(11.5, c: AppColors.body)),
            Text(code, style: txt(14, w: FontWeight.w800, ls: 2)),
          ] else
            const Icon(PhosphorIconsBold.caretRight,
                size: 15, color: AppColors.faint),
        ]),
      ]),
    );
  }
}

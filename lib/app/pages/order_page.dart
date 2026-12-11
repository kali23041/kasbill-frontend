import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../theme.dart';
import '../../widgets/common.dart';
import '../data.dart';
import '../motion.dart';
import '../session.dart';
import '../ui.dart';
import 'home_page.dart' show StepBar;
import 'support_page.dart';

/// One order, live: where it stands, who comes, and the bill once made.
class OrderPage extends StatefulWidget {
  const OrderPage(
      {super.key, required this.shop, required this.id, this.fresh = false});
  final String shop;
  final String id;

  /// Just booked.
  final bool fresh;

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  late final _order = Api.order(widget.shop, widget.id);
  late final _shop = Api.shop(widget.shop);
  bool _cancelling = false;

  Future<void> _cancel(AppOrder o) async {
    final ok = await confirm(context,
        title: 'Cancel this order?',
        body: 'The shop will not come for the pickup.',
        yes: 'Cancel order',
        danger: true);
    if (!ok || !mounted) return;
    setState(() => _cancelling = true);
    try {
      await Api.cancel(o);
      if (mounted) toast(context, 'Order cancelled');
    } catch (e) {
      if (mounted) {
        toast(context,
            'Could not cancel. It may be on its way already. Call the shop.');
      }
      debugPrint(Session.message(e));
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<AppOrder?>(
        stream: _order,
        builder: (context, snap) {
          final o = snap.data;
          if (o == null) {
            return Scaffold(
              appBar:
                  AppBar(leading: const BackBtn(), title: const Text('Order')),
              body: snap.hasError
                  ? Center(child: LoadError(snap.error))
                  : snap.connectionState == ConnectionState.waiting
                      ? const SkeletonList(count: 3)
                      : Center(
                          child: Text('This order is not here any more',
                              style: txt(14, c: AppColors.body))),
            );
          }
          return StreamBuilder<AppShop?>(
            stream: _shop,
            builder: (context, shop) => OrderView(
              order: o,
              shop: shop.data,
              fresh: widget.fresh,
              cancelling: _cancelling,
              onCancel: o.cancellable ? () => _cancel(o) : null,
            ),
          );
        },
      );
}

/// One order on screen: the stage on blue, the steps, the code, who comes,
/// the bill and the details.
class OrderView extends StatelessWidget {
  const OrderView({
    super.key,
    required this.order,
    required this.shop,
    this.fresh = false,
    this.cancelling = false,
    this.onCancel,
  });

  final AppOrder order;
  final AppShop? shop;
  final bool fresh;
  final bool cancelling;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final o = order;
    final st = o.stage;
    final shopPhone = shop?.phone ?? '';
    final otp = o.otpNow(shop);
    var k = 0;
    Widget rise(Widget child) => Reveal(index: k++, child: child);
    return Scaffold(
      body: StatusScrim(
        after: 200,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            SliverToBoxAdapter(child: _Top(o)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(Sz.pad, 12, Sz.pad, 24),
              sliver: SliverList.list(children: [
                if (fresh && st == Stage.placed) ...[
                  rise(_Booked(o.shopName)),
                  const SizedBox(height: Sz.gap),
                ],
                if (otp case (final what, final code)) ...[
                  rise(_Otp(what: what, code: code)),
                  const SizedBox(height: Sz.gap),
                ],
                if (o.boyName.isNotEmpty && o.active) ...[
                  rise(Panel(
                    child: Row(children: [
                      Avatar(o.boyName, size: 44, color: AppColors.ink),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(o.boyName,
                                  style: txt(Sz.h3, w: FontWeight.w700)),
                              const SizedBox(height: 2),
                              Row(children: [
                                const Icon(PhosphorIconsFill.sealCheck,
                                    size: 14, color: AppColors.primary),
                                const SizedBox(width: 4),
                                Text('Your delivery partner',
                                    style: txt(12.5, c: AppColors.body)),
                              ]),
                            ]),
                      ),
                      if (o.boyPhone.isNotEmpty)
                        CircleBtn(PhosphorIconsFill.phone,
                            size: 42,
                            bg: AppColors.green,
                            color: Colors.white,
                            border: false,
                            onTap: () => call(o.boyPhone)),
                    ]),
                  )),
                  const SizedBox(height: Sz.gap),
                ],
                if (st != Stage.cancelled) ...[
                  const Label('Progress'),
                  rise(Panel(child: _Timeline(o))),
                ],
                if (o.hasBill) ...[
                  const Label('Bill'),
                  rise(_Bill(o)),
                ] else if (o.active) ...[
                  const Label('Bill'),
                  rise(Panel(
                    child: Row(children: [
                      const IconTile(PhosphorIconsFill.receipt, size: 40),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                            'No fixed price at booking. Your bill shows here, live, once the shop or the delivery boy counts your clothes.',
                            style: txt(13, c: AppColors.body, h: 1.45)),
                      ),
                    ]),
                  )),
                ],
                const Label('Details'),
                rise(Panel(
                  child: Column(children: [
                    _Row(PhosphorIconsFill.basket, 'Services',
                        o.what.isEmpty ? '—' : o.what),
                    if (o.pickupAt != null)
                      _Row(PhosphorIconsFill.calendarBlank, 'Pickup',
                          '${dayLabel(o.pickupAt!)}${o.pickupSlot.isNotEmpty ? ' · ${o.pickupSlot}' : ''}'),
                    if (o.address.isNotEmpty)
                      _Row(PhosphorIconsFill.mapPin, 'Address', o.address),
                    if (o.bags > 0)
                      _Row(PhosphorIconsFill.handbag, 'Bags', '${o.bags}'),
                    if (o.note.isNotEmpty)
                      _Row(PhosphorIconsFill.notePencil, 'Note', o.note),
                    if (o.createdAt != null)
                      _Row(PhosphorIconsFill.clock, 'Booked',
                          whenLabel(o.createdAt!),
                          last: true),
                  ]),
                )),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(
                    child: GhostButton('Get help',
                        icon: PhosphorIconsBold.chatCircleDots,
                        onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) =>
                                    SupportPage(shop: o.shop, order: o)))),
                  ),
                  if (shopPhone.isNotEmpty) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: GhostButton('Call shop',
                          icon: PhosphorIconsBold.phone,
                          onTap: () => call(shopPhone)),
                    ),
                  ],
                ]),
              ]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: onCancel == null && !cancelling
          ? null
          : BottomBar(
              child: GhostButton(cancelling ? 'Cancelling…' : 'Cancel order',
                  icon: PhosphorIconsBold.xCircle,
                  color: AppColors.red,
                  onTap: cancelling ? null : onCancel),
            ),
    );
  }
}

/// The blue top of an order: back, the number, where it stands now.
class _Top extends StatelessWidget {
  const _Top(this.o);
  final AppOrder o;

  String get _hint => switch (o.stage) {
        Stage.placed => 'Waiting for the shop to confirm.',
        Stage.confirmed => o.pickupAt == null
            ? 'The shop will come for your clothes.'
            : 'Pickup ${dayLabel(o.pickupAt!)}${o.pickupSlot.isNotEmpty ? ', ${o.pickupSlot}' : ''}.',
        Stage.pickupOnWay => 'The delivery boy is coming for your clothes.',
        Stage.pickedUp => 'Your clothes are at the shop being cleaned.',
        Stage.billed => 'Your clothes are ready. Bill ${rupees(o.billTotal)}.',
        Stage.outForDelivery => 'Your clothes are on the way to you.',
        Stage.delivered => o.deliveredAt == null
            ? 'Handed over. Thank you!'
            : 'Handed over ${whenLabel(o.deliveredAt!)}.',
        Stage.cancelled => o.cancelledBy == 'customer'
            ? 'You cancelled this order.'
            : 'The shop could not take this order.',
      };

  @override
  Widget build(BuildContext context) {
    final st = o.stage;
    final tone = switch (st) {
      Stage.delivered => AppColors.green,
      Stage.cancelled => AppColors.red,
      _ => AppColors.primary,
    };
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: kLightOverlay,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            Sz.pad, MediaQuery.paddingOf(context).top + 8, Sz.pad, 0),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            CircleBtn(Icons.arrow_back_rounded,
                onTap: () => Navigator.maybePop(context)),
            Expanded(
              child: Text('Order #${o.ref}',
                  textAlign: TextAlign.center,
                  style: txt(16.5, w: FontWeight.w700)),
            ),
            const SizedBox(width: 40),
          ]),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(Sz.radius + 2),
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text('Status', style: txt(Sz.small, c: Colors.white60)),
                const Spacer(),
                if (o.active)
                  Container(
                    padding: const EdgeInsets.fromLTRB(4, 3, 10, 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .1),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const LiveDot(color: Color(0xFF4ADE80), size: 6),
                      Text('Live',
                          style: txt(11, w: FontWeight.w700, c: Colors.white)),
                    ]),
                  ),
              ]),
              const SizedBox(height: 6),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Reveal(
                          child: Text(st.label,
                              style: display(Sz.h1,
                                  w: FontWeight.w700,
                                  c: Colors.white,
                                  ls: -.5)),
                        ),
                        const SizedBox(height: 4),
                        Reveal(
                          index: 1,
                          child: Text(_hint,
                              style: txt(Sz.body, c: Colors.white70, h: 1.4)),
                        ),
                      ]),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(st.icon,
                      size: 22,
                      color: st == Stage.cancelled || st == Stage.delivered
                          ? tone.withValues(alpha: .9)
                          : Colors.white),
                ),
              ]),
              if (o.active) ...[
                const SizedBox(height: 16),
                StepBar(
                    done: st.index.clamp(0, 6),
                    of: 6,
                    color: Colors.white,
                    tick: AppColors.ink,
                    rest: Colors.white24,
                    fill: AppColors.ink),
              ],
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Just booked: a tick that pops in.
class _Booked extends StatelessWidget {
  const _Booked(this.shopName);
  final String shopName;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFE3F7EC),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFB4E6CB)),
        ),
        child: Row(children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.elasticOut,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.green,
                shape: BoxShape.circle,
              ),
              child: const Icon(PhosphorIconsBold.check,
                  color: Colors.white, size: 24),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Pickup booked!',
                  style: txt(Sz.h3, w: FontWeight.w700, c: AppColors.green)),
              const SizedBox(height: 2),
              Text(
                  '${shopName.isEmpty ? 'The shop' : shopName} will confirm your pickup soon.',
                  style: txt(13, w: FontWeight.w600, h: 1.4)),
            ]),
          ),
        ]),
      );
}

class _Timeline extends StatelessWidget {
  const _Timeline(this.o);
  final AppOrder o;

  @override
  Widget build(BuildContext context) {
    final st = o.stage;
    final steps = <(String, IconData, DateTime?, bool)>[
      ('Order placed', PhosphorIconsFill.receipt, o.createdAt, true),
      (
        'Confirmed',
        PhosphorIconsFill.checks,
        o.acceptedAt,
        st.index >= Stage.confirmed.index
      ),
      (
        'Picked up',
        PhosphorIconsFill.moped,
        o.pickedUpAt,
        st.index >= Stage.pickedUp.index
      ),
      (
        'Bill ready',
        PhosphorIconsFill.currencyInr,
        o.billedAt,
        st.index >= Stage.billed.index ||
            (o.hasBill && st.index >= Stage.pickedUp.index)
      ),
      (
        'Out for delivery',
        PhosphorIconsFill.truck,
        o.outForDeliveryAt,
        st.index >= Stage.outForDelivery.index
      ),
      (
        'Delivered',
        PhosphorIconsFill.package,
        o.deliveredAt,
        st == Stage.delivered
      ),
    ];
    // The first step not done yet is the one happening now.
    final now = steps.indexWhere((s) => !s.$4);
    return Column(children: [
      for (var i = 0; i < steps.length; i++)
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
              width: 28,
              child: Column(children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Duration(milliseconds: 400 + i * 110),
                  curve: Curves.easeOutBack,
                  builder: (_, v, child) =>
                      Transform.scale(scale: .6 + .4 * v, child: child),
                  child: i == now && o.active
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: Center(
                              child:
                                  LiveDot(color: AppColors.primary, size: 8)))
                      : Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color:
                                steps[i].$4 ? AppColors.primary : Colors.white,
                            border: Border.all(
                                color:
                                    steps[i].$4 ? AppColors.primary : kHairline,
                                width: 1.5),
                          ),
                          child: Icon(
                              steps[i].$4
                                  ? PhosphorIconsBold.check
                                  : steps[i].$2,
                              size: 12,
                              color:
                                  steps[i].$4 ? Colors.white : AppColors.faint),
                        ),
                ),
                if (i < steps.length - 1)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      decoration: BoxDecoration(
                        color: steps[i + 1].$4 ? AppColors.primary : kHairline,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ]),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                    top: 3, bottom: i < steps.length - 1 ? 14 : 0),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(steps[i].$1,
                            style: txt(Sz.body + .5,
                                w: steps[i].$4 || i == now
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                c: steps[i].$4
                                    ? AppColors.ink
                                    : (i == now && o.active
                                        ? AppColors.primary
                                        : AppColors.faint))),
                      ),
                      if (steps[i].$3 != null && steps[i].$4)
                        Text(whenLabel(steps[i].$3!),
                            style: txt(11.5,
                                w: FontWeight.w600, c: AppColors.body))
                      else if (i == now && o.active)
                        Text('Now',
                            style: txt(11.5,
                                w: FontWeight.w800, c: AppColors.primary)),
                    ]),
              ),
            ),
          ]),
        ),
    ]);
  }
}

/// The bill as a paper receipt with a torn bottom edge.
class _Bill extends StatelessWidget {
  const _Bill(this.o);
  final AppOrder o;

  @override
  Widget build(BuildContext context) {
    final due = o.billBalance > 0.005;
    return DecoratedBox(
      decoration: const BoxDecoration(),
      child: ClipPath(
        clipper: const _Torn(),
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
          child: Column(children: [
            Row(children: [
              const IconTile(PhosphorIconsFill.receipt, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          o.billNo.isNotEmpty
                              ? 'Bill ${o.billNo}'
                              : 'Your bill',
                          style: txt(Sz.h3, w: FontWeight.w700)),
                      if (o.billAt != null)
                        Text(
                            'Updated ${whenLabel(o.billAt!)}${o.billBy.isNotEmpty ? ' by ${o.billBy}' : ''}',
                            style: txt(11.5, c: AppColors.body)),
                    ]),
              ),
              StatusPill(
                  due ? 'Due' : 'Paid', due ? AppColors.red : AppColors.green,
                  icon: due
                      ? PhosphorIconsBold.clock
                      : PhosphorIconsBold.checkCircle),
            ]),
            const SizedBox(height: 14),
            const _Dashes(),
            const SizedBox(height: 10),
            for (final l in o.billLines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(children: [
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.name, style: txt(14, w: FontWeight.w700)),
                          if (l.qty > 0)
                            Text(
                                '${_q(l.qty)} ${l.unit == 'kg' || l.unit == 'sqft' ? l.unit : 'pc'}${l.rate > 0 ? ' × ${rupees(l.rate)}' : ''}',
                                style: txt(12, c: AppColors.body)),
                        ]),
                  ),
                  Text(rupees(l.amount), style: txt(14, w: FontWeight.w700)),
                ]),
              ),
            if (o.billLines.isNotEmpty) ...[
              const SizedBox(height: 10),
              const _Dashes(),
              const SizedBox(height: 8),
            ],
            if (o.billDiscount > 0.005)
              SummaryRow('Discount', '− ${rupees(o.billDiscount)}',
                  color: AppColors.green),
            SummaryRow('Total', rupees(o.billTotal), bold: true),
            if (o.billPaid > 0.005)
              SummaryRow('Paid', rupees(o.billPaid), color: AppColors.green),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: due ? AppColors.redSoft : AppColors.greenSoft,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(children: [
                Text(due ? 'To pay' : 'All paid',
                    style: txt(14.5,
                        w: FontWeight.w800,
                        c: due ? AppColors.red : AppColors.green)),
                const Spacer(),
                if (due)
                  CountUp(o.billBalance,
                      prefix: '₹',
                      format: (v) => v.toStringAsFixed(
                          o.billBalance == o.billBalance.roundToDouble()
                              ? 0
                              : 2),
                      style:
                          txt(Sz.h2 + 2, w: FontWeight.w800, c: AppColors.red))
                else
                  const Icon(PhosphorIconsFill.checkCircle,
                      color: AppColors.green, size: 24),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  static String _q(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
}

class _Dashes extends StatelessWidget {
  const _Dashes();
  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final n = (box.maxWidth / 9).floor();
          return Row(children: [
            for (var i = 0; i < n; i++)
              Expanded(
                child: Container(
                  height: 1.4,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  color: const Color(0xFFDCE4EC),
                ),
              ),
          ]);
        },
      );
}

/// Rounded top corners and a zigzag bottom, like a torn receipt.
class _Torn extends CustomClipper<Path> {
  const _Torn();

  @override
  Path getClip(Size size) {
    const r = 22.0;
    const tooth = 14.0;
    const depth = 8.0;
    final p = Path()
      ..moveTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..lineTo(size.width - r, 0)
      ..quadraticBezierTo(size.width, 0, size.width, r)
      ..lineTo(size.width, size.height - depth);
    final n = (size.width / tooth).floor();
    final step = size.width / n;
    for (var i = 0; i < n; i++) {
      final x = size.width - i * step;
      p
        ..lineTo(x - step / 2, size.height)
        ..lineTo(x - step, size.height - depth);
    }
    return p..close();
  }

  @override
  bool shouldReclip(_Torn old) => false;
}

/// The code the customer reads out to the delivery boy, like a cab ride's
/// PIN: big digits that pop in one by one.
class _Otp extends StatelessWidget {
  const _Otp({required this.what, required this.code});
  final String what;
  final String code;

  @override
  Widget build(BuildContext context) {
    final digits = code.split('');
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Sz.radius),
        border: Border.all(color: kHairline),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(PhosphorIconsFill.key, color: AppColors.primary, size: 17),
          const SizedBox(width: 8),
          Text(what, style: txt(Sz.h3, w: FontWeight.w700)),
          const Spacer(),
          Pressable(
            onTap: () {
              Clipboard.setData(ClipboardData(text: code));
              toast(context, 'Code copied');
            },
            child: Text('Copy',
                style: txt(12.5, w: FontWeight.w700, c: AppColors.primary)),
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          for (var i = 0; i < digits.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: Duration(milliseconds: 500 + i * 120),
                curve: Curves.easeOutBack,
                builder: (_, v, child) => Opacity(
                  opacity: v.clamp(0, 1),
                  child: Transform.translate(
                      offset: Offset(0, 12 * (1 - v)), child: child),
                ),
                child: Container(
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(Sz.radiusSm),
                    border: Border.all(color: kHairline),
                  ),
                  child: Text(digits[i],
                      style: txt(24, w: FontWeight.w800, c: AppColors.ink)),
                ),
              ),
            ),
          ],
        ]),
        const SizedBox(height: Sz.gap),
        Text(
            what.startsWith('Pickup')
                ? 'Tell this to the delivery boy when he takes your clothes.'
                : 'Tell this to the delivery boy when he hands back your clothes.',
            style: txt(Sz.small, c: AppColors.body, h: 1.4)),
      ]),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.icon, this.label, this.value, {this.last = false});
  final IconData icon;
  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: last ? 0 : 14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5FA),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 17, color: AppColors.body),
          ),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label,
                  style: txt(11.5, w: FontWeight.w600, c: AppColors.faint)),
              const SizedBox(height: 2),
              Text(value, style: txt(14, w: FontWeight.w600, h: 1.35)),
            ]),
          ),
        ]),
      );
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/models.dart';
import '../data/store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'orders.dart';
import 'profile.dart';
import 'provider_detail.dart';
import 'shell.dart';

const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec'
];
String fmtDay(DateTime d) =>
    '${_days[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}';

class CartPage extends StatefulWidget {
  const CartPage({super.key, this.standalone = false});
  final bool standalone;
  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final _promo = TextEditingController();

  @override
  void dispose() {
    _promo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        automaticallyImplyLeading: false,
        leading: widget.standalone ? const BackBtn() : null,
        title: const Text('My Cart'),
        actions: [
          ListenableBuilder(
            listenable: s,
            builder: (context, _) => s.cart.isEmpty
                ? const SizedBox()
                : TextButton(
                    onPressed: s.clearCart,
                    child: Text('Clear',
                        style: txt(14, w: FontWeight.w600, c: AppColors.red))),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: s,
        builder: (context, _) {
          if (s.cart.isEmpty) {
            return EmptyState(
              icon: PhosphorIconsDuotone.basket,
              title: 'Your cart is empty',
              body:
                  'Add wash, iron or dry clean services from any laundry to get started.',
              action: 'Browse Laundries',
              onAction: () {
                if (widget.standalone) Navigator.pop(context);
                Shell.tab.value = 1;
              },
            );
          }
          final p = s.cartProvider!;
          return ListView(padding: const EdgeInsets.all(20), children: [
            Panel(
              onTap: () => push(context, ProviderDetailPage(p, initialTab: 1)),
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                SizedBox(
                    width: 52,
                    height: 52,
                    child: ProviderArt(p, radius: 12, iconSize: 24)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.name, style: txt(15, w: FontWeight.w700)),
                        const SizedBox(height: 3),
                        Meta(PhosphorIconsBold.clock,
                            '${p.minutes} Min • ${p.km} mi'),
                      ]),
                ),
                Text('+ Add more',
                    style: txt(13, w: FontWeight.w700, c: AppColors.primary)),
              ]),
            ),
            const SizedBox(height: 16),
            for (final l in s.cart)
              Panel(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                        color: categoryById(l.service.category)
                            .color
                            .withValues(alpha: .1),
                        borderRadius: BorderRadius.circular(14)),
                    child: Icon(categoryById(l.service.category).icon,
                        color: categoryById(l.service.category).color,
                        size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.service.name,
                              style: txt(14.5, w: FontWeight.w700)),
                          const SizedBox(height: 3),
                          Text('${money(l.service.price)} /${l.service.unit}',
                              style: txt(12.5, c: AppColors.body)),
                          const SizedBox(height: 3),
                          Text(money(l.total),
                              style: txt(14,
                                  w: FontWeight.w800, c: AppColors.primary)),
                        ]),
                  ),
                  QtyStepper(
                      qty: l.qty, onChanged: (q) => s.setQty(p, l.service, q)),
                ]),
              ),
            const SizedBox(height: 6),
            Panel(
              padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
              child: Row(children: [
                const Icon(PhosphorIconsBold.ticket,
                    color: AppColors.primary, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: s.promo != null
                      ? Text('${s.promo} applied',
                          style:
                              txt(14, w: FontWeight.w700, c: AppColors.green))
                      : TextField(
                          controller: _promo,
                          textCapitalization: TextCapitalization.characters,
                          style: txt(14, w: FontWeight.w600),
                          decoration: const InputDecoration(
                            hintText: 'Promo code (try WEEKEND20)',
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                ),
                TextButton(
                  onPressed: () {
                    if (s.promo != null) {
                      s.promo = null;
                      _promo.clear();
                      setState(() {});
                      return;
                    }
                    final ok = s.applyPromo(_promo.text);
                    toast(context,
                        ok ? 'Promo applied 🎉' : 'That code isn’t valid');
                  },
                  child: Text(s.promo != null ? 'Remove' : 'Apply',
                      style: txt(14,
                          w: FontWeight.w700,
                          c: s.promo != null
                              ? AppColors.red
                              : AppColors.primary)),
                ),
              ]),
            ),
            const SizedBox(height: 16),
            Panel(child: PriceSummary(s)),
            if (s.delivery > 0) ...[
              const SizedBox(height: 12),
              Row(children: [
                const Icon(PhosphorIconsFill.truck,
                    size: 16, color: AppColors.green),
                const SizedBox(width: 6),
                Text('Add ${money(40 - s.subtotal)} more for free delivery',
                    style: txt(12.5, w: FontWeight.w600, c: AppColors.green)),
              ]),
            ],
          ]);
        },
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: s,
        builder: (context, _) => s.cart.isEmpty
            ? const SizedBox.shrink()
            : BottomBar(
                child: Row(children: [
                  Expanded(
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Total', style: txt(12.5, c: AppColors.body)),
                          Text(money(s.total),
                              style: txt(20,
                                  w: FontWeight.w800, c: AppColors.primary)),
                        ]),
                  ),
                  PrimaryButton('Checkout',
                      expand: false,
                      icon: PhosphorIconsBold.arrowRight,
                      onTap: () => push(context, const CheckoutPage())),
                ]),
              ),
      ),
    );
  }
}

class PriceSummary extends StatelessWidget {
  const PriceSummary(this.s, {super.key});
  final AppState s;
  @override
  Widget build(BuildContext context) => Column(children: [
        SummaryRow('Subtotal', money(s.subtotal)),
        if (s.discount > 0)
          SummaryRow('Discount', '-${money(s.discount)}',
              color: AppColors.green),
        SummaryRow(
            'Pickup & delivery', s.delivery == 0 ? 'Free' : money(s.delivery),
            color: s.delivery == 0 ? AppColors.green : null),
        SummaryRow('Service fee', money(s.serviceFee)),
        const Padding(
            padding: EdgeInsets.symmetric(vertical: 8), child: Divider()),
        SummaryRow('Total', money(s.total), bold: true),
      ]);
}

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});
  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  int _day = 0;
  int _slot = 1;
  bool _express = false;
  bool _placing = false;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  DateTime get _date => DateTime.now().add(Duration(days: _day));

  Future<void> _place() async {
    setState(() => _placing = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    final o = AppState.instance.placeOrder(_date, timeSlots[_slot]);
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => OrderSuccessPage(o)),
        (r) => r.isFirst);
  }

  Widget _title(String t, {String? action, VoidCallback? onAction}) => Padding(
        padding: const EdgeInsets.fromLTRB(0, 22, 0, 10),
        child: Row(children: [
          Expanded(child: Text(t, style: txt(16, w: FontWeight.w700))),
          if (action != null)
            GestureDetector(
                onTap: onAction,
                child: Text(action,
                    style: txt(13, w: FontWeight.w700, c: AppColors.primary))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
          backgroundColor: AppColors.bg,
          leading: const BackBtn(),
          title: const Text('Checkout')),
      body: ListenableBuilder(
        listenable: s,
        builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              _title('Pickup address',
                  action: 'Change',
                  onAction: () =>
                      push(context, const AddressesPage(pick: true))),
              Panel(
                child: Row(children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(14)),
                    child: Icon(s.address.icon,
                        color: AppColors.primary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.address.label,
                              style: txt(14.5, w: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text(s.address.line,
                              style: txt(12.5, c: AppColors.body, h: 1.4)),
                        ]),
                  ),
                ]),
              ),
              _title('Pickup date'),
              SizedBox(
                height: 78,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: 7,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, i) {
                    final d = DateTime.now().add(Duration(days: i));
                    final on = i == _day;
                    return GestureDetector(
                      onTap: () => setState(() => _day = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 64,
                        decoration: BoxDecoration(
                          color: on ? AppColors.primary : Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                              color: on ? AppColors.primary : AppColors.line),
                        ),
                        child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(i == 0 ? 'Today' : _days[d.weekday - 1],
                                  style: txt(12,
                                      w: FontWeight.w600,
                                      c: on ? Colors.white70 : AppColors.body)),
                              const SizedBox(height: 4),
                              Text('${d.day}',
                                  style: txt(20,
                                      w: FontWeight.w800,
                                      c: on ? Colors.white : AppColors.ink)),
                            ]),
                      ),
                    );
                  },
                ),
              ),
              _title('Pickup time'),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 3.4,
                children: [
                  for (var i = 0; i < timeSlots.length; i++)
                    Panel(
                      selected: i == _slot,
                      onTap: () => setState(() => _slot = i),
                      padding: EdgeInsets.zero,
                      child: Center(
                        child: Text(timeSlots[i],
                            style: txt(13,
                                w: FontWeight.w600,
                                c: i == _slot
                                    ? AppColors.primary
                                    : AppColors.ink)),
                      ),
                    ),
                ],
              ),
              _title('Delivery speed'),
              Row(children: [
                Expanded(
                    child: _speed('Standard', '48 hours', 'Free', !_express,
                        () => setState(() => _express = false))),
                const SizedBox(width: 10),
                Expanded(
                    child: _speed('Express', '24 hours', '+\$4.99', _express,
                        () => setState(() => _express = true))),
              ]),
              _title('Payment method',
                  action: 'Change',
                  onAction: () =>
                      push(context, const PaymentMethodsPage(pick: true))),
              Builder(builder: (context) {
                final m = paymentMethods.firstWhere((m) => m.$1 == s.paymentId);
                return Panel(
                  child: Row(children: [
                    Icon(m.$4, color: AppColors.primary, size: 26),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m.$2, style: txt(14.5, w: FontWeight.w700)),
                            Text(m.$3, style: txt(12.5, c: AppColors.body)),
                          ]),
                    ),
                    const Icon(PhosphorIconsFill.checkCircle,
                        color: AppColors.primary),
                  ]),
                );
              }),
              _title('Notes for the laundry'),
              TextField(
                controller: _note,
                maxLines: 3,
                style: txt(14),
                decoration: const InputDecoration(
                    hintText:
                        'e.g. Use fragrance-free detergent, no starch on shirts',
                    fillColor: Colors.white),
              ),
              _title('Order summary'),
              Panel(
                child: Column(children: [
                  for (final l in s.cart)
                    SummaryRow('${l.qty} × ${l.service.name}', money(l.total)),
                  const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Divider()),
                  PriceSummary(s),
                  if (_express) SummaryRow('Express delivery', '+\$4.99'),
                ]),
              ),
            ]),
      ),
      bottomNavigationBar: BottomBar(
        child: PrimaryButton(
          'Place Order • ${money(s.total + (_express ? 4.99 : 0))}',
          loading: _placing,
          onTap: s.cart.isEmpty ? null : _place,
        ),
      ),
    );
  }

  Widget _speed(
          String t, String sub, String price, bool on, VoidCallback onTap) =>
      Panel(
        selected: on,
        onTap: onTap,
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Icon(
              t == 'Express'
                  ? PhosphorIconsFill.lightning
                  : PhosphorIconsFill.truck,
              color: on ? AppColors.primary : AppColors.body,
              size: 22),
          const SizedBox(width: 10),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t, style: txt(14, w: FontWeight.w700)),
              Text('$sub • $price', style: txt(11.5, c: AppColors.body)),
            ]),
          ),
        ]),
      );
}

class OrderSuccessPage extends StatelessWidget {
  const OrderSuccessPage(this.o, {super.key});
  final Order o;
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              const Spacer(),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 700),
                curve: Curves.elasticOut,
                builder: (_, v, child) =>
                    Transform.scale(scale: v, child: child),
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                        colors: [Color(0xFF3B82F6), AppColors.primary]),
                    boxShadow: [
                      BoxShadow(
                          color: Color(0x551A5CFF),
                          blurRadius: 40,
                          offset: Offset(0, 16))
                    ],
                  ),
                  child: const Icon(PhosphorIconsBold.check,
                      size: 70, color: Colors.white),
                ),
              ),
              const SizedBox(height: 32),
              Text('Order placed!', style: txt(26, w: FontWeight.w800)),
              const SizedBox(height: 10),
              Text(
                  '${o.provider.name} will pick up your laundry on ${fmtDay(o.pickup)}, ${o.slot}.',
                  textAlign: TextAlign.center,
                  style: txt(14.5, c: AppColors.body, h: 1.55)),
              const SizedBox(height: 24),
              Panel(
                child: Column(children: [
                  SummaryRow('Order ID', '#${o.id}'),
                  SummaryRow('Items', '${o.items}'),
                  SummaryRow('Payment', o.payment),
                  SummaryRow('Total', money(o.total), bold: true),
                ]),
              ),
              const Spacer(),
              PrimaryButton('Track Order',
                  icon: PhosphorIconsBold.mapPinLine,
                  onTap: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => OrderTrackingPage(o)))),
              const SizedBox(height: 12),
              GhostButton('Back to Home', onTap: () {
                Shell.tab.value = 0;
                Navigator.of(context).popUntil((r) => r.isFirst);
              }),
            ]),
          ),
        ),
      );
}

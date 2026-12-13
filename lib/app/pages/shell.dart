import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../theme.dart';
import '../data.dart';
import '../location.dart';
import '../motion.dart';
import '../push.dart';
import '../root.dart';
import 'home_page.dart';
import 'orders_page.dart';
import 'profile_page.dart';
import 'support_page.dart';

/// Home, Orders and Profile, with the shop and orders kept live for all
/// three.
class Shell extends StatefulWidget {
  const Shell({super.key});
  static final tab = ValueNotifier<int>(0);
  @override
  State<Shell> createState() => _ShellState();
}

/// What the tabs share: the shop, the customer's society flat there, and
/// their orders.
class Live extends InheritedWidget {
  const Live({
    super.key,
    required this.shop,
    required this.membership,
    required this.orders,
    required this.ordersError,
    required super.child,
  });

  /// Null while loading, or when the shop left the app.
  final AppShop? shop;
  final Membership? membership;

  /// Null while loading.
  final List<AppOrder>? orders;
  final Object? ordersError;

  static Live of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Live>()!;

  @override
  bool updateShouldNotify(Live old) =>
      old.shop != shop ||
      old.membership != membership ||
      old.orders != orders ||
      old.ordersError != ordersError;
}

class _ShellState extends State<Shell> {
  static const _pages = [HomePage(), OrdersPage(), _HelpTab(), ProfilePage()];

  String? _shopKey;
  String? _email;
  Stream<AppShop?>? _shop;
  Stream<Membership?>? _membership;
  Stream<List<AppOrder>>? _orders;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final me = Me.of(context);
    if (me.shop != _shopKey) {
      _shopKey = me.shop;
      _shop = Api.shop(me.shop);
      _membership = Api.membership(me.shop, me.email);
    }
    if (me.email != _email) {
      _email = me.email;
      _orders = Api.orders(me.email);
      // One question at a time: where they are, then notifications.
      _locate(me).whenComplete(() {
        if (mounted) Push.start(me);
      });
    }
  }

  /// Keeps where the customer is current, quietly; the phone asks for
  /// permission only when the app never had their location.
  Future<void> _locate(Customer me) async {
    final (spot, _) = await Locator.find(ask: !me.located);
    if (spot == null) return;
    final moved = !me.located ||
        kmBetween(me.lat!, me.lng!, spot.lat, spot.lng) > 0.2 ||
        (spot.pincode.isNotEmpty && spot.pincode != me.pincode);
    if (moved) {
      Api.saveCustomer(me.email, spot.toCustomer()).catchError((Object _) {});
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<AppShop?>(
        stream: _shop,
        builder: (context, shop) => StreamBuilder<Membership?>(
          stream: _membership,
          builder: (context, member) => StreamBuilder<List<AppOrder>>(
            stream: _orders,
            builder: (context, orders) => Live(
              shop: shop.data,
              membership: member.data,
              orders: orders.data,
              ordersError: orders.error,
              child: _frame(),
            ),
          ),
        ),
      );

  Widget _frame() => const ShellView(pages: _pages);
}

/// The tabs and the floating bar under them. Reads [Live] for the badge.
class ShellView extends StatelessWidget {
  const ShellView({super.key, required this.pages});
  final List<Widget> pages;

  static const items = [
    (PhosphorIconsRegular.house, PhosphorIconsFill.house, 'Home'),
    (PhosphorIconsRegular.receipt, PhosphorIconsFill.receipt, 'Orders'),
    (PhosphorIconsRegular.chatsCircle, PhosphorIconsFill.chatsCircle, 'Help'),
    (PhosphorIconsRegular.user, PhosphorIconsFill.user, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: Shell.tab,
        builder: (context, i, _) => PopScope(
          canPop: i == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) Shell.tab.value = 0;
          },
          child: Scaffold(
            // Each tab is its own page and makes room for the keyboard; the
            // bar steps aside while typing.
            resizeToAvoidBottomInset: false,
            body: _FadeStack(index: i, children: pages),
            bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom > 0
                ? null
                : _NavBar(index: i),
          ),
        ),
      );
}

/// Keeps every tab alive, and fades the new one in.
class _FadeStack extends StatefulWidget {
  const _FadeStack({required this.index, required this.children});
  final int index;
  final List<Widget> children;

  @override
  State<_FadeStack> createState() => _FadeStackState();
}

class _FadeStackState extends State<_FadeStack>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 320), value: 1);

  @override
  void didUpdateWidget(_FadeStack old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    return AnimatedBuilder(
      animation: a,
      child: IndexedStack(index: widget.index, children: widget.children),
      builder: (context, child) => Opacity(
        opacity: .35 + .65 * a.value,
        child: Transform.translate(
            offset: Offset(0, 10 * (1 - a.value)), child: child),
      ),
    );
  }
}

/// A flat bar along the bottom: four tabs and Book in the middle, all in
/// one line.
class _NavBar extends StatelessWidget {
  const _NavBar({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    final active =
        (Live.of(context).orders ?? const []).where((o) => o.active).length;
    Widget tab(int k) => Expanded(
          child: _NavItem(
              ShellView.items[k], k == index, () => Shell.tab.value = k,
              badge: k == 1 ? active : 0),
        );
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: kHairline)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(children: [
            tab(0),
            tab(1),
            Expanded(
              child: Pressable(
                scale: .92,
                onTap: () => HomePage.book(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Container(
                        height: 38,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(PhosphorIconsBold.plus,
                              size: 16, color: Colors.white),
                          const SizedBox(width: 4),
                          Text('Book',
                              style:
                                  txt(13, w: FontWeight.w700, c: Colors.white)),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            tab(2),
            tab(3),
          ]),
        ),
      ),
    );
  }
}

/// Help as a tab, for the customer's own shop.
class _HelpTab extends StatelessWidget {
  const _HelpTab();
  @override
  Widget build(BuildContext context) {
    final shop = Me.of(context).shop;
    return SupportPage(key: ValueKey(shop), shop: shop, inTab: true);
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem(this.item, this.on, this.onTap, {this.badge = 0});
  final (IconData, IconData, String) item;
  final bool on;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final c = on ? AppColors.ink : AppColors.faint;
    return Pressable(
      onTap: onTap,
      scale: .88,
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 40,
          height: 28,
          child: Badge(
            isLabelVisible: badge > 0,
            label: Text('$badge'),
            backgroundColor: AppColors.red,
            offset: const Offset(6, -4),
            child: Icon(on ? item.$2 : item.$1,
                size: 22, color: on ? AppColors.primary : c),
          ),
        ),
        const SizedBox(height: 3),
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          style: txt(11, w: on ? FontWeight.w700 : FontWeight.w500, c: c),
          child: Text(item.$3),
        ),
      ]),
    );
  }
}

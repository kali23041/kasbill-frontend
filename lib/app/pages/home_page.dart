import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../theme.dart';
import '../../widgets/common.dart';
import '../data.dart';
import '../motion.dart';
import '../root.dart';
import '../service_art.dart';
import '../ui.dart';
import 'book_page.dart';
import 'order_page.dart';
import 'shell.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static void book(BuildContext context, {String? service}) {
    final live = Live.of(context);
    final shop = live.shop;
    if (shop == null) return;
    if (!shop.accepting) {
      toast(context, '${shop.name} is not taking app orders right now');
      return;
    }
    Navigator.of(context).push(riseRoute(
      BookPage(
        shop: shop,
        customer: Me.of(context),
        membership: live.membership,
        preselect: service,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final live = Live.of(context);
    final shop = live.shop;
    final active =
        (live.orders ?? const <AppOrder>[]).where((o) => o.active).toList();
    var k = 0;
    Widget rise(Widget child) => Reveal(index: k++, child: child);
    return Scaffold(
      body: StatusScrim(
        after: 220,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            const SliverToBoxAdapter(child: _Hero()),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(Sz.pad, 0, Sz.pad, 20),
              sliver: SliverList.list(children: [
                if (active.isNotEmpty) ...[
                  Label(active.length == 1
                      ? 'Your order'
                      : 'Your orders · ${active.length}'),
                  rise(_LiveOrders(active)),
                ],
                if (shop == null) ...[
                  const SizedBox(height: 14),
                  const _ShopLoading(),
                ] else ...[
                  if (shop.notice.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    rise(_Notice(shop.notice)),
                  ],
                  const SizedBox(height: 14),
                  rise(const _Banners()),
                  const Label('What do you need?'),
                  _ServiceGrid(shop),
                  const Label('How it works'),
                  rise(const _Steps()),
                  const Label('Your laundry'),
                  rise(_ShopCard(shop: shop)),
                  if (live.membership?.inSociety ?? false) ...[
                    const SizedBox(height: Sz.gap),
                    rise(_SocietyCard(live.membership!)),
                  ],
                ],
                const _Footer(),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

/// The blue top: where the clothes are picked up from, who is signed in,
/// a greeting and the big "book" bar.
class _Hero extends StatelessWidget {
  const _Hero();

  static String _hello() {
    final h = DateTime.now().hour;
    if (h < 5) return 'Hello';
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final me = Me.of(context);
    final live = Live.of(context);
    final m = live.membership;
    final first = me.name.split(' ').first;
    final where = (m?.inSociety ?? false)
        ? m!.label
        : [me.address, me.locality].firstWhere((s) => s.isNotEmpty,
            orElse: () => 'Add your pickup address');
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: kLightOverlay,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            Sz.pad, MediaQuery.paddingOf(context).top + 10, Sz.pad, 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Pressable(
                scale: .98,
                onTap: () => push(
                    context, ProfileSetupPage(customer: me, editing: true)),
                child: Row(children: [
                  const CircleBtn(PhosphorIconsFill.mapPin,
                      size: 40, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Pickup from',
                              style: txt(11.5,
                                  w: FontWeight.w500, c: AppColors.body)),
                          Row(children: [
                            Flexible(
                              child: Text(where,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: txt(14.5, w: FontWeight.w700)),
                            ),
                            const SizedBox(width: 2),
                            const Icon(PhosphorIconsBold.caretDown,
                                size: 13, color: AppColors.ink),
                          ]),
                        ]),
                  ),
                ]),
              ),
            ),
            const SizedBox(width: 10),
            Pressable(
              onTap: () => Shell.tab.value = 3,
              scale: .9,
              child: Avatar(me.name.isEmpty ? me.email : me.name,
                  size: 40, color: AppColors.primary),
            ),
          ]),
          const SizedBox(height: 18),
          Reveal(
            child: Text('${_hello()}${first.isEmpty ? '' : ', $first'} 👋',
                style: txt(13.5, w: FontWeight.w500, c: AppColors.body)),
          ),
          const SizedBox(height: 2),
          Reveal(
            index: 1,
            child: Text('Fresh clothes,\nwithout leaving home',
                style:
                    display(Sz.h1 + 2, w: FontWeight.w700, h: 1.15, ls: -.6)),
          ),
          const SizedBox(height: 14),
          Reveal(index: 2, child: const _BookBar()),
        ]),
      ),
    );
  }
}

/// The white bar under the greeting, like a search bar: tap to book.
class _BookBar extends StatelessWidget {
  const _BookBar();

  @override
  Widget build(BuildContext context) {
    final shop = Live.of(context).shop;
    final words = [
      for (final s in shop?.offered ?? AppShop.defaultServices) s.name
    ];
    return Pressable(
      onTap: () => HomePage.book(context),
      scale: .98,
      child: Container(
        height: Sz.control,
        padding: const EdgeInsets.fromLTRB(14, 0, 5, 0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(Sz.radius - 2),
          border: Border.all(color: kHairline),
        ),
        child: Row(children: [
          const Icon(PhosphorIconsBold.magnifyingGlass,
              size: 18, color: AppColors.body),
          const SizedBox(width: 10),
          Expanded(child: _Rolling(words)),
          Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(children: [
              const Icon(PhosphorIconsFill.moped,
                  size: 16, color: Colors.white),
              const SizedBox(width: 6),
              Text('Book',
                  style: txt(13.5, w: FontWeight.w700, c: Colors.white)),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// "Book Wash & Fold", then "Book Dry Clean"…, one after another, like
/// the search hints in Blinkit.
class _Rolling extends StatefulWidget {
  const _Rolling(this.words);
  final List<String> words;

  @override
  State<_Rolling> createState() => _RollingState();
}

class _RollingState extends State<_Rolling> {
  int _i = 0;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(milliseconds: 2400), (_) {
      if (mounted && widget.words.length > 1) setState(() => _i++);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.words.isEmpty
        ? 'a pickup'
        : '"${widget.words[_i % widget.words.length]}"';
    return Row(children: [
      Text('Book ', style: txt(13.5, w: FontWeight.w500, c: AppColors.body)),
      Expanded(
        child: ClipRect(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 420),
            transitionBuilder: (child, a) {
              final inc = child.key == ValueKey(_i);
              return SlideTransition(
                position: Tween(
                        begin: Offset(0, inc ? 1 : -1), end: Offset.zero)
                    .animate(
                        CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
                child: FadeTransition(opacity: a, child: child),
              );
            },
            layoutBuilder: (cur, prev) => Stack(
                alignment: Alignment.centerLeft,
                children: [...prev, if (cur != null) cur]),
            child: Text(w,
                key: ValueKey(_i),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: txt(13.5, w: FontWeight.w700, c: AppColors.ink)),
          ),
        ),
      ),
    ]);
  }
}

/// Orders on their way, one card each, swiped sideways like rides.
class _LiveOrders extends StatefulWidget {
  const _LiveOrders(this.orders);
  final List<AppOrder> orders;

  @override
  State<_LiveOrders> createState() => _LiveOrdersState();
}

class _LiveOrdersState extends State<_LiveOrders> {
  final _pc = PageController(viewportFraction: 1);
  int _i = 0;

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.orders.take(5).toList();
    if (list.length == 1) return LiveOrderCard(list.first);
    return Column(children: [
      SizedBox(
        height: 168,
        child: PageView.builder(
          controller: _pc,
          itemCount: list.length,
          onPageChanged: (i) => setState(() => _i = i),
          itemBuilder: (_, i) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: LiveOrderCard(list[i]),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var k = 0; k < list.length; k++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: k == _i ? 18 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: k == _i ? AppColors.primary : AppColors.line,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ]),
    ]);
  }
}

/// One live order, like a cab ride in progress: what is happening now, a
/// step bar, the code to read out, and the bill.
class LiveOrderCard extends StatelessWidget {
  const LiveOrderCard(this.o, {super.key});
  final AppOrder o;

  static const _steps = 6;

  String get _line {
    final st = o.stage;
    return switch (st) {
      Stage.placed => 'Waiting for the shop to confirm',
      Stage.confirmed || Stage.pickupOnWay => o.pickupAt == null
          ? (st == Stage.pickupOnWay
              ? 'The delivery boy is coming'
              : 'The shop will come for your clothes')
          : 'Pickup ${dayLabel(o.pickupAt!)}${o.pickupSlot.isNotEmpty ? ', ${o.pickupSlot}' : ''}',
      Stage.pickedUp => 'Your clothes are being cleaned',
      Stage.billed => 'Ready · Bill ${rupees(o.billTotal)}',
      Stage.outForDelivery => 'On the way back to you',
      _ => st.label,
    };
  }

  @override
  Widget build(BuildContext context) {
    final st = o.stage;
    final done = st.index.clamp(0, _steps);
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
              Text(o.what.isEmpty ? 'Laundry pickup' : o.what,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: txt(Sz.small, c: AppColors.body)),
            ]),
          ),
          StatusPill(st.label, st.color),
        ]),
        const SizedBox(height: 14),
        StepBar(done: done, of: _steps, color: st.color),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: Text(_line,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: txt(12.5, w: FontWeight.w600)),
          ),
          if (otp case (final what, final code)) ...[
            Text('${what.replaceAll(' OTP', '')} ',
                style: txt(11.5, c: AppColors.body)),
            Text(code, style: txt(14, w: FontWeight.w800, ls: 2)),
          ] else ...[
            Text('Track',
                style: txt(12.5, w: FontWeight.w700, c: AppColors.primary)),
            const Icon(PhosphorIconsBold.caretRight,
                size: 13, color: AppColors.primary),
          ],
        ]),
      ]),
    );
  }
}

/// Checkpoints joined by dotted lines, like a parcel tracker: done ones
/// are filled with a tick, the rest are grey rings.
class StepBar extends StatelessWidget {
  const StepBar(
      {super.key,
      required this.done,
      required this.of,
      required this.color,
      this.tick = Colors.white,
      this.rest = AppColors.line,
      this.fill = Colors.white});
  final int done;
  final int of;
  final Color color;

  /// The tick in a done checkpoint, the colour of the ones still to come,
  /// and the inside of those.
  final Color tick;
  final Color rest;
  final Color fill;

  @override
  Widget build(BuildContext context) {
    Widget dot(int i) {
      final on = i < done;
      return AnimatedContainer(
        duration: Duration(milliseconds: 300 + i * 80),
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          color: on ? color : fill,
          shape: BoxShape.circle,
          border: Border.all(color: on ? color : rest, width: 1.5),
        ),
        child: Icon(PhosphorIconsBold.check, size: 10, color: on ? tick : rest),
      );
    }

    return Row(children: [
      for (var i = 0; i < of; i++) ...[
        if (i > 0)
          Expanded(
            child: CustomPaint(
              size: const Size.fromHeight(2),
              painter: _Dots(i < done ? color : rest),
            ),
          ),
        dot(i),
      ],
    ]);
  }
}

class _Dots extends CustomPainter {
  _Dots(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final y = size.height / 2;
    for (var x = 4.0; x < size.width - 3; x += 6) {
      canvas.drawLine(Offset(x, y), Offset(x + .1, y), p);
    }
  }

  @override
  bool shouldRepaint(_Dots old) => old.color != color;
}

/// Three slides about how the shop works, turning by themselves.
class _Banners extends StatefulWidget {
  const _Banners();
  @override
  State<_Banners> createState() => _BannersState();
}

class _BannersState extends State<_Banners> {
  final _pc = PageController(viewportFraction: .92);
  Timer? _t;
  int _i = 0;

  static const _slides = [
    (
      title: 'Free pickup & delivery',
      detail: 'From your door to the shop, and back again.',
      artwork: 'pickup',
      color: Color(0xFF0768AA),
    ),
    (
      title: 'Pay after the bill',
      detail: 'Clothes are counted at pickup. No fixed price, no surprises.',
      artwork: 'payment',
      color: Color(0xFF1B212C),
    ),
    (
      title: 'Track every step',
      detail: 'Picked up, cleaning, ready, on the way. All live.',
      artwork: 'tracking',
      color: Color(0xFF13734A),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_pc.hasClients) return;
      _pc.animateToPage((_i + 1) % _slides.length,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        SizedBox(
          height: 124,
          child: OverflowBox(
            maxWidth: MediaQuery.sizeOf(context).width,
            child: PageView.builder(
              controller: _pc,
              itemCount: _slides.length,
              onPageChanged: (i) => setState(() => _i = i),
              itemBuilder: (_, i) {
                final s = _slides[i];
                return AnimatedBuilder(
                  animation: _pc,
                  builder: (context, child) {
                    final p = _pc.position.hasContentDimensions
                        ? (_pc.page ?? 0)
                        : 0.0;
                    final d = (p - i).abs().clamp(0.0, 1.0);
                    return Opacity(opacity: 1 - d * .35, child: child);
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: s.color,
                      borderRadius: BorderRadius.circular(Sz.radius),
                    ),
                    child: Stack(children: [
                      Positioned(
                        right: 0,
                        top: 0,
                        bottom: 0,
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                'assets/banners/${s.artwork}.webp',
                                fit: BoxFit.cover,
                                excludeFromSemantics: true,
                              ),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      s.color,
                                      s.color.withValues(alpha: 0),
                                    ],
                                    stops: const [0, .16],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 112, 10),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(s.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: txt(Sz.h2,
                                      w: FontWeight.w700, c: Colors.white)),
                              const SizedBox(height: 4),
                              Flexible(
                                child: Text(s.detail,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: txt(Sz.small,
                                        w: FontWeight.w500,
                                        c: Colors.white.withValues(alpha: .85),
                                        h: 1.4)),
                              ),
                            ]),
                      ),
                    ]),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var k = 0; k < _slides.length; k++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: k == _i ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: k == _i ? AppColors.ink : AppColors.line,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
        ]),
      ]);
}

/// The shop's services as illustrated booking cards.
class _ServiceGrid extends StatelessWidget {
  const _ServiceGrid(this.shop);
  final AppShop shop;

  @override
  Widget build(BuildContext context) {
    final list = shop.offered;
    return LayoutBuilder(builder: (context, box) {
      const gap = 10.0;
      final cols = box.maxWidth > 520 ? 4 : 3;
      final w = (box.maxWidth - gap * (cols - 1)) / cols;
      return Wrap(spacing: gap, runSpacing: gap, children: [
        for (var i = 0; i < list.length; i++)
          SizedBox(
            width: w,
            child: Reveal(
              index: i,
              child: _ServiceTile(list[i],
                  onTap: () => HomePage.book(context, service: list[i].name)),
            ),
          ),
      ]);
    });
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile(this.s, {required this.onTap});
  final AppService s;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        scale: .95,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(Sz.radius),
            border: Border.all(color: kHairline),
          ),
          child: Stack(children: [
            Positioned.fill(
              child: Image.asset(
                'assets/services/${serviceArtwork(s)}.webp',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                excludeFromSemantics: true,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AspectRatio(aspectRatio: 1.48),
                Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 40),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.fromLTRB(5, 9, 5, 7),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x40FFFFFF), Color(0xF5FFFFFF)],
                    ),
                  ),
                  child: Text(s.name,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: txt(Sz.small, w: FontWeight.w700, h: 1.2)),
                ),
              ],
            ),
          ]),
        ),
      );
}

/// Book, pickup, clean, deliver: four steps joined by a line.
class _Steps extends StatelessWidget {
  const _Steps();

  static const _list = [
    (PhosphorIconsFill.calendarCheck, 'Book'),
    (PhosphorIconsFill.moped, 'Pickup'),
    (PhosphorIconsFill.washingMachine, 'Clean'),
    (PhosphorIconsFill.package, 'Deliver'),
  ];

  @override
  Widget build(BuildContext context) => Panel(
        padding: const EdgeInsets.fromLTRB(8, 14, 8, 12),
        child: Row(children: [
          for (var i = 0; i < _list.length; i++) ...[
            Expanded(
              child: Column(children: [
                IconTile(_list[i].$1, size: 40),
                const SizedBox(height: 6),
                Text(_list[i].$2, style: txt(Sz.small, w: FontWeight.w600)),
              ]),
            ),
            if (i < _list.length - 1)
              const Padding(
                padding: EdgeInsets.only(bottom: 20),
                child: Icon(PhosphorIconsBold.caretRight,
                    size: 14, color: AppColors.faint),
              ),
          ],
        ]),
      );
}

class _ShopLoading extends StatelessWidget {
  const _ShopLoading();
  @override
  Widget build(BuildContext context) => Shimmer(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            height: 132,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          const SizedBox(height: 26),
          const Bone(width: 160, height: 18),
          const SizedBox(height: 14),
          const Row(children: [
            Expanded(child: Bone(height: 100, radius: 24)),
            SizedBox(width: 10),
            Expanded(child: Bone(height: 100, radius: 24)),
            SizedBox(width: 10),
            Expanded(child: Bone(height: 100, radius: 24)),
          ]),
          const SizedBox(height: 18),
          Text('If this stays, choose your shop again from Profile.',
              style: txt(12.5, c: AppColors.body)),
        ]),
      );
}

class _ShopCard extends StatelessWidget {
  const _ShopCard({required this.shop});
  final AppShop shop;

  @override
  Widget build(BuildContext context) => Panel(
        child: Column(children: [
          Row(children: [
            const Logo(size: 44),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(shop.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: txt(Sz.h3, w: FontWeight.w700)),
                    if (shop.area.isNotEmpty || shop.address.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(shop.area.isNotEmpty ? shop.area : shop.address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: txt(Sz.small, c: AppColors.body)),
                    ],
                  ]),
            ),
            if (shop.phone.isNotEmpty)
              CircleBtn(PhosphorIconsFill.phone,
                  size: 40,
                  bg: AppColors.greenSoft,
                  color: AppColors.green,
                  border: false,
                  onTap: () => call(shop.phone)),
          ]),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: (shop.accepting ? AppColors.green : AppColors.red)
                  .withValues(alpha: .07),
              borderRadius: BorderRadius.circular(Sz.radiusSm),
            ),
            child: Row(children: [
              LiveDot(
                  color: shop.accepting ? AppColors.green : AppColors.red,
                  size: 7),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  shop.accepting
                      ? (shop.hours.isNotEmpty
                          ? 'Taking orders · ${shop.hours}'
                          : 'Taking orders now')
                      : 'Not taking orders now',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: txt(12.5,
                      w: FontWeight.w700,
                      c: shop.accepting ? AppColors.green : AppColors.red),
                ),
              ),
            ]),
          ),
        ]),
      );
}

class _Notice extends StatelessWidget {
  const _Notice(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF4E0),
          borderRadius: BorderRadius.circular(Sz.radius),
          border: Border.all(color: const Color(0xFFFFDDAA)),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(PhosphorIconsFill.megaphone,
                color: AppColors.orange, size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
              child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(text, style: txt(Sz.body, w: FontWeight.w600, h: 1.45)),
          )),
        ]),
      );
}

class _SocietyCard extends StatelessWidget {
  const _SocietyCard(this.m);
  final Membership m;
  @override
  Widget build(BuildContext context) => Panel(
        child: Row(children: [
          const IconTile(PhosphorIconsFill.buildings,
              color: AppColors.purple, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Society member', style: txt(12, c: AppColors.body)),
              const SizedBox(height: 2),
              Text(m.label, style: txt(14.5, w: FontWeight.w700)),
            ]),
          ),
          const StatusPill('Pickup at your flat', AppColors.purple),
        ]),
      );
}

/// The big faded line at the end of Home.
class _Footer extends StatelessWidget {
  const _Footer();
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 28, 4, 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Fresh clothes,\nzero effort.',
              style: display(30,
                  w: FontWeight.w700,
                  c: const Color(0xFFC9D2DD),
                  h: 1.05,
                  ls: -1)),
          const SizedBox(height: 10),
          Row(children: [
            const Icon(PhosphorIconsFill.heart,
                size: 14, color: Color(0xFFE5484D)),
            const SizedBox(width: 6),
            Text('Cared for by $kAppName',
                style: txt(12.5, w: FontWeight.w600, c: AppColors.faint)),
          ]),
        ]),
      );
}

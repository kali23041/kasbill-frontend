import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/models.dart';
import '../data/store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'cart.dart';

class ProviderDetailPage extends StatefulWidget {
  const ProviderDetailPage(this.p, {super.key, this.initialTab = 0});
  final Provider p;
  final int initialTab;
  @override
  State<ProviderDetailPage> createState() => _ProviderDetailPageState();
}

class _ProviderDetailPageState extends State<ProviderDetailPage> {
  late int _tab = widget.initialTab;
  int _photo = 0;
  bool _more = false;
  Provider get p => widget.p;

  void _setQty(Service s, int q) {
    final ok = AppState.instance.setQty(p, s, q);
    if (!ok) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Start a new cart?', style: txt(18, w: FontWeight.w700)),
          content: Text(
              'Your cart has items from ${AppState.instance.cartProvider!.name}. Clear it to add from ${p.name}?',
              style: txt(14, c: AppColors.body, h: 1.5)),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx), child: const Text('Keep')),
            FilledButton(
              onPressed: () {
                AppState.instance.clearCart();
                AppState.instance.setQty(p, s, q);
                Navigator.pop(ctx);
              },
              child: const Text('Clear & Add'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        body: ListenableBuilder(
          listenable: AppState.instance,
          builder: (context, _) => CustomScrollView(slivers: [
            SliverAppBar(
              expandedHeight: 300,
              pinned: true,
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              leading: const BackBtn(),
              actions: [
                Padding(
                    padding: const EdgeInsets.all(6),
                    child: FavButton(p, size: 40)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, 6, 12, 6),
                  child: CircleBtn(PhosphorIconsBold.shareNetwork,
                      size: 40,
                      border: false,
                      onTap: () => toast(context, 'Share link copied')),
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Column(children: [
                  Expanded(
                    child: Hero(
                      tag: 'art-${p.id}-250.0',
                      child: ProviderArt(p,
                          radius: 0, variant: _photo, iconSize: 120),
                    ),
                  ),
                  _thumbs(),
                ]),
              ),
            ),
            SliverToBoxAdapter(child: _info()),
            SliverToBoxAdapter(child: _tabs()),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              sliver: SliverList.list(
                  children: switch (_tab) {
                0 => _about(),
                1 => _services(),
                2 => [_gallery()],
                _ => _reviews(),
              }),
            ),
          ]),
        ),
        bottomNavigationBar: ListenableBuilder(
            listenable: AppState.instance, builder: (context, _) => _bar()),
      );

  Widget _thumbs() => Container(
        height: 62,
        color: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: 6,
          separatorBuilder: (_, __) => const SizedBox(width: 6),
          itemBuilder: (_, i) => GestureDetector(
            onTap: () => setState(() => _photo = i),
            child: Container(
              width: 64,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: i == _photo ? AppColors.primary : Colors.transparent,
                    width: 2),
              ),
              child: Stack(fit: StackFit.expand, children: [
                ProviderArt(p, radius: 8, variant: i, iconSize: 22),
                if (i == 5)
                  Container(
                    decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(8)),
                    alignment: Alignment.center,
                    child: Text('+10',
                        style: txt(13, w: FontWeight.w700, c: Colors.white)),
                  ),
              ]),
            ),
          ),
        ),
      );

  Widget _info() => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            if (p.discount > 0)
              Pill('Save ${p.discount}%', icon: PhosphorIconsFill.sealPercent),
            if (p.express) ...[
              const SizedBox(width: 6),
              const Pill('Express',
                  bg: Color(0xFFFFEDE0),
                  fg: AppColors.orange,
                  icon: PhosphorIconsFill.lightning),
            ],
            const Spacer(),
            Rating(p),
          ]),
          const SizedBox(height: 10),
          Text(p.name, style: txt(22, w: FontWeight.w800, ls: -.4)),
          const SizedBox(height: 8),
          Meta(PhosphorIconsBold.mapPin, p.address),
          const SizedBox(height: 5),
          Row(children: [
            Meta(PhosphorIconsBold.clock, '${p.minutes} Min • ${p.km} mi'),
            const SizedBox(width: 14),
            Meta(PhosphorIconsBold.storefront, p.open),
          ]),
        ]),
      );

  Widget _tabs() {
    const labels = ['About', 'Services', 'Gallery', 'Reviews'];
    return Container(
      margin: const EdgeInsets.only(top: 16),
      decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.line))),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: InkWell(
              onTap: () => setState(() => _tab = i),
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Column(children: [
                  Text(labels[i],
                      style: txt(14,
                          w: i == _tab ? FontWeight.w700 : FontWeight.w500,
                          c: i == _tab ? AppColors.primary : AppColors.body)),
                  const SizedBox(height: 10),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    height: 3,
                    width: i == _tab ? 46 : 0,
                    decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(2)),
                  ),
                ]),
              ),
            ),
          ),
      ]),
    );
  }

  List<Widget> _about() => [
        Text('About', style: txt(16, w: FontWeight.w700)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => setState(() => _more = !_more),
          child: Text.rich(
            TextSpan(
                text: _more || p.about.length < 120
                    ? p.about
                    : '${p.about.substring(0, 118)}… ',
                children: [
                  if (p.about.length >= 120)
                    TextSpan(
                        text: _more ? '  Show less' : 'Read more',
                        style: txt(14, w: FontWeight.w700, c: AppColors.primary)
                            .copyWith(decoration: TextDecoration.underline)),
                ]),
            style: txt(14, c: AppColors.body, h: 1.6),
          ),
        ),
        const SizedBox(height: 20),
        Text('Service Provider', style: txt(16, w: FontWeight.w700)),
        const SizedBox(height: 10),
        Row(children: [
          Stack(children: [
            Avatar(p.manager, size: 48, color: p.tint),
            const Positioned(
              right: 0,
              bottom: 0,
              child: CircleAvatar(
                radius: 8,
                backgroundColor: Colors.white,
                child: Icon(PhosphorIconsFill.sealCheck,
                    size: 15, color: AppColors.primary),
              ),
            ),
          ]),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.manager, style: txt(15, w: FontWeight.w700)),
              Text('Manager', style: txt(12.5, c: AppColors.body)),
            ]),
          ),
          CircleBtn(PhosphorIconsBold.chatCircleDots,
              size: 42, onTap: () => toast(context, 'Chat with ${p.manager}')),
          const SizedBox(width: 8),
          CircleBtn(PhosphorIconsBold.phone,
              size: 42, onTap: () => toast(context, 'Calling ${p.name}…')),
        ]),
        const SizedBox(height: 20),
        Text('Why customers love it', style: txt(16, w: FontWeight.w700)),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.6,
          children: const [
            _Perk(PhosphorIconsDuotone.leaf, 'Eco detergents'),
            _Perk(PhosphorIconsDuotone.truck, 'Free pickup'),
            _Perk(PhosphorIconsDuotone.shieldCheck, 'Damage cover'),
            _Perk(PhosphorIconsDuotone.timer, '24h turnaround'),
          ],
        ),
        const SizedBox(height: 20),
        Text('Location', style: txt(16, w: FontWeight.w700)),
        const SizedBox(height: 10),
        Container(
          height: 140,
          decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(18)),
          child: Stack(children: [
            CustomPaint(size: Size.infinite, painter: _MapGrid()),
            const Center(
                child: Icon(PhosphorIconsFill.mapPin,
                    size: 44, color: AppColors.primary)),
            Positioned(
              left: 12,
              bottom: 12,
              right: 12,
              child: Text(p.address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: txt(12.5, w: FontWeight.w600)),
            ),
          ]),
        ),
      ];

  List<Widget> _services() {
    final groups = <String, List<Service>>{};
    for (final s in p.services) {
      groups.putIfAbsent(s.category, () => []).add(s);
    }
    return [
      for (final e in groups.entries) ...[
        Padding(
          padding: const EdgeInsets.only(bottom: 10, top: 4),
          child: Row(children: [
            Icon(categoryById(e.key).icon,
                size: 18, color: categoryById(e.key).color),
            const SizedBox(width: 8),
            Text(categoryById(e.key).name, style: txt(16, w: FontWeight.w700)),
          ]),
        ),
        for (final s in e.value)
          Panel(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                    color: categoryById(s.category).color.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(14)),
                child: Icon(categoryById(s.category).icon,
                    color: categoryById(s.category).color, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.name, style: txt(14.5, w: FontWeight.w700)),
                      if (s.desc.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(s.desc, style: txt(12, c: AppColors.body)),
                      ],
                      const SizedBox(height: 4),
                      Text.rich(TextSpan(
                          text: money(s.price),
                          style:
                              txt(14, w: FontWeight.w800, c: AppColors.primary),
                          children: [
                            TextSpan(
                                text: ' /${s.unit}',
                                style: txt(12, c: AppColors.body)),
                          ])),
                    ]),
              ),
              QtyStepper(
                  qty: AppState.instance.qtyOf(s),
                  onChanged: (q) => _setQty(s, q)),
            ]),
          ),
        const SizedBox(height: 8),
      ],
    ];
  }

  Widget _gallery() => GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 12,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, mainAxisSpacing: 8, crossAxisSpacing: 8),
        itemBuilder: (_, i) =>
            ProviderArt(p, radius: 14, variant: i, iconSize: 34),
      );

  List<Widget> _reviews() => [
        Panel(
          child: Row(children: [
            Column(children: [
              Text('${p.rating}', style: txt(40, w: FontWeight.w800, h: 1)),
              const SizedBox(height: 6),
              Row(children: [
                for (var i = 0; i < 5; i++)
                  Icon(
                      i < p.rating.round()
                          ? PhosphorIconsFill.star
                          : PhosphorIconsBold.star,
                      size: 14,
                      color: AppColors.star),
              ]),
              const SizedBox(height: 4),
              Text('${p.reviews} reviews', style: txt(12, c: AppColors.body)),
            ]),
            const SizedBox(width: 20),
            Expanded(
              child: Column(children: [
                for (final (n, v) in [
                  (5, .78),
                  (4, .15),
                  (3, .04),
                  (2, .02),
                  (1, .01)
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2.5),
                    child: Row(children: [
                      Text('$n', style: txt(12, w: FontWeight.w600)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                              value: v,
                              minHeight: 6,
                              color: AppColors.star,
                              backgroundColor: AppColors.line),
                        ),
                      ),
                    ]),
                  ),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        for (final r in reviews)
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Avatar(r.name, size: 38, color: AppColors.purple),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.name, style: txt(14, w: FontWeight.w700)),
                        Text(r.ago, style: txt(11.5, c: AppColors.faint)),
                      ]),
                ),
                const Icon(PhosphorIconsFill.star,
                    size: 14, color: AppColors.star),
                const SizedBox(width: 3),
                Text('${r.rating}', style: txt(13, w: FontWeight.w700)),
              ]),
              const SizedBox(height: 8),
              Text(r.text, style: txt(13.5, c: AppColors.body, h: 1.55)),
            ]),
          ),
      ];

  Widget _bar() {
    final s = AppState.instance;
    final mine = s.cartProvider?.id == p.id && s.cartCount > 0;
    return BottomBar(
      child: Row(children: [
        Expanded(
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(mine ? '${s.cartCount} items' : 'Price',
                    style: txt(12.5, c: AppColors.body)),
                const SizedBox(height: 2),
                mine
                    ? Text(money(s.subtotal),
                        style:
                            txt(19, w: FontWeight.w800, c: AppColors.primary))
                    : Text.rich(TextSpan(
                        text:
                            '${money(p.minPrice)}-${p.maxPrice.toStringAsFixed(2)}',
                        style:
                            txt(19, w: FontWeight.w800, c: AppColors.primary),
                        children: [
                          TextSpan(
                              text: ' /pcs', style: txt(12, c: AppColors.body))
                        ],
                      )),
              ]),
        ),
        PrimaryButton(mine ? 'View Cart' : 'Book Now',
            expand: false,
            icon: mine ? PhosphorIconsBold.basket : null,
            onTap: () => mine
                ? push(context, const CartPage(standalone: true))
                : setState(() => _tab = 1)),
      ]),
    );
  }
}

class _Perk extends StatelessWidget {
  const _Perk(this.icon, this.label);
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
            color: AppColors.bg, borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: txt(12.5, w: FontWeight.w600))),
        ]),
      );
}

class _MapGrid extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 10;
    final minor = Paint()
      ..color = Colors.white.withValues(alpha: .6)
      ..strokeWidth = 4;
    for (var x = 20.0; x < size.width; x += 70) {
      canvas.drawLine(Offset(x, 0), Offset(x + 30, size.height), minor);
    }
    for (var y = 25.0; y < size.height; y += 45) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y - 10), minor);
    }
    canvas.drawLine(Offset(0, size.height * .65),
        Offset(size.width, size.height * .35), road);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

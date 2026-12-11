import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/models.dart';
import '../data/store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'explore.dart';
import 'orders.dart';
import 'profile.dart';
import 'shell.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: s,
          builder: (context, _) {
            final active = s.orders.where((o) => o.active).toList();
            return ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                _Header(s),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: SearchBarButton(
                      onTap: () => push(context, const SearchPage())),
                ),
                if (active.isNotEmpty) _ActiveOrder(active.first),
                SectionHeader('Exclusive Offers',
                    onAction: () => push(context, const OffersPage())),
                const _Offers(),
                SectionHeader('Explore Categories',
                    onAction: () => Shell.tab.value = 1),
                SizedBox(
                  height: 46,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (_, i) => CategoryChip(categories[i],
                        selected: i == 0,
                        onTap: () =>
                            push(context, CategoryPage(categories[i]))),
                  ),
                ),
                SectionHeader('Popular Service Providers',
                    onAction: () => Shell.tab.value = 1),
                SizedBox(
                  height: 252,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: providers.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 14),
                    itemBuilder: (_, i) => ProviderCard(providers[i]),
                  ),
                ),
                const SectionHeader('How It Works', onAction: null),
                const _HowItWorks(),
                SectionHeader('Nearby Laundries',
                    onAction: () => Shell.tab.value = 1),
                for (final p in [
                  ...providers
                ]..sort((a, b) => a.km.compareTo(b.km)))
                  Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                      child: ProviderTile(p)),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.s);
  final AppState s;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        child: Row(children: [
          GestureDetector(
              onTap: () => Shell.tab.value = 4,
              child: Avatar(s.userName, size: 46)),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () => push(context, const AddressesPage()),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Location', style: txt(12, c: AppColors.body)),
                    const SizedBox(height: 2),
                    Row(children: [
                      const Icon(PhosphorIconsFill.mapPin,
                          size: 16, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Flexible(
                          child: Text(s.city,
                              overflow: TextOverflow.ellipsis,
                              style: txt(15, w: FontWeight.w700))),
                      const Icon(PhosphorIconsBold.caretDown, size: 14),
                    ]),
                  ]),
            ),
          ),
          CircleBtn(PhosphorIconsBold.bell,
              badge: true,
              onTap: () => push(context, const NotificationsPage())),
        ]),
      );
}

class SearchBarButton extends StatelessWidget {
  const SearchBarButton({super.key, required this.onTap, this.onFilter});
  final VoidCallback onTap;
  final VoidCallback? onFilter;
  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: AppColors.line),
              ),
              child: Row(children: [
                const Icon(PhosphorIconsBold.magnifyingGlass,
                    size: 20, color: AppColors.body),
                const SizedBox(width: 10),
                Text('Search laundry, service…',
                    style: txt(14, c: AppColors.faint)),
              ]),
            ),
          ),
        ),
        const SizedBox(width: 10),
        CircleBtn(PhosphorIconsBold.slidersHorizontal,
            size: 52,
            bg: AppColors.primary,
            color: Colors.white,
            border: false,
            onTap: onFilter ?? () => showFilterSheet(context)),
      ]);
}

class CategoryChip extends StatelessWidget {
  const CategoryChip(this.c, {super.key, this.selected = false, this.onTap});
  final Category c;
  final bool selected;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Material(
        color: selected ? AppColors.primary : Colors.white,
        shape: StadiumBorder(
            side: BorderSide(
                color: selected ? AppColors.primary : AppColors.line)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 16, 6),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: .2)
                      : c.color.withValues(alpha: .12),
                  shape: BoxShape.circle,
                ),
                child: Icon(c.icon,
                    size: 16, color: selected ? Colors.white : c.color),
              ),
              const SizedBox(width: 8),
              Text(c.name,
                  style: txt(13.5,
                      w: FontWeight.w600,
                      c: selected ? Colors.white : AppColors.ink)),
            ]),
          ),
        ),
      );
}

class _Offers extends StatefulWidget {
  const _Offers();
  @override
  State<_Offers> createState() => _OffersState();
}

class _OffersState extends State<_Offers> {
  final _pc = PageController(viewportFraction: .9);
  int _i = 0;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_pc.hasClients) return;
      _pc.animateToPage((_i + 1) % offers.length,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic);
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
          height: 160,
          child: PageView.builder(
            controller: _pc,
            itemCount: offers.length,
            onPageChanged: (i) => setState(() => _i = i),
            itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: OfferCard(offers[i])),
          ),
        ),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var k = 0; k < offers.length; k++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: k == _i ? 18 : 7,
              height: 7,
              decoration: BoxDecoration(
                  color: k == _i ? AppColors.primary : AppColors.line,
                  borderRadius: BorderRadius.circular(4)),
            ),
        ]),
      ]);
}

class OfferCard extends StatelessWidget {
  const OfferCard(this.o, {super.key});
  final Offer o;
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
              colors: o.colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          boxShadow: [
            BoxShadow(
                color: o.colors.first.withValues(alpha: .3),
                blurRadius: 18,
                offset: const Offset(0, 8))
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(children: [
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: .1)),
            ),
          ),
          Positioned(
            right: 8,
            bottom: -6,
            child: Icon(PhosphorIconsDuotone.washingMachine,
                size: 130, color: Colors.white.withValues(alpha: .95)),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .2),
                    borderRadius: BorderRadius.circular(12)),
                child: Text(o.tag,
                    style: txt(11, w: FontWeight.w700, c: Colors.white)),
              ),
              const SizedBox(height: 8),
              Text(o.title,
                  style: txt(18,
                      w: FontWeight.w700,
                      c: Colors.white,
                      style: FontStyle.italic)),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('Up to ', style: txt(13, c: Colors.white70)),
                Text('${o.percent}%',
                    style:
                        txt(32, w: FontWeight.w800, c: Colors.white, h: 1.1)),
              ]),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: o.code));
                  toast(
                      context, 'Code ${o.code} copied. Apply it at checkout.');
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                      color: AppColors.ink,
                      borderRadius: BorderRadius.circular(20)),
                  child: Text('Book Now',
                      style: txt(12, w: FontWeight.w700, c: Colors.white)),
                ),
              ),
            ]),
          ),
        ]),
      );
}

class _ActiveOrder extends StatelessWidget {
  const _ActiveOrder(this.o);
  final Order o;
  @override
  Widget build(BuildContext context) {
    final steps =
        OrderStatus.values.where((s) => s != OrderStatus.cancelled).toList();
    final progress = (steps.indexOf(o.status) + 1) / steps.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Panel(
        onTap: () => push(context, OrderTrackingPage(o)),
        child: Column(children: [
          Row(children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(14)),
              child: Icon(o.status.icon, color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(o.status.label, style: txt(15, w: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text('#${o.id} • ${o.provider.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: txt(12.5, c: AppColors.body)),
                  ]),
            ),
            Text('Track',
                style: txt(13, w: FontWeight.w700, c: AppColors.primary)),
            const Icon(PhosphorIconsBold.caretRight,
                size: 14, color: AppColors.primary),
          ]),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: AppColors.line,
                color: AppColors.primary),
          ),
        ]),
      ),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();
  @override
  Widget build(BuildContext context) {
    const steps = [
      (PhosphorIconsDuotone.calendarCheck, 'Schedule', 'Pick a time'),
      (PhosphorIconsDuotone.truck, 'Pickup', 'We collect'),
      (PhosphorIconsDuotone.washingMachine, 'Clean', 'Expert care'),
      (PhosphorIconsDuotone.package, 'Deliver', 'At your door'),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(children: [
        for (var i = 0; i < steps.length; i++) ...[
          Expanded(
            child: Column(children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(18)),
                child: Icon(steps[i].$1, color: AppColors.primary, size: 28),
              ),
              const SizedBox(height: 8),
              Text(steps[i].$2, style: txt(13, w: FontWeight.w700)),
              Text(steps[i].$3, style: txt(11, c: AppColors.body)),
            ]),
          ),
          if (i < steps.length - 1)
            const Padding(
              padding: EdgeInsets.only(bottom: 34),
              child: Icon(PhosphorIconsBold.caretRight,
                  size: 12, color: AppColors.faint),
            ),
        ],
      ]),
    );
  }
}

class OffersPage extends StatelessWidget {
  const OffersPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            leading: const BackBtn(), title: const Text('Offers & Coupons')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          for (final o in offers) ...[
            SizedBox(height: 160, child: OfferCard(o)),
            const SizedBox(height: 10),
            Panel(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(children: [
                const Icon(PhosphorIconsBold.ticket,
                    color: AppColors.primary, size: 20),
                const SizedBox(width: 10),
                Text(o.code, style: txt(15, w: FontWeight.w800, ls: 1.2)),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: o.code));
                    toast(context, 'Copied ${o.code}');
                  },
                  child: Text('Copy',
                      style:
                          txt(13.5, w: FontWeight.w700, c: AppColors.primary)),
                ),
              ]),
            ),
            const SizedBox(height: 22),
          ],
        ]),
      );
}

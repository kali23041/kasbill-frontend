import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/models.dart';
import '../data/store.dart';
import '../screens/provider_detail.dart';
import '../app/motion.dart';
import '../theme.dart';

Future<T?> push<T>(BuildContext context, Widget page) =>
    Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => page));

void toast(BuildContext context, String msg) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(msg)));

class PrimaryButton extends StatelessWidget {
  const PrimaryButton(this.label,
      {super.key,
      this.onTap,
      this.icon,
      this.expand = true,
      this.loading = false,
      this.trailing});
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool expand;
  final bool loading;

  /// On the right end, like an arrow.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final on = onTap != null && !loading;
    return Pressable(
      onTap: on ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: Sz.control,
        width: expand ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: on || loading ? AppColors.ink : const Color(0xFFC5CDD8),
          borderRadius: BorderRadius.circular(Sz.radius - 2),
        ),
        child: loading
            ? const Center(
                child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.2, color: Colors.white)))
            : Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: trailing == null
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.spaceBetween,
                children: [
                    Flexible(
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        if (icon != null) ...[
                          Icon(icon, size: 18, color: Colors.white),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Text(label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: txt(Sz.h3,
                                  w: FontWeight.w700, c: Colors.white)),
                        ),
                      ]),
                    ),
                    if (trailing != null) trailing!,
                  ]),
      ),
    );
  }
}

class GhostButton extends StatelessWidget {
  const GhostButton(this.label,
      {super.key, this.onTap, this.icon, this.color = AppColors.ink});
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: Container(
          height: Sz.control,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(Sz.radius - 2),
            border: Border.all(
                color: color == AppColors.ink || color == AppColors.primary
                    ? kHairline
                    : color.withValues(alpha: .3)),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
            ],
            Text(label, style: txt(Sz.body + .5, w: FontWeight.w700, c: color)),
          ]),
        ),
      );
}

class CircleBtn extends StatelessWidget {
  const CircleBtn(this.icon,
      {super.key,
      this.onTap,
      this.size = 40,
      this.bg = Colors.white,
      this.color = AppColors.ink,
      this.border = true,
      this.badge = false});
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color bg;
  final Color color;
  final bool border;
  final bool badge;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        scale: .9,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
            border: border ? Border.all(color: kHairline) : null,
          ),
          child: Stack(alignment: Alignment.center, children: [
            Icon(icon, size: size * .44, color: color),
            if (badge)
              Positioned(
                top: size * .2,
                right: size * .22,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                      color: AppColors.red,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5)),
                ),
              ),
          ]),
        ),
      );
}

class BackBtn extends StatelessWidget {
  const BackBtn({super.key, this.light = false});

  /// On a coloured background: see-through white.
  final bool light;
  @override
  Widget build(BuildContext context) => Center(
        child: CircleBtn(Icons.arrow_back_rounded,
            size: 40,
            bg: light ? AppColors.onHeaderFill : Colors.white,
            color: light ? Colors.white : AppColors.ink,
            border: !light,
            onTap: () => Navigator.maybePop(context)),
      );
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title,
      {super.key, this.action = 'See All', this.onAction});
  final String title;
  final String action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
        child: Row(children: [
          Expanded(child: Text(title, style: txt(18, w: FontWeight.w700))),
          if (onAction != null)
            GestureDetector(
              onTap: onAction,
              child: Text(action,
                  style: txt(13, w: FontWeight.w600, c: AppColors.primary)),
            ),
        ]),
      );
}

/// Illustrated stand-in for a shop photo: tinted gradient, bubbles and a
/// washing machine. Keeps the app fully offline with no stock images.
class ProviderArt extends StatelessWidget {
  const ProviderArt(this.provider,
      {super.key, this.radius = 18, this.variant = 0, this.iconSize = 64});
  final Provider provider;
  final double radius;
  final int variant;
  final double iconSize;

  static const _icons = [
    PhosphorIconsDuotone.washingMachine,
    PhosphorIconsDuotone.tShirt,
    PhosphorIconsDuotone.coatHanger,
    PhosphorIconsDuotone.basket,
    PhosphorIconsDuotone.sneaker,
    PhosphorIconsDuotone.drop,
  ];

  @override
  Widget build(BuildContext context) {
    final c = provider.tint;
    final hsl = HSLColor.fromColor(c);
    final light =
        hsl.withLightness((hsl.lightness + .32).clamp(0, .95)).toColor();
    final icon = _icons[(provider.id.hashCode.abs() + variant) % _icons.length];
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [light, c.withValues(alpha: .9)],
          ),
        ),
        child: LayoutBuilder(builder: (context, b) {
          final w = b.maxWidth, h = b.maxHeight;
          Widget bubble(double x, double y, double r, double o) => Positioned(
                left: x * w - r,
                top: y * h - r,
                child: Container(
                  width: r * 2,
                  height: r * 2,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: o * .25),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: o * .7),
                        width: 1.2),
                  ),
                ),
              );
          return Stack(children: [
            Positioned(
              right: -w * .12,
              bottom: -h * .2,
              child: Container(
                width: w * .7,
                height: w * .7,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: .12)),
              ),
            ),
            bubble(.18, .25, 10, .9),
            bubble(.3, .7, 6, .7),
            bubble(.82, .2, 14, .8),
            bubble(.12, .82, 16, .5),
            bubble(.62, .12, 5, .9),
            Center(child: Icon(icon, size: iconSize, color: Colors.white)),
          ]);
        }),
      ),
    );
  }
}

class Rating extends StatelessWidget {
  const Rating(this.p, {super.key, this.size = 13});
  final Provider p;
  final double size;
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(PhosphorIconsFill.star, size: size + 2, color: AppColors.star),
        const SizedBox(width: 3),
        Text('${p.rating}', style: txt(size, w: FontWeight.w700)),
        Text(' (${_k(p.reviews)})', style: txt(size, c: AppColors.body)),
      ]);
  static String _k(int n) =>
      n >= 1000 ? '${(n / 1000).toStringAsFixed(1)}K' : '$n';
}

class Pill extends StatelessWidget {
  const Pill(this.label,
      {super.key,
      this.bg = AppColors.greenSoft,
      this.fg = AppColors.green,
      this.icon});
  final String label;
  final Color bg;
  final Color fg;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4)
          ],
          Text(label, style: txt(11.5, w: FontWeight.w700, c: fg)),
        ]),
      );
}

class FavButton extends StatelessWidget {
  const FavButton(this.p, {super.key, this.size = 34});
  final Provider p;
  final double size;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          final on = AppState.instance.isFav(p.id);
          return CircleBtn(
            on ? PhosphorIconsFill.heart : PhosphorIconsBold.heart,
            size: size,
            border: false,
            color: on ? AppColors.red : AppColors.ink,
            onTap: () {
              HapticFeedback.lightImpact();
              AppState.instance.toggleFav(p.id);
            },
          );
        },
      );
}

class Meta extends StatelessWidget {
  const Meta(this.icon, this.text, {super.key});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: AppColors.body),
        const SizedBox(width: 4),
        Flexible(
            child: Text(text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: txt(12.5, c: AppColors.body))),
      ]);
}

/// Big card used on Home / Favorites.
class ProviderCard extends StatelessWidget {
  const ProviderCard(this.p, {super.key, this.width = 250});
  final Provider p;
  final double? width;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => push(context, ProviderDetailPage(p)),
        child: Container(
          width: width,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.line),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x0A0F1B3D),
                  blurRadius: 16,
                  offset: Offset(0, 6))
            ],
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
              height: 130,
              child: Stack(children: [
                Positioned.fill(
                    child:
                        Hero(tag: 'art-${p.id}-$width', child: ProviderArt(p))),
                Positioned(top: 8, right: 8, child: FavButton(p)),
                if (p.discount > 0)
                  Positioned(
                      top: 10,
                      left: 10,
                      child: Pill('Save ${p.discount}%',
                          bg: Colors.white,
                          fg: AppColors.green,
                          icon: PhosphorIconsFill.sealPercent)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 10, 6, 4),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                          child: Text(p.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: txt(15, w: FontWeight.w700))),
                      Rating(p, size: 12),
                    ]),
                    const SizedBox(height: 6),
                    Meta(PhosphorIconsBold.mapPin, p.address),
                    const SizedBox(height: 4),
                    Row(children: [
                      Meta(PhosphorIconsBold.clock,
                          '${p.minutes} Min • ${p.km} mi'),
                      const Spacer(),
                      Text('from ${money(p.minPrice)}',
                          style: txt(12.5,
                              w: FontWeight.w700, c: AppColors.primary)),
                    ]),
                  ]),
            ),
          ]),
        ),
      );
}

/// Compact row used in lists (Explore, Search).
class ProviderTile extends StatelessWidget {
  const ProviderTile(this.p, {super.key});
  final Provider p;
  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => push(context, ProviderDetailPage(p)),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(children: [
            SizedBox(
                width: 92,
                height: 92,
                child: ProviderArt(p, radius: 14, iconSize: 38)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      if (p.discount > 0) Pill('Save ${p.discount}%'),
                      if (p.express) ...[
                        if (p.discount > 0) const SizedBox(width: 6),
                        const Pill('Express',
                            bg: Color(0xFFFFEDE0),
                            fg: AppColors.orange,
                            icon: PhosphorIconsFill.lightning),
                      ],
                    ]),
                    if (p.discount > 0 || p.express) const SizedBox(height: 6),
                    Text(p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: txt(15, w: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Meta(PhosphorIconsBold.mapPin, p.address),
                    const SizedBox(height: 6),
                    Row(children: [
                      Rating(p, size: 12),
                      const SizedBox(width: 10),
                      Meta(PhosphorIconsBold.clock, '${p.minutes} min'),
                    ]),
                  ]),
            ),
            FavButton(p, size: 32),
          ]),
        ),
      );
}

class QtyStepper extends StatelessWidget {
  const QtyStepper({super.key, required this.qty, required this.onChanged});
  final int qty;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    if (qty == 0) {
      return SizedBox(
        height: 34,
        child: OutlinedButton(
          onPressed: () => onChanged(1),
          style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              shape: const StadiumBorder(),
              side: const BorderSide(color: AppColors.primary)),
          child: Text('Add',
              style: txt(13, w: FontWeight.w700, c: AppColors.primary)),
        ),
      );
    }
    Widget b(IconData i, int d) => InkWell(
          customBorder: const CircleBorder(),
          onTap: () {
            HapticFeedback.selectionClick();
            onChanged(qty + d);
          },
          child: Padding(
              padding: const EdgeInsets.all(7),
              child: Icon(i, size: 15, color: Colors.white)),
        );
    return Container(
      height: 34,
      decoration: const ShapeDecoration(
          color: AppColors.primary, shape: StadiumBorder()),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        b(PhosphorIconsBold.minus, -1),
        SizedBox(
            width: 22,
            child: Text('$qty',
                textAlign: TextAlign.center,
                style: txt(14, w: FontWeight.w700, c: Colors.white))),
        b(PhosphorIconsBold.plus, 1),
      ]),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState(
      {super.key,
      this.icon,
      this.artwork,
      required this.title,
      required this.body,
      this.action,
      this.onAction})
      : assert(icon != null || artwork != null);
  final IconData? icon;
  final String? artwork;
  final String title;
  final String body;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Reveal(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (artwork case final image?)
                Image.asset(
                  image,
                  width: 148,
                  height: 148,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                )
              else
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: kHairline),
                  ),
                  child: Icon(icon, size: 32, color: AppColors.primary),
                ),
              const SizedBox(height: 16),
              Text(title,
                  textAlign: TextAlign.center,
                  style: txt(Sz.h2, w: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(body,
                  textAlign: TextAlign.center,
                  style: txt(Sz.body, c: AppColors.body, h: 1.5)),
              if (action != null) ...[
                const SizedBox(height: 18),
                PrimaryButton(action!, onTap: onAction, expand: false),
              ],
            ]),
          ),
        ),
      );
}

class Avatar extends StatelessWidget {
  const Avatar(this.name,
      {super.key, this.size = 44, this.color = AppColors.primary});
  final String name;
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final initials = name
        .split(' ')
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0])
        .join();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
      child: Text(initials,
          style: txt(size * .34, w: FontWeight.w700, c: Colors.white)),
    );
  }
}

/// The Friends Laundry logo: the hanger and collar on sky blue, as in the
/// billing app.
class Logo extends StatelessWidget {
  const Logo({super.key, this.size = 56, this.ring = false});
  final double size;

  /// A thin white ring, for the logo on blue.
  final bool ring;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.sky,
          borderRadius: BorderRadius.circular(size * .3),
          border: ring
              ? Border.all(
                  color: Colors.white.withValues(alpha: .55), width: 1.5)
              : null,
        ),
        child: Image.asset('assets/brand/logo.png',
            width: size,
            height: size,
            fit: BoxFit.cover,
            semanticLabel: kAppName),
      );
}

/// White card with a hairline border, used for grouped content. Shrinks a
/// little when tapped.
class Panel extends StatelessWidget {
  const Panel(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(14),
      this.margin,
      this.onTap,
      this.selected = false,
      this.color});
  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets? margin;
  final VoidCallback? onTap;
  final bool selected;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final card = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(Sz.radius),
        border: Border.all(
            color: selected ? AppColors.ink : kHairline,
            width: selected ? 1.4 : 1),
      ),
      child: child,
    );
    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: onTap == null
          ? card
          : Pressable(onTap: onTap, scale: .98, child: card),
    );
  }
}

/// Sticky bottom bar with a white background and safe-area padding.
class BottomBar extends StatelessWidget {
  const BottomBar({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.fromLTRB(
            Sz.pad, 10, Sz.pad, 10 + MediaQuery.paddingOf(context).bottom),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: kHairline)),
        ),
        child: child,
      );
}

class SummaryRow extends StatelessWidget {
  const SummaryRow(this.label, this.value,
      {super.key, this.bold = false, this.color});
  final String label;
  final String value;
  final bool bold;
  final Color? color;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Expanded(
              child: Text(label,
                  style: txt(bold ? Sz.h3 : Sz.body,
                      w: bold ? FontWeight.w700 : FontWeight.w500,
                      c: bold ? AppColors.ink : AppColors.body))),
          Text(value,
              style: txt(bold ? Sz.h2 : Sz.body,
                  w: bold ? FontWeight.w800 : FontWeight.w600,
                  c: color ?? AppColors.ink)),
        ]),
      );
}

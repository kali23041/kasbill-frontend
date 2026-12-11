import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';

/// Shrinks a little under the finger and springs back, like the buttons in
/// Blinkit or Uber. Gives a light tap on the phone too.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = .965,
    this.haptic = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final bool haptic;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 110),
    reverseDuration: const Duration(milliseconds: 260),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  bool get _on => widget.onTap != null || widget.onLongPress != null;

  @override
  Widget build(BuildContext context) {
    final scale = Tween(begin: 1.0, end: widget.scale).animate(CurvedAnimation(
        parent: _c, curve: Curves.easeOut, reverseCurve: Curves.easeOutBack));
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _on ? (_) => _c.forward() : null,
      onTapCancel: _on ? () => _c.reverse() : null,
      onTapUp: _on ? (_) => _c.reverse() : null,
      onLongPress: widget.onLongPress,
      onTap: widget.onTap == null
          ? null
          : () {
              if (widget.haptic) HapticFeedback.lightImpact();
              widget.onTap!();
            },
      child: ScaleTransition(scale: scale, child: widget.child),
    );
  }
}

/// Fades and slides its child up once, after [index] × [step]: lists come
/// in one row after another.
class Reveal extends StatefulWidget {
  const Reveal({
    super.key,
    required this.child,
    this.index = 0,
    this.step = const Duration(milliseconds: 55),
    this.offset = 12,
    this.duration = const Duration(milliseconds: 520),
  });

  final Widget child;
  final int index;
  final Duration step;
  final double offset;
  final Duration duration;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: widget.duration);

  @override
  void initState() {
    super.initState();
    final wait = widget.step * math.min(widget.index, 10);
    if (wait == Duration.zero) {
      _c.forward();
    } else {
      Future<void>.delayed(wait, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    return AnimatedBuilder(
      animation: curve,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: curve.value,
        child: Transform.translate(
          offset: Offset(0, widget.offset * (1 - curve.value)),
          child: child,
        ),
      ),
    );
  }
}

/// A grey block with light running across it, standing in while data loads.
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child});
  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1300))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (context, child) => ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (r) {
            final x = -1.5 + 3 * _c.value;
            return LinearGradient(
              begin: Alignment(x - 1, -.3),
              end: Alignment(x + 1, .3),
              colors: const [
                Color(0xFFE6EDF4),
                Color(0xFFF7FAFD),
                Color(0xFFE6EDF4),
              ],
              stops: const [.3, .5, .7],
            ).createShader(r);
          },
          child: child,
        ),
      );
}

/// One grey shape inside a [Shimmer].
class Bone extends StatelessWidget {
  const Bone({super.key, this.width, this.height = 14, this.radius = 8});
  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: const Color(0xFFE6EDF4),
          borderRadius: BorderRadius.circular(radius),
        ),
      );
}

/// Cards that stand in for a list still loading.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 4, this.padding});
  final int count;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) => Shimmer(
        child: ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          padding: padding ?? const EdgeInsets.fromLTRB(16, 12, 16, 20),
          itemCount: count,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, __) => Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Row(children: [
              Bone(width: 48, height: 48, radius: 16),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Bone(width: 140, height: 15),
                      SizedBox(height: 10),
                      Bone(height: 11),
                      SizedBox(height: 6),
                      Bone(width: 90, height: 11),
                    ]),
              ),
            ]),
          ),
        ),
      );
}

/// A dot that keeps pulsing outwards: something is live right now.
class LiveDot extends StatefulWidget {
  const LiveDot({super.key, this.color = AppColors.green, this.size = 8});
  final Color color;
  final double size;

  @override
  State<LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<LiveDot> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1400))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return SizedBox(
      width: s * 2.6,
      height: s * 2.6,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Stack(alignment: Alignment.center, children: [
          Container(
            width: s + s * 1.6 * _c.value,
            height: s + s * 1.6 * _c.value,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.color.withValues(alpha: .35 * (1 - _c.value)),
            ),
          ),
          Container(
            width: s,
            height: s,
            decoration:
                BoxDecoration(shape: BoxShape.circle, color: widget.color),
          ),
        ]),
      ),
    );
  }
}

/// Counts up to [value] the first time, then slides between values.
class CountUp extends StatelessWidget {
  const CountUp(this.value,
      {super.key, required this.style, this.format, this.prefix = ''});
  final double value;
  final TextStyle style;
  final String Function(double)? format;
  final String prefix;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => Text(
            '$prefix${format?.call(v) ?? v.round().toString()}',
            style: style),
      );
}

/// Once the coloured top of a page scrolls away, a plain strip covers the
/// status bar and its icons turn dark, so the time and battery stay
/// readable over the light page.
class StatusScrim extends StatefulWidget {
  const StatusScrim({super.key, required this.child, this.after = 160});

  /// A scroll view.
  final Widget child;

  /// How far to scroll before the strip shows.
  final double after;

  @override
  State<StatusScrim> createState() => _StatusScrimState();
}

class _StatusScrimState extends State<StatusScrim> {
  bool _on = false;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Stack(children: [
      NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.depth == 0 && n.metrics.axis == Axis.vertical) {
            final on = n.metrics.pixels > widget.after;
            if (on != _on) setState(() => _on = on);
          }
          return false;
        },
        child: widget.child,
      ),
      if (_on)
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: top,
          child: const AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.dark,
              statusBarBrightness: Brightness.light,
            ),
            child: ColoredBox(color: AppColors.surface),
          ),
        ),
    ]);
  }
}

/// A page that slides in from the right and can be swiped back, the same
/// on Android and iPhone.
Route<T> slideRoute<T>(Widget page) => PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 380),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, a, b, child) {
        final inCurve = CurvedAnimation(
            parent: a,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic);
        return SlideTransition(
          position: Tween(begin: const Offset(1, 0), end: Offset.zero)
              .animate(inCurve),
          child: SlideTransition(
            position: Tween(begin: Offset.zero, end: const Offset(-.25, 0))
                .animate(CurvedAnimation(parent: b, curve: Curves.easeOut)),
            child: child,
          ),
        );
      },
    );

/// A page that rises from the bottom, for booking and other one-off tasks.
Route<T> riseRoute<T>(Widget page) => PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 460),
      reverseTransitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, a, __, child) {
        final c = CurvedAnimation(
            parent: a,
            curve: Curves.easeOutQuart,
            reverseCurve: Curves.easeInCubic);
        return FadeTransition(
          opacity: Tween(begin: .4, end: 1.0).animate(c),
          child: SlideTransition(
            position:
                Tween(begin: const Offset(0, .18), end: Offset.zero).animate(c),
            child: child,
          ),
        );
      },
    );

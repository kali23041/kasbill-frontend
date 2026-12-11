import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme.dart';
import '../widgets/common.dart';
import '../app/root.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

const _seenKey = 'onboarding_seen';

/// Onboarding shows once; then the app opens on sign-in or home.
Future<void> _toRoot(BuildContext context) async {
  SharedPreferences.getInstance()
      .then((p) => p.setBool(_seenKey, true))
      .catchError((_) => false);
  Navigator.of(context)
      .pushReplacement(MaterialPageRoute(builder: (_) => const Root()));
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  bool _seen = false;
  late final _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1400))
    ..forward();

  @override
  void initState() {
    super.initState();
    Future.wait([
      Future<void>.delayed(const Duration(milliseconds: 1500)),
      SharedPreferences.getInstance()
          .then((p) => _seen = p.getBool(_seenKey) ?? false),
    ]).catchError((_) => const <void>[]).then((_) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, a, __) => FadeTransition(
          opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
          child: _seen ? const Root() : const OnboardingPage(),
        ),
      ));
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Animation<double> _part(double a, double b,
          [Curve curve = Curves.easeOutCubic]) =>
      CurvedAnimation(parent: _c, curve: Interval(a, b, curve: curve));

  @override
  Widget build(BuildContext context) {
    final logo = _part(0, .6, Curves.easeOutCubic);
    final name = _part(.3, .75);
    final tag = _part(.5, 1);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: kHeaderOverlay,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: kHeroGradient),
          child: Stack(children: [
            Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                SizedBox(
                  width: 160,
                  height: 160,
                  child: Stack(alignment: Alignment.center, children: [
                    FadeTransition(
                      opacity: logo,
                      child: ScaleTransition(
                        scale: Tween(begin: .86, end: 1.0).animate(logo),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(40),
                          ),
                          child: const Logo(size: 124, ring: true),
                        ),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 18),
                FadeTransition(
                  opacity: name,
                  child: SlideTransition(
                    position:
                        Tween(begin: const Offset(0, .4), end: Offset.zero)
                            .animate(name),
                    child: Text(kAppName,
                        style: display(34,
                            w: FontWeight.w800, c: Colors.white, ls: -.8)),
                  ),
                ),
                const SizedBox(height: 6),
                FadeTransition(
                  opacity: tag,
                  child: Text('Fresh clothes, zero effort',
                      style: txt(15.5,
                          w: FontWeight.w600,
                          c: Colors.white.withValues(alpha: .85))),
                ),
              ]),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 28 + MediaQuery.paddingOf(context).bottom,
              child: FadeTransition(
                opacity: tag,
                child:
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(PhosphorIconsFill.sparkle,
                      size: 14, color: Colors.white.withValues(alpha: .8)),
                  const SizedBox(width: 6),
                  Text('Pickup · Clean · Deliver',
                      style: txt(12.5,
                          w: FontWeight.w600,
                          c: Colors.white.withValues(alpha: .8),
                          ls: .4)),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Step {
  const _Step(
      this.icon, this.color, this.title, this.accent, this.body, this.chips);
  final IconData icon;
  final Color color;
  final String title;
  final String accent;
  final String body;

  /// Little cards floating around the picture.
  final List<(IconData, String)> chips;
}

const _steps = [
  _Step(
      PhosphorIconsFill.washingMachine,
      AppColors.primary,
      'Laundry, done',
      'the easy way',
      'Wash, iron and dry clean from your Friends Laundry shop, booked in a few taps.',
      [
        (PhosphorIconsFill.tShirt, 'Wash & Iron'),
        (PhosphorIconsFill.coatHanger, 'Dry Clean'),
        (PhosphorIconsFill.sparkle, 'Fresh')
      ]),
  _Step(
      PhosphorIconsFill.moped,
      AppColors.orange,
      'We pick up,',
      'you relax',
      'Choose a time. A delivery boy comes to your door, takes the clothes and brings them back.',
      [
        (PhosphorIconsFill.clock, '9 AM – 11 AM'),
        (PhosphorIconsFill.mapPin, 'At your door'),
        (PhosphorIconsFill.handbag, '2 bags')
      ]),
  _Step(
      PhosphorIconsFill.receipt,
      AppColors.green,
      'Live tracking,',
      'clear bills',
      'Follow every step and see the bill the moment it is made. Pay when your clothes are ready.',
      [
        (PhosphorIconsFill.checkCircle, 'Picked up'),
        (PhosphorIconsFill.currencyInr, 'Bill ready'),
        (PhosphorIconsFill.truck, 'On the way')
      ]),
];

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});
  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _pc = PageController();
  double _page = 0;

  int get _i => _page.round();

  @override
  void initState() {
    super.initState();
    _pc.addListener(() => setState(() => _page = _pc.page ?? 0));
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _next() {
    if (_i < _steps.length - 1) {
      _pc.nextPage(
          duration: const Duration(milliseconds: 520),
          curve: Curves.easeOutCubic);
    } else {
      _toRoot(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final last = _i == _steps.length - 1;
    final top = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: kHeaderOverlay,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(children: [
          Expanded(
            flex: 11,
            child: Container(
              width: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: const BoxDecoration(
                gradient: kHeroGradient,
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(40)),
              ),
              child: Stack(children: [
                Positioned.fill(
                  child: PageView.builder(
                    controller: _pc,
                    itemCount: _steps.length,
                    itemBuilder: (_, i) =>
                        _Art(_steps[i], shift: _page - i, top: top),
                  ),
                ),
                Positioned(
                  top: top + 10,
                  left: 20,
                  right: 12,
                  child: Row(children: [
                    const Logo(size: 38, ring: true),
                    const SizedBox(width: 10),
                    Text(kAppName,
                        style:
                            display(18, w: FontWeight.w800, c: Colors.white)),
                    const Spacer(),
                    AnimatedOpacity(
                      opacity: last ? 0 : 1,
                      duration: const Duration(milliseconds: 200),
                      child: TextButton(
                        onPressed: last ? null : () => _toRoot(context),
                        style:
                            TextButton.styleFrom(foregroundColor: Colors.white),
                        child: Text('Skip',
                            style:
                                txt(14, w: FontWeight.w700, c: Colors.white)),
                      ),
                    ),
                  ]),
                ),
              ]),
            ),
          ),
          Expanded(
            flex: 8,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 26, 24, 12),
                child: Column(children: [
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 380),
                      transitionBuilder: (child, a) => FadeTransition(
                        opacity: a,
                        child: SlideTransition(
                          position: Tween(
                                  begin: const Offset(0, .12), end: Offset.zero)
                              .animate(a),
                          child: child,
                        ),
                      ),
                      child: _Words(_steps[_i], key: ValueKey(_i)),
                    ),
                  ),
                  Row(children: [
                    for (var k = 0; k < _steps.length; k++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                        margin: const EdgeInsets.only(right: 6),
                        width: k == _i ? 26 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: k == _i ? AppColors.primary : AppColors.line,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => _toRoot(context),
                      child: Text('Sign in',
                          style:
                              txt(14, w: FontWeight.w700, c: AppColors.body)),
                    ),
                  ]),
                  const SizedBox(height: 14),
                  PrimaryButton(
                    last ? 'Get started' : 'Next',
                    onTap: _next,
                    trailing: const Icon(PhosphorIconsBold.arrowRight,
                        color: Colors.white, size: 20),
                  ),
                ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Words extends StatelessWidget {
  const _Words(this.s, {super.key});
  final _Step s;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.title,
              style: display(31, w: FontWeight.w800, h: 1.1, ls: -.8)),
          Text(s.accent,
              style: display(31,
                  w: FontWeight.w800, c: AppColors.primary, h: 1.15, ls: -.8)),
          const SizedBox(height: 12),
          Text(s.body, style: txt(15, c: AppColors.body, h: 1.55)),
        ],
      );
}

/// The picture of a step: one big icon card, moving with the swipe.
class _Art extends StatelessWidget {
  const _Art(this.s, {required this.shift, required this.top});
  final _Step s;
  final double shift;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(top: top + 54, bottom: 16),
        child: LayoutBuilder(builder: (context, box) {
          final size = (box.maxHeight * .62).clamp(120.0, 220.0);
          return Center(
            child: Opacity(
              opacity: (1 - shift.abs() * 1.2).clamp(0.0, 1.0),
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(size * .28),
                ),
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: size * .42,
                        height: size * .42,
                        decoration: BoxDecoration(
                          color: s.color.withValues(alpha: .1),
                          borderRadius: BorderRadius.circular(size * .14),
                        ),
                        child: Icon(s.icon, size: size * .22, color: s.color),
                      ),
                      SizedBox(height: size * .08),
                      for (final c in s.chips.take(2))
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(c.$1, size: 13, color: AppColors.faint),
                            const SizedBox(width: 5),
                            Text(c.$2,
                                style: txt(12,
                                    w: FontWeight.w600, c: AppColors.body)),
                          ]),
                        ),
                    ]),
              ),
            ),
          );
        }),
      );
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme.dart';
import 'motion.dart';

/// A labelled text box.
class AppField extends StatefulWidget {
  const AppField(
    this.label, {
    super.key,
    required this.controller,
    this.hint,
    this.icon,
    this.password = false,
    this.keyboard,
    this.lines = 1,
    this.formatters,
    this.caps = TextCapitalization.none,
    this.action,
    this.onSubmit,
    this.enabled = true,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final IconData? icon;
  final bool password;
  final TextInputType? keyboard;
  final int lines;
  final List<TextInputFormatter>? formatters;
  final TextCapitalization caps;
  final TextInputAction? action;
  final ValueChanged<String>? onSubmit;
  final bool enabled;

  @override
  State<AppField> createState() => _AppFieldState();
}

class _AppFieldState extends State<AppField> {
  bool _hide = true;
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final on = _focus.hasFocus;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(widget.label,
            style: txt(Sz.small,
                w: FontWeight.w600, c: on ? AppColors.ink : AppColors.body)),
        const SizedBox(height: 6),
        TextField(
          controller: widget.controller,
          focusNode: _focus,
          enabled: widget.enabled,
          obscureText: widget.password && _hide,
          keyboardType: widget.keyboard,
          minLines: widget.lines,
          maxLines: widget.password ? 1 : widget.lines,
          inputFormatters: widget.formatters,
          textCapitalization: widget.caps,
          textInputAction: widget.action,
          onSubmitted: widget.onSubmit,
          onTapOutside: (_) => _focus.unfocus(),
          style: txt(Sz.body + .5, w: FontWeight.w600),
          decoration: InputDecoration(
            hintText: widget.hint,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            prefixIcon: widget.icon == null
                ? null
                : Icon(widget.icon,
                    size: 19, color: on ? AppColors.ink : AppColors.faint),
            suffixIcon: widget.password
                ? IconButton(
                    icon: Icon(
                        _hide
                            ? PhosphorIconsBold.eyeSlash
                            : PhosphorIconsBold.eye,
                        size: 19,
                        color: AppColors.faint),
                    onPressed: () => setState(() => _hide = !_hide),
                  )
                : null,
          ),
        ),
      ]),
    );
  }
}

/// A section heading over a group.
class Label extends StatelessWidget {
  const Label(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 18, 2, 8),
        child: Row(children: [
          Expanded(child: Text(text, style: txt(Sz.h3, w: FontWeight.w700))),
          if (trailing != null) trailing!,
        ]),
      );
}

/// A rounded choice chip; the picked one turns charcoal.
class Choice extends StatelessWidget {
  const Choice(this.text, {super.key, required this.on, this.onTap, this.sub});
  final String text;
  final String? sub;
  final bool on;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final off = onTap == null;
    return Pressable(
      onTap: onTap,
      scale: .95,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: on
              ? AppColors.ink
              : (off ? const Color(0xFFEFF2F6) : Colors.white),
          borderRadius: BorderRadius.circular(Sz.radiusSm + 2),
          border: Border.all(color: on ? AppColors.ink : kHairline),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(text,
              style: txt(13,
                  w: FontWeight.w700,
                  c: on
                      ? Colors.white
                      : (off ? AppColors.faint : AppColors.ink))),
          if (sub != null) ...[
            const SizedBox(height: 1),
            Text(sub!,
                style: txt(11,
                    w: FontWeight.w600,
                    c: on
                        ? Colors.white70
                        : (off ? AppColors.faint : AppColors.body))),
          ],
        ]),
      ),
    );
  }
}

/// An icon in a soft round tile.
class IconTile extends StatelessWidget {
  const IconTile(this.icon,
      {super.key, this.color = AppColors.primary, this.size = 40});
  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withValues(alpha: .1),
          borderRadius: BorderRadius.circular(size * .3),
        ),
        child: Icon(icon, color: color, size: size * .5),
      );
}

/// A small status pill with a tinted outline.
class StatusPill extends StatelessWidget {
  const StatusPill(this.text, this.color, {super.key, this.icon});
  final String text;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: color.withValues(alpha: .18)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(text, style: txt(11, w: FontWeight.w700, c: color)),
        ]),
      );
}

/// Shown when a list could not load.
class LoadError extends StatelessWidget {
  const LoadError(this.error, {super.key, this.onRetry});
  final Object? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final s = '$error';
    final offline = s.contains('unavailable') || s.contains('network');
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(PhosphorIconsDuotone.cloudWarning,
            size: 46, color: AppColors.orange),
        const SizedBox(height: 12),
        Text('Could not load', style: txt(16, w: FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          offline
              ? 'Check your internet connection and try again.'
              : 'Something went wrong on our side. Please try again.',
          textAlign: TextAlign.center,
          style: txt(13.5, c: AppColors.body, h: 1.45),
        ),
        if (onRetry != null) ...[
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(PhosphorIconsBold.arrowClockwise, size: 18),
            label: const Text('Try again'),
          ),
        ],
      ]),
    );
  }
}

Future<bool> confirm(BuildContext context,
    {required String title,
    required String body,
    String yes = 'Yes',
    bool danger = false}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title, style: txt(17, w: FontWeight.w800)),
      content: Text(body, style: txt(14, c: AppColors.body, h: 1.45)),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text('No',
                style: txt(14, w: FontWeight.w600, c: AppColors.body))),
        FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: danger ? AppColors.red : AppColors.primary),
          onPressed: () => Navigator.pop(c, true),
          child: Text(yes, style: txt(14, w: FontWeight.w700, c: Colors.white)),
        ),
      ],
    ),
  );
  return ok == true;
}

/// Opens the dialer on [phone].
Future<void> call(String phone) async {
  final digits = phone.replaceAll(RegExp(r'[^0-9+]'), '');
  if (digits.isEmpty) return;
  await launchUrl(Uri(scheme: 'tel', path: digits));
}

/// Lets only digits through, up to [max].
List<TextInputFormatter> digitsOnly(int max) => [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(max),
    ];

/// The ten digits of an Indian mobile number, or null.
String? tenDigits(String raw) {
  var d = raw.replaceAll(RegExp(r'\D'), '');
  if (d.length == 12 && d.startsWith('91')) d = d.substring(2);
  if (d.length == 11 && d.startsWith('0')) d = d.substring(1);
  return d.length == 10 ? d : null;
}

/// The top of a tab page on the light background, with dark status bar
/// icons. (Was blue; the name stayed.)
class BlueHeader extends StatelessWidget {
  const BlueHeader({super.key, required this.child, this.flat = false});
  final Widget child;
  final bool flat;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: kLightOverlay,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
              Sz.pad, 12 + MediaQuery.paddingOf(context).top, Sz.pad, 4),
          child: child,
        ),
      );
}

/// A page title with an optional line under it.
class PageTitle extends StatelessWidget {
  const PageTitle(this.title, {super.key, this.sub, this.trailing});
  final String title;
  final String? sub;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: display(Sz.h1, w: FontWeight.w700, ls: -.5)),
            if (sub != null) ...[
              const SizedBox(height: 2),
              Text(sub!, style: txt(Sz.small + .5, c: AppColors.body)),
            ],
          ]),
        ),
        if (trailing != null) trailing!,
      ]);
}

/// The end of a [BlueHeader], scrolling under the first card of a page.
class HeaderTail extends StatelessWidget {
  const HeaderTail({super.key, this.height = 56});
  final double height;

  @override
  Widget build(BuildContext context) => Container(
        height: height,
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: kBarGradient,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
        ),
      );
}

/// Two or more options on a grey track; the picked one sits on a white
/// thumb that slides across.
class Segmented extends StatelessWidget {
  const Segmented(this.labels,
      {super.key, required this.index, required this.onChanged});
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Container(
        height: 42,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: const Color(0xFFE9EDF2),
          borderRadius: BorderRadius.circular(14),
        ),
        child: LayoutBuilder(builder: (context, box) {
          final w = box.maxWidth / labels.length;
          return Stack(children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              left: w * index,
              top: 0,
              bottom: 0,
              width: w,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: kHairline),
                ),
              ),
            ),
            Row(children: [
              for (var i = 0; i < labels.length; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(i),
                    child: Center(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: txt(13,
                            w: FontWeight.w700,
                            c: i == index ? AppColors.ink : AppColors.body),
                        child: Text(labels[i]),
                      ),
                    ),
                  ),
                ),
            ]),
          ]);
        }),
      );
}

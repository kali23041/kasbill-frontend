import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'shell.dart';

void _enterApp(BuildContext context) =>
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LocationPage()), (_) => false);

class _AuthScaffold extends StatelessWidget {
  const _AuthScaffold(
      {required this.title,
      required this.sub,
      required this.children,
      this.back = false});
  final String title;
  final String sub;
  final List<Widget> children;
  final bool back;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: back ? AppBar(leading: const BackBtn()) : null,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            children: [
              if (!back) ...[const Logo(size: 60), const SizedBox(height: 22)],
              Text(title, style: txt(28, w: FontWeight.w800, ls: -.5)),
              const SizedBox(height: 8),
              Text(sub, style: txt(14.5, c: AppColors.body, h: 1.5)),
              const SizedBox(height: 28),
              ...children,
            ],
          ),
        ),
      );
}

class Field extends StatefulWidget {
  const Field(this.label,
      {super.key,
      this.hint,
      this.icon,
      this.password = false,
      this.keyboard,
      this.controller,
      this.initial});
  final String label;
  final String? hint;
  final IconData? icon;
  final bool password;
  final TextInputType? keyboard;
  final TextEditingController? controller;
  final String? initial;
  @override
  State<Field> createState() => _FieldState();
}

class _FieldState extends State<Field> {
  bool _hide = true;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.label, style: txt(13.5, w: FontWeight.w600)),
          const SizedBox(height: 8),
          TextFormField(
            controller: widget.controller,
            initialValue: widget.controller == null ? widget.initial : null,
            obscureText: widget.password && _hide,
            keyboardType: widget.keyboard,
            style: txt(14.5, w: FontWeight.w500),
            decoration: InputDecoration(
              hintText: widget.hint,
              prefixIcon: widget.icon == null
                  ? null
                  : Icon(widget.icon, size: 20, color: AppColors.faint),
              suffixIcon: widget.password
                  ? IconButton(
                      icon: Icon(
                          _hide
                              ? PhosphorIconsBold.eyeSlash
                              : PhosphorIconsBold.eye,
                          size: 20,
                          color: AppColors.faint),
                      onPressed: () => setState(() => _hide = !_hide),
                    )
                  : null,
            ),
          ),
        ]),
      );
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 22),
        child: Row(children: [
          const Expanded(child: Divider()),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child:
                  Text('or continue with', style: txt(13, c: AppColors.faint))),
          const Expanded(child: Divider()),
        ]),
      );
}

class _Socials extends StatelessWidget {
  const _Socials();
  @override
  Widget build(BuildContext context) {
    Widget b(IconData i, Color c) => Expanded(
          child: Panel(
            onTap: () => _enterApp(context),
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Icon(i, color: c, size: 24),
          ),
        );
    return Row(children: [
      b(PhosphorIconsFill.googleLogo, const Color(0xFFEA4335)),
      const SizedBox(width: 12),
      b(PhosphorIconsFill.appleLogo, AppColors.ink),
      const SizedBox(width: 12),
      b(PhosphorIconsFill.facebookLogo, const Color(0xFF1877F2)),
    ]);
  }
}

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});
  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  bool _remember = true;
  bool _loading = false;

  void _go() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (mounted) _enterApp(context);
  }

  @override
  Widget build(BuildContext context) => _AuthScaffold(
        title: 'Welcome back 👋',
        sub:
            'Sign in to schedule pickups, track orders and save your favourite laundries.',
        children: [
          const Field('Email',
              hint: 'you@example.com',
              icon: PhosphorIconsBold.envelopeSimple,
              keyboard: TextInputType.emailAddress),
          const Field('Password',
              hint: '••••••••', icon: PhosphorIconsBold.lock, password: true),
          Row(children: [
            SizedBox(
              width: 24,
              child: Checkbox(
                value: _remember,
                onChanged: (v) => setState(() => _remember = v!),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5)),
              ),
            ),
            const SizedBox(width: 8),
            Text('Remember me', style: txt(13.5, c: AppColors.body)),
            const Spacer(),
            TextButton(
              onPressed: () => push(context, const ForgotPasswordPage()),
              child: Text('Forgot password?',
                  style: txt(13.5, w: FontWeight.w600, c: AppColors.primary)),
            ),
          ]),
          const SizedBox(height: 14),
          PrimaryButton('Sign In', onTap: _go, loading: _loading),
          const _Divider(),
          const _Socials(),
          const SizedBox(height: 26),
          Center(
            child: TextButton(
              onPressed: () => push(context, const SignUpPage()),
              child: Text.rich(TextSpan(
                  text: 'Don’t have an account? ',
                  style: txt(14, c: AppColors.body),
                  children: [
                    TextSpan(
                        text: 'Sign Up',
                        style:
                            txt(14, w: FontWeight.w700, c: AppColors.primary)),
                  ])),
            ),
          ),
        ],
      );
}

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});
  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  bool _agree = false;
  @override
  Widget build(BuildContext context) => _AuthScaffold(
        back: true,
        title: 'Create account',
        sub: 'Join Friends Laundry and get 30% off your first order.',
        children: [
          const Field('Full name',
              hint: 'Emma Wilson', icon: PhosphorIconsBold.user),
          const Field('Phone number',
              hint: '+1 555 000 0000',
              icon: PhosphorIconsBold.phone,
              keyboard: TextInputType.phone),
          const Field('Email',
              hint: 'you@example.com',
              icon: PhosphorIconsBold.envelopeSimple,
              keyboard: TextInputType.emailAddress),
          const Field('Password',
              hint: 'At least 8 characters',
              icon: PhosphorIconsBold.lock,
              password: true),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
              width: 24,
              child: Checkbox(
                value: _agree,
                onChanged: (v) => setState(() => _agree = v!),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text.rich(TextSpan(
                    text: 'I agree to the ',
                    style: txt(13, c: AppColors.body),
                    children: [
                      TextSpan(
                          text: 'Terms of Service',
                          style: txt(13,
                              w: FontWeight.w600, c: AppColors.primary)),
                      const TextSpan(text: ' and '),
                      TextSpan(
                          text: 'Privacy Policy',
                          style: txt(13,
                              w: FontWeight.w600, c: AppColors.primary)),
                    ])),
              ),
            ),
          ]),
          const SizedBox(height: 20),
          PrimaryButton('Create Account',
              onTap: _agree ? () => push(context, const OtpPage()) : null),
          const _Divider(),
          const _Socials(),
        ],
      );
}

class OtpPage extends StatefulWidget {
  const OtpPage({super.key});
  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final _code = <String>['', '', '', ''];
  final _nodes = List.generate(4, (_) => FocusNode());

  @override
  void dispose() {
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final full = _code.every((c) => c.isNotEmpty);
    return _AuthScaffold(
      back: true,
      title: 'Verify your number',
      sub: 'Enter the 4-digit code we sent to ${AppState.instance.phone}',
      children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          for (var i = 0; i < 4; i++)
            SizedBox(
              width: 68,
              child: TextField(
                focusNode: _nodes[i],
                autofocus: i == 0,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                maxLength: 1,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: txt(26, w: FontWeight.w800),
                decoration: const InputDecoration(
                    counterText: '',
                    contentPadding: EdgeInsets.symmetric(vertical: 18)),
                onChanged: (v) {
                  setState(() => _code[i] = v);
                  if (v.isNotEmpty && i < 3) _nodes[i + 1].requestFocus();
                  if (v.isEmpty && i > 0) _nodes[i - 1].requestFocus();
                },
              ),
            ),
        ]),
        const SizedBox(height: 24),
        Center(
          child: Text.rich(TextSpan(
              text: 'Didn’t get it? ',
              style: txt(14, c: AppColors.body),
              children: [
                TextSpan(
                    text: 'Resend in 0:30',
                    style: txt(14, w: FontWeight.w700, c: AppColors.primary)),
              ])),
        ),
        const SizedBox(height: 28),
        PrimaryButton('Verify', onTap: full ? () => _enterApp(context) : null),
      ],
    );
  }
}

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});
  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  bool _sent = false;
  @override
  Widget build(BuildContext context) => _AuthScaffold(
        back: true,
        title: _sent ? 'Check your inbox' : 'Forgot password?',
        sub: _sent
            ? 'We sent a reset link to your email. It expires in 30 minutes.'
            : 'Enter the email linked to your account and we’ll send you a reset link.',
        children: [
          if (!_sent)
            const Field('Email',
                hint: 'you@example.com',
                icon: PhosphorIconsBold.envelopeSimple),
          if (_sent)
            const Padding(
              padding: EdgeInsets.only(bottom: 28),
              child: Icon(PhosphorIconsDuotone.envelopeOpen,
                  size: 120, color: AppColors.primary),
            ),
          PrimaryButton(_sent ? 'Back to Sign In' : 'Send Reset Link',
              onTap: () => _sent
                  ? Navigator.pop(context)
                  : setState(() => _sent = true)),
        ],
      );
}

/// Asks for the delivery location before entering the app.
class LocationPage extends StatelessWidget {
  const LocationPage({super.key});

  void _done(BuildContext context) => Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const Shell()), (_) => false);

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              const Spacer(),
              Container(
                width: 200,
                height: 200,
                decoration: const BoxDecoration(
                    color: AppColors.primarySoft, shape: BoxShape.circle),
                child: const Icon(PhosphorIconsDuotone.mapPinArea,
                    size: 100, color: AppColors.primary),
              ),
              const SizedBox(height: 32),
              Text('Where should we pick up?',
                  textAlign: TextAlign.center,
                  style: txt(24, w: FontWeight.w800)),
              const SizedBox(height: 10),
              Text(
                  'Share your location to see laundries nearby and get accurate pickup times.',
                  textAlign: TextAlign.center,
                  style: txt(14.5, c: AppColors.body, h: 1.5)),
              const Spacer(),
              PrimaryButton('Use Current Location',
                  icon: PhosphorIconsBold.navigationArrow,
                  onTap: () => _done(context)),
              const SizedBox(height: 12),
              GhostButton('Enter Address Manually',
                  onTap: () => _done(context)),
            ]),
          ),
        ),
      );
}

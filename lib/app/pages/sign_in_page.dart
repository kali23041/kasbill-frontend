import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../theme.dart';
import '../../widgets/common.dart';
import '../motion.dart';
import '../session.dart';
import '../ui.dart';

/// Sign-in pages: the brand on blue at the top, the form on a white sheet
/// that rises over it.
class _AuthPage extends StatelessWidget {
  const _AuthPage(
      {required this.title,
      required this.sub,
      required this.children,
      this.back = false});
  final String title;
  final String sub;
  final List<Widget> children;
  final bool back;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: kHeaderOverlay,
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: Stack(children: [
          Container(
            height: 330 + top,
            decoration: const BoxDecoration(gradient: kHeroGradient),
          ),
          ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(
                0, top + 12, 0, 24 + MediaQuery.paddingOf(context).bottom),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        if (back)
                          CircleBtn(Icons.arrow_back_rounded,
                              size: 42,
                              bg: AppColors.onHeaderFill,
                              color: Colors.white,
                              border: false,
                              onTap: () => Navigator.maybePop(context))
                        else ...[
                          const Logo(size: 44, ring: true),
                          const SizedBox(width: 10),
                          Text(kAppName,
                              style: display(18,
                                  w: FontWeight.w800, c: Colors.white)),
                        ],
                      ]),
                      const SizedBox(height: 26),
                      Reveal(
                        child: Text(title,
                            style: display(32,
                                w: FontWeight.w800,
                                c: Colors.white,
                                h: 1.1,
                                ls: -.8)),
                      ),
                      const SizedBox(height: 8),
                      Reveal(
                        index: 1,
                        child: Text(sub,
                            style: txt(14.5,
                                c: Colors.white.withValues(alpha: .86),
                                h: 1.45)),
                      ),
                      const SizedBox(height: 22),
                    ]),
              ),
              Reveal(
                index: 2,
                offset: 40,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: children),
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(PhosphorIconsFill.shieldCheck,
                      size: 15, color: AppColors.green),
                  const SizedBox(width: 6),
                  Text('Your details stay with your laundry shop',
                      style: txt(12, w: FontWeight.w600, c: AppColors.body)),
                ]),
              ),
            ],
          ),
        ]),
      ),
    );
  }
}

class _Or extends StatelessWidget {
  const _Or();
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(children: [
          const Expanded(child: Divider()),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('or', style: txt(13, c: AppColors.faint))),
          const Expanded(child: Divider()),
        ]),
      );
}

/// "Continue with Google".
class GoogleButton extends StatefulWidget {
  const GoogleButton({super.key});
  @override
  State<GoogleButton> createState() => _GoogleButtonState();
}

class _GoogleButtonState extends State<GoogleButton> {
  bool _busy = false;

  Future<void> _go() async {
    setState(() => _busy = true);
    try {
      await Session.google();
      // The root page moves on by itself once signed in.
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted && e != Session.cancelled) toast(context, Session.message(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: _busy ? null : _go,
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Center(
            child: _busy
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.4, color: Colors.white))
                : Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                          color: Colors.white, shape: BoxShape.circle),
                      child: const Icon(PhosphorIconsBold.googleLogo,
                          color: Color(0xFFEA4335), size: 17),
                    ),
                    const SizedBox(width: 12),
                    Text('Continue with Google',
                        style: display(16.5, c: Colors.white)),
                  ]),
          ),
        ),
      );
}

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});
  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    final email = _email.text.trim();
    if (!email.contains('@') || _password.text.isEmpty) {
      toast(context, 'Enter your email and password');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await Session.signIn(email, _password.text);
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) toast(context, Session.message(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => _AuthPage(
        title: 'Clean clothes,\nright at your door',
        sub: 'Sign in to book a pickup, track your clothes and see your bills.',
        children: [
          const GoogleButton(),
          const _Or(),
          AppField('Email',
              controller: _email,
              hint: 'you@gmail.com',
              icon: PhosphorIconsBold.envelopeSimple,
              keyboard: TextInputType.emailAddress,
              action: TextInputAction.next),
          AppField('Password',
              controller: _password,
              hint: '••••••••',
              icon: PhosphorIconsBold.lock,
              password: true,
              action: TextInputAction.done,
              onSubmit: (_) => _go()),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () =>
                  push(context, ForgotPasswordPage(email: _email.text)),
              child: Text('Forgot password?',
                  style: txt(13.5, w: FontWeight.w600, c: AppColors.primary)),
            ),
          ),
          const SizedBox(height: 6),
          PrimaryButton('Sign In', onTap: _go, loading: _busy),
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: () => push(context, const SignUpPage()),
              child: Text.rich(TextSpan(
                  text: 'New here? ',
                  style: txt(14, c: AppColors.body),
                  children: [
                    TextSpan(
                        text: 'Create account',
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
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    final phone = tenDigits(_phone.text);
    final msg = _name.text.trim().length < 2
        ? 'Enter your name'
        : phone == null
            ? 'Enter your 10 digit mobile number'
            : !_email.text.contains('@')
                ? 'Enter your email'
                : _password.text.length < 6
                    ? 'Use a password of at least 6 characters'
                    : null;
    if (msg != null) {
      toast(context, msg);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await Session.signUp(
          name: _name.text,
          email: _email.text,
          password: _password.text,
          phone: phone!);
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) toast(context, Session.message(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => _AuthPage(
        back: true,
        title: 'Create account',
        sub: 'Book pickups from Friends Laundry in a few taps.',
        children: [
          AppField('Full name',
              controller: _name,
              hint: 'Your name',
              icon: PhosphorIconsBold.user,
              caps: TextCapitalization.words,
              action: TextInputAction.next),
          AppField('Mobile number',
              controller: _phone,
              hint: '10 digit number',
              icon: PhosphorIconsBold.phone,
              keyboard: TextInputType.phone,
              formatters: digitsOnly(10),
              action: TextInputAction.next),
          AppField('Email',
              controller: _email,
              hint: 'you@gmail.com',
              icon: PhosphorIconsBold.envelopeSimple,
              keyboard: TextInputType.emailAddress,
              action: TextInputAction.next),
          AppField('Password',
              controller: _password,
              hint: 'At least 6 characters',
              icon: PhosphorIconsBold.lock,
              password: true,
              action: TextInputAction.done,
              onSubmit: (_) => _go()),
          const SizedBox(height: 8),
          PrimaryButton('Create account', onTap: _go, loading: _busy),
          const _Or(),
          const GoogleButton(),
        ],
      );
}

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key, this.email = ''});
  final String email;
  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  late final _email = TextEditingController(text: widget.email);
  bool _busy = false;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    if (_sent) {
      Navigator.pop(context);
      return;
    }
    if (!_email.text.contains('@')) {
      toast(context, 'Enter your email');
      return;
    }
    setState(() => _busy = true);
    try {
      await Session.resetPassword(_email.text);
      if (mounted) setState(() => _sent = true);
    } catch (e) {
      if (mounted) toast(context, Session.message(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => _AuthPage(
        back: true,
        title: _sent ? 'Check your email' : 'Forgot password',
        sub: _sent
            ? 'We sent a link to ${_email.text.trim()}. Open it to set a new password, then sign in.'
            : 'Enter your email and we will send you a link to set a new password.',
        children: [
          if (!_sent)
            AppField('Email',
                controller: _email,
                hint: 'you@gmail.com',
                icon: PhosphorIconsBold.envelopeSimple,
                keyboard: TextInputType.emailAddress),
          const SizedBox(height: 8),
          PrimaryButton(_sent ? 'Back to sign in' : 'Send link',
              onTap: _go, loading: _busy),
        ],
      );
}

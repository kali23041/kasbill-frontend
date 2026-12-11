import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme.dart';
import '../widgets/common.dart';
import 'data.dart';
import 'location.dart';
import 'pages/shell.dart';
import 'pages/sign_in_page.dart';
import 'session.dart';
import 'ui.dart';

/// The signed-in customer, for the pages under [Root].
class Me extends InheritedWidget {
  const Me({super.key, required this.customer, required super.child});
  final Customer customer;

  static Customer of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Me>()!.customer;

  @override
  bool updateShouldNotify(Me old) => old.customer != customer;
}

/// Picks the first page: sign in, finish the profile, pick a shop, or the
/// app itself.
class Root extends StatelessWidget {
  const Root({super.key});

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
        stream: Session.changes(),
        initialData: Session.user,
        builder: (context, snap) {
          final email = snap.data?.email?.trim().toLowerCase();
          if (snap.data == null || email == null) return const SignInPage();
          return _CustomerGate(key: ValueKey(email), email: email);
        },
      );
}

class _CustomerGate extends StatefulWidget {
  const _CustomerGate({super.key, required this.email});
  final String email;
  @override
  State<_CustomerGate> createState() => _CustomerGateState();
}

class _CustomerGateState extends State<_CustomerGate> {
  late final _stream = Api.customer(widget.email);
  bool _made = false;

  @override
  Widget build(BuildContext context) => StreamBuilder<Customer?>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return Scaffold(
              body: SafeArea(
                child: Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    LoadError(snap.error),
                    TextButton(
                        onPressed: Session.signOut,
                        style:
                            TextButton.styleFrom(foregroundColor: Colors.white),
                        child: const Text('Sign out')),
                  ]),
                ),
              ),
            );
          }
          if (snap.connectionState == ConnectionState.waiting) {
            return const _Loading();
          }
          final me = snap.data;
          if (me == null) {
            if (!_made) {
              _made = true;
              final messenger = ScaffoldMessenger.of(context);
              Session.ensureProfile().catchError((Object e) {
                messenger
                    .showSnackBar(SnackBar(content: Text(Session.message(e))));
              });
            }
            return const _Loading();
          }
          if (!me.complete) return ProfileSetupPage(customer: me);
          if (me.shop.isEmpty) return ShopPickerPage(customer: me, first: true);
          return Me(customer: me, child: const Shell());
        },
      );
}

class _Loading extends StatelessWidget {
  const _Loading();
  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
}

/// Name, mobile and address: the shop needs these to come for the clothes.
class ProfileSetupPage extends StatefulWidget {
  const ProfileSetupPage(
      {super.key, required this.customer, this.editing = false});
  final Customer customer;
  final bool editing;
  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  late final _name = TextEditingController(text: widget.customer.name);
  late final _phone = TextEditingController(text: widget.customer.phone);
  late final _address = TextEditingController(text: widget.customer.address);
  late final _landmark = TextEditingController(text: widget.customer.landmark);
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _landmark.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final phone = tenDigits(_phone.text);
    if (_name.text.trim().length < 2) {
      toast(context, 'Enter your name');
      return;
    }
    if (phone == null) {
      toast(context, 'Enter your 10 digit mobile number');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await Api.saveCustomer(widget.customer.email, {
        'name': _name.text.trim(),
        'phone': phone,
        'address': _address.text.trim(),
        'landmark': _landmark.text.trim(),
      });
      if (mounted && widget.editing) Navigator.pop(context);
    } catch (e) {
      if (mounted) toast(context, Session.message(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          leading: widget.editing ? const BackBtn() : null,
          automaticallyImplyLeading: false,
          title: Text(widget.editing ? 'Edit profile' : 'Your details'),
          actions: [
            if (!widget.editing)
              TextButton(
                  onPressed: Session.signOut,
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  child: const Text('Sign out')),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
          children: [
            if (!widget.editing) ...[
              Text('Almost done', style: txt(20, w: FontWeight.w800, ls: -.3)),
              const SizedBox(height: 6),
              Text('The shop uses these to pick up and deliver your clothes.',
                  style: txt(14, c: AppColors.body, h: 1.45)),
              const SizedBox(height: 12),
            ],
            AppField('Full name',
                controller: _name,
                hint: 'Your name',
                icon: PhosphorIconsBold.user,
                caps: TextCapitalization.words),
            AppField('Mobile number',
                controller: _phone,
                hint: '10 digit number',
                icon: PhosphorIconsBold.phone,
                keyboard: TextInputType.phone,
                formatters: digitsOnly(10)),
            AppField('Pickup address',
                controller: _address,
                hint: 'House / flat, building, street, area',
                icon: PhosphorIconsBold.mapPin,
                lines: 3,
                caps: TextCapitalization.sentences),
            AppField('Landmark (optional)',
                controller: _landmark,
                hint: 'Near…',
                icon: PhosphorIconsBold.flag,
                caps: TextCapitalization.sentences),
            Text('Signed in as ${widget.customer.email}',
                style: txt(12.5, c: AppColors.faint)),
          ],
        ),
        bottomNavigationBar: BottomBar(
          child: PrimaryButton(widget.editing ? 'Save' : 'Continue',
              onTap: _save, loading: _busy),
        ),
      );
}

/// The shop to order from. It finds where the customer is and puts the
/// nearest Friends Laundry that serves them first; the first time, that
/// shop is picked by itself.
class ShopPickerPage extends StatefulWidget {
  const ShopPickerPage({super.key, required this.customer, this.first = false});
  final Customer customer;
  final bool first;
  @override
  State<ShopPickerPage> createState() => _ShopPickerPageState();
}

class _ShopPickerPageState extends State<ShopPickerPage> {
  var _shops = Api.shops();
  bool _auto = false;
  Spot? _spot;
  NoSpot? _why;
  bool _finding = true;

  @override
  void initState() {
    super.initState();
    _find();
  }

  Future<void> _find() async {
    setState(() => _finding = true);
    final (spot, why) = await Locator.find();
    if (!mounted) return;
    setState(() {
      _finding = false;
      _spot = spot;
      _why = why;
    });
    if (spot != null) {
      Api.saveCustomer(widget.customer.email, spot.toCustomer())
          .catchError((Object _) {});
    }
  }

  Future<void> _pick(AppShop s) async {
    try {
      await Api.saveCustomer(widget.customer.email, {'shop': s.key});
      if (mounted && !widget.first) Navigator.pop(context);
    } catch (e) {
      if (mounted) toast(context, Session.message(e));
    }
  }

  double? get _la => _spot?.lat ?? widget.customer.lat;
  double? get _ln => _spot?.lng ?? widget.customer.lng;

  Coverage _reach(AppShop s) => s.reach(
        la: _la,
        ln: _ln,
        pincode: _spot?.pincode ?? widget.customer.pincode,
        text: [
          widget.customer.address,
          _spot?.locality ?? widget.customer.locality
        ].join(' '),
      );

  String get _where {
    final sp = _spot;
    if (sp != null) {
      return [sp.locality, sp.pincode]
          .where((x) => x.isNotEmpty)
          .join(' · ')
          .ifEmpty('Location found');
    }
    final c = widget.customer;
    return [c.locality, c.pincode].where((x) => x.isNotEmpty).join(' · ');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          leading: widget.first ? null : const BackBtn(),
          automaticallyImplyLeading: false,
          title: const Text('Choose your shop'),
          actions: [
            if (widget.first)
              TextButton(
                  onPressed: Session.signOut,
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  child: const Text('Sign out')),
          ],
        ),
        body: StreamBuilder<List<AppShop>>(
          stream: _shops,
          builder: (context, snap) {
            if (snap.hasError) {
              return Center(
                  child: LoadError(snap.error,
                      onRetry: () => setState(() => _shops = Api.shops())));
            }
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final reach = {for (final s in snap.data!) s.key: _reach(s)};
            final list = [...snap.data!]..sort((a, b) {
                final ra = reach[a.key] == Coverage.yes ? 0 : 1;
                final rb = reach[b.key] == Coverage.yes ? 0 : 1;
                if (ra != rb) return ra - rb;
                final ka = a.kmTo(_la, _ln) ?? 1e9;
                final kb = b.kmTo(_la, _ln) ?? 1e9;
                return ka.compareTo(kb);
              });
            if (list.isEmpty) {
              return Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const EmptyState(
                    icon: PhosphorIconsDuotone.storefront,
                    title: 'Finding shops',
                    body:
                        'Friends Laundry shops near you will show here in a moment.',
                  ),
                  TextButton.icon(
                    onPressed: () => setState(() => _shops = Api.shops()),
                    icon:
                        const Icon(PhosphorIconsBold.arrowClockwise, size: 18),
                    label: const Text('Try again'),
                  ),
                ]),
              );
            }
            // The first time: the nearest shop that serves them, once the
            // phone has said where they are.
            if (widget.first && !_auto && !_finding) {
              final best = list.length == 1
                  ? list.first
                  : (reach[list.first.key] == Coverage.yes ? list.first : null);
              if (best != null) {
                _auto = true;
                WidgetsBinding.instance
                    .addPostFrameCallback((_) => _pick(best));
              }
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              children: [
                Panel(
                  child: Row(children: [
                    IconTile(PhosphorIconsFill.mapPin,
                        color:
                            _why == null ? AppColors.green : AppColors.orange,
                        size: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _finding
                          ? Text('Finding the Friends Laundry near you…',
                              style: txt(13.5, w: FontWeight.w600))
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                  Text(
                                      _why == null
                                          ? 'You are at'
                                          : 'Location needed',
                                      style: txt(12, c: AppColors.body)),
                                  const SizedBox(height: 2),
                                  Text(
                                      _why == null
                                          ? _where
                                          : Locator.message(_why!),
                                      style: txt(13.5,
                                          w: FontWeight.w700, h: 1.3)),
                                ]),
                    ),
                    if (_finding)
                      const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                    else
                      TextButton(
                        onPressed: _why == NoSpot.blocked || _why == NoSpot.off
                            ? () => Locator.openSettings(_why!)
                            : _find,
                        child: Text(_why == NoSpot.blocked || _why == NoSpot.off
                            ? 'Settings'
                            : 'Detect'),
                      ),
                  ]),
                ),
                const SizedBox(height: 10),
                for (final s in list) ...[
                  _ShopTile(
                    shop: s,
                    on: s.key == widget.customer.shop,
                    reach: reach[s.key]!,
                    km: s.kmTo(_la, _ln),
                    onTap: () => _pick(s),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            );
          },
        ),
      );
}

class _ShopTile extends StatelessWidget {
  const _ShopTile({
    required this.shop,
    required this.on,
    required this.reach,
    required this.km,
    required this.onTap,
  });
  final AppShop shop;
  final bool on;
  final Coverage reach;
  final double? km;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = shop;
    return Panel(
      selected: on,
      onTap: onTap,
      child: Row(children: [
        const IconTile(PhosphorIconsFill.storefront),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.name, style: txt(15.5, w: FontWeight.w700)),
            if (s.area.isNotEmpty || s.address.isNotEmpty) ...[
              const SizedBox(height: 3),
              Text(s.area.isNotEmpty ? s.area : s.address,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: txt(13, c: AppColors.body)),
            ],
            const SizedBox(height: 6),
            Wrap(spacing: 6, runSpacing: 6, children: [
              if (km != null)
                StatusPill(
                    km! < 1
                        ? '${(km! * 1000).round()} m away'
                        : '${km!.toStringAsFixed(1)} km away',
                    AppColors.primary),
              if (reach == Coverage.yes)
                const StatusPill('Serves your area', AppColors.green)
              else if (reach == Coverage.no)
                const StatusPill('Not in your area yet', AppColors.orange),
              if (!s.accepting)
                const StatusPill('Not taking orders now', AppColors.red),
            ]),
          ]),
        ),
        Icon(on ? PhosphorIconsFill.checkCircle : PhosphorIconsBold.caretRight,
            color: on ? AppColors.primary : AppColors.faint),
      ]),
    );
  }
}

extension on String {
  String ifEmpty(String other) => isEmpty ? other : this;
}

import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../theme.dart';
import '../../widgets/common.dart';
import '../data.dart';
import '../location.dart';
import '../motion.dart';
import '../root.dart';
import '../service_art.dart';
import '../session.dart';
import '../ui.dart';
import 'order_page.dart';

/// Pick services, a pickup time and the address, then book. No clothes list:
/// the shop counts them at pickup and makes the bill.
class BookPage extends StatefulWidget {
  const BookPage({
    super.key,
    required this.shop,
    required this.customer,
    this.membership,
    this.preselect,
  });

  final AppShop shop;
  final Customer customer;
  final Membership? membership;
  final String? preselect;

  @override
  State<BookPage> createState() => _BookPageState();
}

class _BookPageState extends State<BookPage> {
  late final Set<String> _picked = {
    if (widget.preselect != null) widget.preselect!
  };
  late final _address = TextEditingController(text: widget.customer.address);
  late final _landmark = TextEditingController(text: widget.customer.landmark);
  final _flat = TextEditingController();
  final _note = TextEditingController();

  late final DateTime _today = _dayOnly(DateTime.now());
  late int _day = _slotsLeft(_today).isEmpty ? 1 : 0;
  String? _slot;
  int _bags = 0;

  late bool _useFlat = widget.membership?.inSociety ?? false;
  bool _inSociety = false;
  AppSociety? _society;
  String _wing = '';
  bool _busy = false;

  /// Where the pickup is, when the customer used their current location.
  Spot? _pin;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    // The address decides the service area too.
    _address.addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  /// Whether the shop reaches this pickup. A demo login, or a flat in one
  /// of the shop's own societies, always is.
  Coverage get _reach {
    final m = widget.membership;
    if (m?.demo ?? false) return Coverage.yes;
    if (_useFlat && m != null && m.inSociety) return Coverage.yes;
    if (_inSociety && _society != null) return Coverage.yes;
    final c = widget.customer;
    final p = _pin;
    return widget.shop.reach(
      la: p?.lat ?? c.lat,
      ln: p?.lng ?? c.lng,
      pincode: p?.pincode ?? c.pincode,
      text: [_address.text, p?.locality ?? c.locality].join(' '),
    );
  }

  Future<void> _locate() async {
    setState(() => _locating = true);
    final (spot, why) = await Locator.find();
    if (!mounted) return;
    setState(() {
      _locating = false;
      if (spot != null) {
        _pin = spot;
        _useFlat = false;
      }
    });
    if (spot != null && spot.line.isNotEmpty) _address.text = spot.line;
    if (why != null) toast(context, Locator.message(why));
    if (spot != null) {
      Api.saveCustomer(widget.customer.email, spot.toCustomer())
          .catchError((Object _) {});
    }
  }

  @override
  void dispose() {
    _address.removeListener(_changed);
    _address.dispose();
    _landmark.dispose();
    _flat.dispose();
    _note.dispose();
    super.dispose();
  }

  static DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  DateTime get _date => _today.add(Duration(days: _day));

  /// Slots still open on [day]: today's need to start at least 30 minutes
  /// from now.
  List<String> _slotsLeft(DateTime day) {
    final all = widget.shop.pickupSlots;
    if (day != _dayOnly(DateTime.now())) return all;
    final soon = DateTime.now().add(const Duration(minutes: 30));
    final left = <String>[];
    for (final s in all) {
      final t = slotStart(s);
      if (t == null ||
          DateTime(day.year, day.month, day.day, t.$1, t.$2).isAfter(soon)) {
        left.add(s);
      }
    }
    return left;
  }

  Future<void> _book() async {
    final shop = widget.shop;
    final m = widget.membership;
    String? msg;
    if (_picked.isEmpty) {
      msg = 'Choose at least one service';
    } else if (_slot == null) {
      msg = 'Choose a pickup time';
    } else if (_useFlat && m != null && m.inSociety) {
      msg = null;
    } else if (_inSociety) {
      if (_society == null) {
        msg = 'Choose your society';
      } else if (_society!.wings.isNotEmpty && _wing.isEmpty) {
        msg = 'Choose your wing';
      } else if (_flat.text.trim().isEmpty) {
        msg = 'Enter your flat number';
      }
    } else if (_address.text.trim().length < 6) {
      msg = 'Enter your pickup address';
    }
    if (msg == null && _reach == Coverage.no) {
      msg = 'Sorry, we are not serving this area yet';
    }
    if (msg != null) {
      toast(context, msg);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    final t = slotStart(_slot!) ?? (10, 0);
    final at = DateTime(_date.year, _date.month, _date.day, t.$1, t.$2);
    final member = _useFlat && m != null && m.inSociety;
    try {
      final id = await Api.book(
        shop: shop,
        customer: widget.customer,
        services: [
          for (final s in shop.offered)
            if (_picked.contains(s.name)) s.name
        ],
        pickupAt: at,
        slot: _slot!,
        address: member && m.address.isNotEmpty && _address.text.trim().isEmpty
            ? m.address
            : _address.text,
        landmark: _landmark.text,
        note: _note.text,
        bags: _bags,
        society: member
            ? AppSociety(m.societyId, m.societyName)
            : (_inSociety ? _society : null),
        wing: member ? m.wing : _wing,
        flatNo: member ? m.flatNo : _flat.text,
        member: member,
        at: member ? null : _pin,
      );
      // Remember the address for next time.
      if (widget.customer.address.isEmpty && _address.text.trim().isNotEmpty) {
        Api.saveCustomer(widget.customer.email, {
          'address': _address.text.trim(),
          'landmark': _landmark.text.trim(),
        }).catchError((_) {});
      }
      if (!mounted) return;
      toast(context, 'Pickup booked! The shop will confirm soon.');
      Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => OrderPage(shop: shop.key, id: id, fresh: true)));
    } catch (e) {
      if (mounted) toast(context, Session.message(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shop = widget.shop;
    final m = widget.membership;
    final slots = _slotsLeft(_date);
    if (_slot != null && !slots.contains(_slot)) _slot = null;
    final reach = _reach;
    return Scaffold(
      appBar: AppBar(
        leading: const BackBtn(),
        title: const Text('Book a pickup'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        children: [
          if (reach == Coverage.no) ...[
            const SizedBox(height: 8),
            _NotServing(
              shop: shop.name,
              onLocate: _locating ? null : _locate,
              onOther: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => ShopPickerPage(customer: widget.customer))),
            ),
          ] else if (m?.demo ?? false) ...[
            const SizedBox(height: 8),
            const Align(
              alignment: Alignment.centerLeft,
              child: StatusPill('Demo user · no area limit', AppColors.purple),
            ),
          ],
          Label('Services',
              trailing: Text('${_picked.length} chosen',
                  style: txt(12.5, c: AppColors.body))),
          LayoutBuilder(builder: (context, box) {
            const gap = 10.0;
            final w = (box.maxWidth - gap) / 2;
            return Wrap(spacing: gap, runSpacing: gap, children: [
              for (final s in shop.offered)
                SizedBox(
                  width: w,
                  child: _ServiceRow(
                    s,
                    on: _picked.contains(s.name),
                    onTap: () => setState(() => _picked.contains(s.name)
                        ? _picked.remove(s.name)
                        : _picked.add(s.name)),
                  ),
                ),
            ]);
          }),
          const Label('Pickup day'),
          SizedBox(
            height: 64,
            child: OverflowBox(
              maxWidth: MediaQuery.sizeOf(context).width,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: shop.days,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final d = _today.add(Duration(days: i));
                  final open = _slotsLeft(d).isNotEmpty;
                  final label = dayLabel(d);
                  final parts = label.split(', ');
                  return Choice(
                    parts.first,
                    sub: parts.length > 1 ? parts.last : shortDate(d),
                    on: _day == i,
                    onTap: open ? () => setState(() => _day = i) : null,
                  );
                },
              ),
            ),
          ),
          const Label('Pickup time'),
          if (slots.isEmpty)
            Text('No times left on this day. Pick another day.',
                style: txt(13.5, c: AppColors.body))
          else
            LayoutBuilder(
              builder: (context, box) => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in slots)
                    SizedBox(
                      width: (box.maxWidth - 8) / 2,
                      child: Choice(
                        s,
                        on: _slot == s,
                        onTap: () => setState(() => _slot = s),
                      ),
                    ),
                ],
              ),
            ),
          const Label('Pickup address'),
          if (m != null && m.inSociety) ...[
            Panel(
              selected: _useFlat,
              onTap: () => setState(() => _useFlat = true),
              child: Row(children: [
                const IconTile(PhosphorIconsFill.buildings,
                    color: AppColors.purple),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('My society flat',
                            style: txt(12, c: AppColors.body)),
                        const SizedBox(height: 2),
                        Text(m.label, style: txt(14.5, w: FontWeight.w700)),
                      ]),
                ),
                Icon(
                    _useFlat
                        ? PhosphorIconsFill.checkCircle
                        : PhosphorIconsRegular.circle,
                    color: _useFlat ? AppColors.primary : AppColors.faint),
              ]),
            ),
            const SizedBox(height: 10),
            Panel(
              selected: !_useFlat,
              onTap: () => setState(() => _useFlat = false),
              child: Row(children: [
                const IconTile(PhosphorIconsFill.mapPin),
                const SizedBox(width: 12),
                Expanded(
                    child: Text('Another address',
                        style: txt(14.5, w: FontWeight.w700))),
                Icon(
                    !_useFlat
                        ? PhosphorIconsFill.checkCircle
                        : PhosphorIconsRegular.circle,
                    color: !_useFlat ? AppColors.primary : AppColors.faint),
              ]),
            ),
            const SizedBox(height: 10),
          ],
          if (!(_useFlat && m != null && m.inSociety)) ...[
            if (shop.societies.isNotEmpty) ...[
              Panel(
                padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _inSociety,
                  onChanged: (v) => setState(() => _inSociety = v),
                  title: Text('I live in a society',
                      style: txt(14.5, w: FontWeight.w700)),
                  subtitle: Text('The shop adds you to your society flat',
                      style: txt(12.5, c: AppColors.body)),
                ),
              ),
              const SizedBox(height: 10),
            ],
            if (_inSociety) ...[
              _Picker<AppSociety>(
                label: 'Society',
                value: _society,
                items: shop.societies,
                text: (s) => s.area.isEmpty ? s.name : '${s.name} · ${s.area}',
                onPick: (s) => setState(() {
                  _society = s;
                  _wing = s.wings.length == 1 ? s.wings.first : '';
                }),
              ),
              if (_society != null && _society!.wings.isNotEmpty)
                _Picker<String>(
                  label: 'Wing',
                  value: _wing.isEmpty ? null : _wing,
                  items: _society!.wings,
                  text: (w) => 'Wing $w',
                  onPick: (w) => setState(() => _wing = w),
                ),
              AppField('Flat number',
                  controller: _flat,
                  hint: 'e.g. 101',
                  icon: PhosphorIconsBold.doorOpen,
                  caps: TextCapitalization.characters),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _locating ? null : _locate,
                icon: _locating
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(PhosphorIconsBold.crosshair, size: 18),
                label: Text(_pin == null
                    ? 'Use my current location'
                    : 'Location added · update'),
              ),
            ),
            AppField(_inSociety ? 'Address (optional)' : 'Address',
                controller: _address,
                hint: 'House / flat, building, street, area',
                icon: PhosphorIconsBold.mapPin,
                lines: 2,
                caps: TextCapitalization.sentences),
            AppField('Landmark (optional)',
                controller: _landmark,
                hint: 'Near…',
                icon: PhosphorIconsBold.flag,
                caps: TextCapitalization.sentences),
          ],
          const Label('Bags (optional)'),
          Panel(
            child: Row(children: [
              const IconTile(PhosphorIconsFill.handbag,
                  color: AppColors.orange, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                    _bags == 0
                        ? 'Not sure'
                        : '$_bags bag${_bags == 1 ? '' : 's'}',
                    style: txt(14.5, w: FontWeight.w600)),
              ),
              QtyStepper(
                qty: _bags,
                onChanged: (v) => setState(() => _bags = v.clamp(0, 20)),
              ),
            ]),
          ),
          const SizedBox(height: 10),
          AppField('Note for the shop (optional)',
              controller: _note,
              hint: 'Light starch, call before coming…',
              icon: PhosphorIconsBold.notePencil,
              lines: 2,
              caps: TextCapitalization.sentences),
          if (reach == Coverage.unknown) ...[
            Text('Tip: use your current location so we can check we reach you.',
                style: txt(12.5, c: AppColors.orange, h: 1.4)),
            const SizedBox(height: 6),
          ],
          Text(
              'No fixed price at booking: your clothes are counted at pickup and the bill shows here, live.',
              style: txt(12.5, c: AppColors.faint, h: 1.4)),
        ],
      ),
      bottomNavigationBar: BottomBar(
        child: reach == Coverage.no
            ? const PrimaryButton('Not serving here yet',
                icon: PhosphorIconsBold.mapPinLine)
            : Row(children: [
                Expanded(
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Text(
                              _picked.isEmpty
                                  ? 'No service yet'
                                  : '${_picked.length} service${_picked.length == 1 ? '' : 's'}',
                              key: ValueKey(_picked.length),
                              style: txt(Sz.h3, w: FontWeight.w700)),
                        ),
                        const SizedBox(height: 2),
                        Text(
                            _slot == null
                                ? 'Pick a time'
                                : '${dayLabel(_date).split(', ').first}, $_slot',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: txt(12.5,
                                w: FontWeight.w600, c: AppColors.body)),
                      ]),
                ),
                const SizedBox(width: 12),
                PrimaryButton('Book now',
                    expand: false, onTap: _book, loading: _busy),
              ]),
      ),
    );
  }
}

/// Out of the shop's service area: services can be seen, not booked.
class _NotServing extends StatelessWidget {
  const _NotServing(
      {required this.shop, required this.onLocate, required this.onOther});
  final String shop;
  final VoidCallback? onLocate;
  final VoidCallback onOther;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.redSoft,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.red.withValues(alpha: .25)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(PhosphorIconsFill.mapPinLine, color: AppColors.red),
            const SizedBox(width: 8),
            Expanded(
              child: Text('We are not serving here yet',
                  style: txt(15, w: FontWeight.w800, c: AppColors.red)),
            ),
          ]),
          const SizedBox(height: 6),
          Text(
              '$shop does not pick up from this address yet. Look around the services, try another address, or choose a Friends Laundry near you.',
              style: txt(12.5, c: AppColors.body, h: 1.4)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            TextButton.icon(
              onPressed: onLocate,
              icon: const Icon(PhosphorIconsBold.crosshair, size: 18),
              label: const Text('Use my location'),
            ),
            TextButton.icon(
              onPressed: onOther,
              icon: const Icon(PhosphorIconsBold.storefront, size: 18),
              label: const Text('Choose another shop'),
            ),
          ]),
        ]),
      );
}

/// A service to tick, as a flat tile with a tick in the corner.
class _ServiceRow extends StatelessWidget {
  const _ServiceRow(this.s, {required this.on, required this.onTap});
  final AppService s;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        scale: .96,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 132,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: on ? const Color(0xFFEFF7FD) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: on ? AppColors.primary : const Color(0xFFE7EEF5),
                width: on ? 1.6 : 1),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  'assets/services/${serviceArtwork(s)}.webp',
                  width: 42,
                  height: 42,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
              const Spacer(),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: on ? AppColors.primary : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: on ? AppColors.primary : AppColors.line,
                      width: 1.6),
                ),
                child: on
                    ? const Icon(PhosphorIconsBold.check,
                        size: 13, color: Colors.white)
                    : null,
              ),
            ]),
            const Spacer(),
            Text(s.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: txt(14.5, w: FontWeight.w700)),
            if (s.note.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(s.note,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: txt(11.5, c: AppColors.body, h: 1.3)),
            ],
          ]),
        ),
      );
}

class _Picker<T> extends StatelessWidget {
  const _Picker({
    required this.label,
    required this.value,
    required this.items,
    required this.text,
    required this.onPick,
  });

  final String label;
  final T? value;
  final List<T> items;
  final String Function(T) text;
  final ValueChanged<T> onPick;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: txt(13.5, w: FontWeight.w600)),
          const SizedBox(height: 8),
          DropdownButtonFormField<T>(
            key: ValueKey('$label·$value'),
            initialValue: value,
            isExpanded: true,
            hint: Text('Choose', style: txt(14, c: AppColors.faint)),
            items: [
              for (final i in items)
                DropdownMenuItem(
                    value: i, child: Text(text(i), style: txt(14.5))),
            ],
            onChanged: (v) {
              if (v != null) onPick(v);
            },
          ),
        ]),
      );
}

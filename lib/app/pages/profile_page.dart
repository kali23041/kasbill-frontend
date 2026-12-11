import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../theme.dart';
import '../../widgets/common.dart';
import '../motion.dart';
import '../root.dart';
import '../session.dart';
import '../ui.dart';
import 'shell.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _signOut(BuildContext context) async {
    final ok = await confirm(context,
        title: 'Sign out?',
        body: 'You can sign in again any time.',
        yes: 'Sign out');
    if (!ok) return;
    Shell.tab.value = 0;
    if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    await Session.signOut();
  }

  Future<void> _delete(BuildContext context) async {
    final ok = await confirm(
      context,
      title: 'Delete account?',
      body:
          'Your profile and login are removed for good. Bills already made stay with the shop.',
      yes: 'Delete',
      danger: true,
    );
    if (!ok || !context.mounted) return;
    try {
      Shell.tab.value = 0;
      await Session.deleteAccount();
    } catch (e) {
      if (context.mounted) toast(context, Session.message(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = Me.of(context);
    final live = Live.of(context);
    final shop = live.shop;
    final m = live.membership;
    final orders = live.orders ?? const [];
    final active = orders.where((o) => o.active).length;
    return Scaffold(
      body: StatusScrim(
        after: 40,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            BlueHeader(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PageTitle('Profile',
                        trailing: CircleBtn(PhosphorIconsBold.pencilSimple,
                            onTap: () => push(
                                context,
                                ProfileSetupPage(
                                    customer: me, editing: true)))),
                    const SizedBox(height: 14),
                    Panel(
                      child: Column(children: [
                        Row(children: [
                          Avatar(me.name.isEmpty ? me.email : me.name,
                              size: 52),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(me.name.isEmpty ? 'Your name' : me.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: txt(Sz.h2, w: FontWeight.w700)),
                                  const SizedBox(height: 2),
                                  Text(me.email,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: txt(Sz.small, c: AppColors.body)),
                                  if (me.phone.isNotEmpty)
                                    Text('+91 ${me.phone}',
                                        style:
                                            txt(Sz.small, c: AppColors.body)),
                                ]),
                          ),
                        ]),
                        const SizedBox(height: 12),
                        const Divider(height: 1, color: kHairline),
                        const SizedBox(height: 10),
                        Row(children: [
                          _Stat('${orders.length}', 'Orders'),
                          _Stat('$active', 'On the way'),
                          _Stat(m != null && m.inSociety ? 'Yes' : 'No',
                              'Society'),
                        ]),
                      ]),
                    ),
                  ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Sz.pad, 0, Sz.pad, 24),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Label('Pickup'),
                    _Group([
                      _Item(
                        PhosphorIconsFill.mapPin,
                        'Address',
                        me.address.isEmpty
                            ? 'Add your pickup address'
                            : [
                                me.address,
                                if (me.landmark.isNotEmpty)
                                  'Near ${me.landmark}'
                              ].join(', '),
                        onTap: () => push(context,
                            ProfileSetupPage(customer: me, editing: true)),
                      ),
                      _Item(
                        PhosphorIconsFill.buildings,
                        'Society',
                        m != null && m.inSociety
                            ? '${m.label} · added by the shop'
                            : 'Not in a society yet. Turn on "I live in a society" when you book.',
                        color: AppColors.purple,
                      ),
                    ]),
                    const Label('Your laundry'),
                    _Group([
                      _Item(
                        PhosphorIconsFill.storefront,
                        shop?.name ?? 'Choose your shop',
                        (shop?.address ?? '').isEmpty
                            ? 'Tap to change'
                            : shop!.address,
                        trailing: Text('Change',
                            style: txt(13,
                                w: FontWeight.w700, c: AppColors.primary)),
                        onTap: () =>
                            push(context, ShopPickerPage(customer: me)),
                      ),
                      if (shop != null && shop.phone.isNotEmpty)
                        _Item(PhosphorIconsFill.phone, 'Call the shop',
                            shop.phone,
                            color: AppColors.green,
                            onTap: () => call(shop.phone)),
                      if (shop != null)
                        _Item(PhosphorIconsFill.chatsCircle, 'Help & support',
                            'Quick answers, or chat with the shop',
                            color: AppColors.purple,
                            onTap: () => Shell.tab.value = 2),
                    ]),
                    const SizedBox(height: 18),
                    GhostButton('Sign out',
                        icon: PhosphorIconsBold.signOut,
                        onTap: () => _signOut(context)),
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: () => _delete(context),
                      child: Text('Delete account',
                          style:
                              txt(13.5, w: FontWeight.w600, c: AppColors.red)),
                    ),
                  ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(children: [
          Text(value, style: txt(Sz.h2, w: FontWeight.w800)),
          Text(label, style: txt(11.5, c: AppColors.body)),
        ]),
      );
}

/// Rows in one white card, split by hairlines.
class _Group extends StatelessWidget {
  const _Group(this.items);
  final List<Widget> items;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(Sz.radius),
          border: Border.all(color: kHairline),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 60, color: kHairline),
            items[i],
          ],
        ]),
      );
}

class _Item extends StatelessWidget {
  const _Item(this.icon, this.title, this.sub,
      {this.color = AppColors.primary, this.onTap, this.trailing});
  final IconData icon;
  final String title;
  final String sub;
  final Color color;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            IconTile(icon, color: color, size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: txt(Sz.body + .5, w: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(sub,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: txt(Sz.small, c: AppColors.body, h: 1.35)),
                  ]),
            ),
            if (trailing != null)
              trailing!
            else if (onTap != null)
              const Icon(PhosphorIconsBold.caretRight,
                  size: 15, color: AppColors.faint),
          ]),
        ),
      );
}

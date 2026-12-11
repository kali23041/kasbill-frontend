import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/models.dart';
import '../data/store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'auth.dart';
import 'home.dart';
import 'orders.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: ListenableBuilder(
        listenable: s,
        builder: (context, _) => ListView(padding: EdgeInsets.zero, children: [
          Container(
            padding: EdgeInsets.fromLTRB(
                20, MediaQuery.paddingOf(context).top + 16, 20, 26),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                  colors: [Color(0xFF3B82F6), AppColors.primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
            ),
            child: Column(children: [
              Row(children: [
                Text('Profile',
                    style: txt(22, w: FontWeight.w800, c: Colors.white)),
                const Spacer(),
                CircleBtn(PhosphorIconsBold.gearSix,
                    size: 40,
                    bg: Colors.white24,
                    color: Colors.white,
                    border: false,
                    onTap: () => push(context, const SettingsPage())),
              ]),
              const SizedBox(height: 18),
              Row(children: [
                Avatar(s.userName, size: 70, color: AppColors.purple),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.userName,
                            style:
                                txt(19, w: FontWeight.w800, c: Colors.white)),
                        const SizedBox(height: 3),
                        Text(s.email, style: txt(13, c: Colors.white70)),
                        Text(s.phone, style: txt(13, c: Colors.white70)),
                      ]),
                ),
                CircleBtn(PhosphorIconsBold.pencilSimple,
                    size: 40,
                    onTap: () => push(context, const EditProfilePage())),
              ]),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .15),
                    borderRadius: BorderRadius.circular(18)),
                child: Row(children: [
                  _stat('${s.orders.length}', 'Orders'),
                  _stat('${s.favorites.length}', 'Favorites'),
                  _stat('\$38', 'Saved'),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 10),
          _group('Account', [
            _Item(PhosphorIconsDuotone.receipt, 'My Orders',
                () => push(context, const OrdersPage())),
            _Item(PhosphorIconsDuotone.mapPin, 'Saved Addresses',
                () => push(context, const AddressesPage())),
            _Item(PhosphorIconsDuotone.creditCard, 'Payment Methods',
                () => push(context, const PaymentMethodsPage())),
            _Item(PhosphorIconsDuotone.ticket, 'Offers & Coupons',
                () => push(context, const OffersPage())),
          ]),
          _group('Preferences', [
            _Item(PhosphorIconsDuotone.bell, 'Notifications',
                () => push(context, const NotificationsPage())),
            _Item(PhosphorIconsDuotone.gearSix, 'Settings',
                () => push(context, const SettingsPage())),
            _Item(
                PhosphorIconsDuotone.gift,
                'Invite Friends',
                () =>
                    toast(context, 'Invite link copied: friends.laundry/emma')),
          ]),
          _group('Support', [
            _Item(PhosphorIconsDuotone.question, 'Help Center',
                () => push(context, const HelpPage())),
            _Item(PhosphorIconsDuotone.shieldCheck, 'Privacy Policy',
                () => toast(context, 'Opening privacy policy')),
            _Item(
                PhosphorIconsDuotone.info,
                'About $kAppName',
                () => showAboutDialog(
                      context: context,
                      applicationName: kAppName,
                      applicationVersion: '1.0',
                      applicationIcon: const Logo(size: 48),
                      children: [
                        Text(
                            'Book laundry, ironing and dry cleaning from trusted shops near you.',
                            style: txt(13.5))
                      ],
                    )),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
            child: GhostButton('Log Out',
                icon: PhosphorIconsBold.signOut,
                color: AppColors.red,
                onTap: () => _logout(context)),
          ),
        ]),
      ),
    );
  }

  Widget _stat(String v, String l) => Expanded(
        child: Column(children: [
          Text(v, style: txt(18, w: FontWeight.w800, c: Colors.white)),
          Text(l, style: txt(12, c: Colors.white70)),
        ]),
      );

  Widget _group(String title, List<Widget> items) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(title,
                  style: txt(13, w: FontWeight.w700, c: AppColors.body))),
          Panel(
            padding: EdgeInsets.zero,
            child: Column(children: [
              for (var i = 0; i < items.length; i++) ...[
                items[i],
                if (i < items.length - 1) const Divider(indent: 60),
              ],
            ]),
          ),
        ]),
      );

  void _logout(BuildContext context) => showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Log out?', style: txt(18, w: FontWeight.w700)),
          content: Text(
              'You’ll need to sign in again to book and track orders.',
              style: txt(14, c: AppColors.body)),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.red),
              onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const SignInPage()),
                  (_) => false),
              child: const Text('Log Out'),
            ),
          ],
        ),
      );
}

class _Item extends StatelessWidget {
  const _Item(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ListTile(
        onTap: onTap,
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        title: Text(label, style: txt(14.5, w: FontWeight.w600)),
        trailing: const Icon(PhosphorIconsBold.caretRight,
            size: 16, color: AppColors.faint),
      );
}

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});
  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final s = AppState.instance;
  late final _name = TextEditingController(text: s.userName);
  late final _mail = TextEditingController(text: s.email);
  late final _tel = TextEditingController(text: s.phone);

  @override
  void dispose() {
    _name.dispose();
    _mail.dispose();
    _tel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar:
            AppBar(leading: const BackBtn(), title: const Text('Edit Profile')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          Center(
            child: Stack(children: [
              Avatar(s.userName, size: 100, color: AppColors.purple),
              Positioned(
                right: 0,
                bottom: 0,
                child: CircleBtn(PhosphorIconsFill.camera,
                    size: 34,
                    bg: AppColors.primary,
                    color: Colors.white,
                    border: false,
                    onTap: () => toast(context, 'Photo picker coming soon')),
              ),
            ]),
          ),
          const SizedBox(height: 28),
          Field('Full name', controller: _name, icon: PhosphorIconsBold.user),
          Field('Email',
              controller: _mail,
              icon: PhosphorIconsBold.envelopeSimple,
              keyboard: TextInputType.emailAddress),
          Field('Phone',
              controller: _tel,
              icon: PhosphorIconsBold.phone,
              keyboard: TextInputType.phone),
        ]),
        bottomNavigationBar: BottomBar(
          child: PrimaryButton('Save Changes', onTap: () {
            s.updateProfile(
                name: _name.text.trim(),
                mail: _mail.text.trim(),
                tel: _tel.text.trim());
            Navigator.pop(context);
            toast(context, 'Profile updated');
          }),
        ),
      );
}

class AddressesPage extends StatelessWidget {
  const AddressesPage({super.key, this.pick = false});
  final bool pick;

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
          backgroundColor: AppColors.bg,
          leading: const BackBtn(),
          title: Text(pick ? 'Choose Address' : 'Saved Addresses')),
      body: ListenableBuilder(
        listenable: s,
        builder: (context, _) =>
            ListView(padding: const EdgeInsets.all(20), children: [
          for (var i = 0; i < s.addresses.length; i++)
            Panel(
              margin: const EdgeInsets.only(bottom: 12),
              selected: i == s.addressIndex,
              onTap: () {
                s.selectAddress(i);
                if (pick) Navigator.pop(context);
              },
              child: Row(children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.line)),
                  child: Icon(s.addresses[i].icon,
                      color: AppColors.primary, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.addresses[i].label,
                            style: txt(14.5, w: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(s.addresses[i].line,
                            style: txt(12.5, c: AppColors.body, h: 1.4)),
                      ]),
                ),
                Icon(
                    i == s.addressIndex
                        ? PhosphorIconsFill.radioButton
                        : PhosphorIconsBold.circle,
                    color: i == s.addressIndex
                        ? AppColors.primary
                        : AppColors.faint),
              ]),
            ),
          const SizedBox(height: 4),
          GhostButton('Add New Address',
              icon: PhosphorIconsBold.plus, onTap: () => _add(context)),
        ]),
      ),
    );
  }

  void _add(BuildContext context) {
    final line = TextEditingController();
    var label = 'Home';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              20 +
                  MediaQuery.viewInsetsOf(ctx).bottom +
                  MediaQuery.paddingOf(ctx).bottom),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('New address', style: txt(19, w: FontWeight.w800)),
                const SizedBox(height: 16),
                Wrap(spacing: 8, children: [
                  for (final l in ['Home', 'Office', 'Other'])
                    ChoiceChip(
                      label: Text(l),
                      selected: label == l,
                      showCheckmark: false,
                      onSelected: (_) => set(() => label = l),
                      labelStyle: txt(13,
                          w: FontWeight.w600,
                          c: label == l ? Colors.white : AppColors.ink),
                      selectedColor: AppColors.primary,
                      backgroundColor: Colors.white,
                      shape: const StadiumBorder(
                          side: BorderSide(color: AppColors.line)),
                    ),
                ]),
                const SizedBox(height: 16),
                Field('Full address',
                    controller: line,
                    hint: 'Street, building, apartment, city',
                    icon: PhosphorIconsBold.mapPin),
                PrimaryButton('Save Address', onTap: () {
                  if (line.text.trim().isEmpty) return;
                  AppState.instance.addAddress(Address(
                    label,
                    line.text.trim(),
                    label == 'Home'
                        ? PhosphorIconsFill.house
                        : label == 'Office'
                            ? PhosphorIconsFill.briefcase
                            : PhosphorIconsFill.mapPin,
                  ));
                  Navigator.pop(ctx);
                }),
              ]),
        ),
      ),
    );
  }
}

class PaymentMethodsPage extends StatelessWidget {
  const PaymentMethodsPage({super.key, this.pick = false});
  final bool pick;

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
          backgroundColor: AppColors.bg,
          leading: const BackBtn(),
          title: const Text('Payment Methods')),
      body: ListenableBuilder(
        listenable: s,
        builder: (context, _) =>
            ListView(padding: const EdgeInsets.all(20), children: [
          Container(
            height: 190,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                  colors: [AppColors.ink, Color(0xFF243B7A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text('Friends Pay',
                    style: txt(15, w: FontWeight.w700, c: Colors.white)),
                const Spacer(),
                const Icon(PhosphorIconsFill.contactlessPayment,
                    color: Colors.white, size: 26),
              ]),
              const Spacer(),
              Text('••••  ••••  ••••  4242',
                  style: txt(20, w: FontWeight.w700, c: Colors.white, ls: 2)),
              const SizedBox(height: 14),
              Row(children: [
                Text(s.userName.toUpperCase(),
                    style: txt(12.5,
                        w: FontWeight.w600, c: Colors.white70, ls: 1)),
                const Spacer(),
                Text('09/29',
                    style: txt(12.5, w: FontWeight.w600, c: Colors.white70)),
              ]),
            ]),
          ),
          const SizedBox(height: 20),
          for (final m in paymentMethods)
            Panel(
              margin: const EdgeInsets.only(bottom: 10),
              selected: s.paymentId == m.$1,
              onTap: () {
                s.selectPayment(m.$1);
                if (pick) Navigator.pop(context);
              },
              child: Row(children: [
                Icon(m.$4, color: AppColors.primary, size: 26),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.$2, style: txt(14.5, w: FontWeight.w700)),
                        Text(m.$3, style: txt(12.5, c: AppColors.body)),
                      ]),
                ),
                Icon(
                    s.paymentId == m.$1
                        ? PhosphorIconsFill.radioButton
                        : PhosphorIconsBold.circle,
                    color: s.paymentId == m.$1
                        ? AppColors.primary
                        : AppColors.faint),
              ]),
            ),
          const SizedBox(height: 6),
          GhostButton('Add New Card',
              icon: PhosphorIconsBold.plus,
              onTap: () => toast(context, 'Card setup coming soon')),
        ]),
      ),
    );
  }
}

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          leading: const BackBtn(),
          title: const Text('Notifications'),
          actions: [
            TextButton(
                onPressed: () => toast(context, 'All marked as read'),
                child: Text('Read all',
                    style: txt(13, w: FontWeight.w600, c: AppColors.primary))),
          ],
        ),
        body: ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: notifications.length,
          separatorBuilder: (_, __) => const Divider(indent: 76),
          itemBuilder: (_, i) {
            final n = notifications[i];
            return Container(
              color: n.unread
                  ? AppColors.primarySoft.withValues(alpha: .45)
                  : null,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                      color: n.color.withValues(alpha: .12),
                      shape: BoxShape.circle),
                  child: Icon(n.icon, color: n.color, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(n.title, style: txt(14.5, w: FontWeight.w700)),
                        const SizedBox(height: 3),
                        Text(n.body,
                            style: txt(13, c: AppColors.body, h: 1.45)),
                      ]),
                ),
                const SizedBox(width: 8),
                Column(children: [
                  Text(n.ago, style: txt(11.5, c: AppColors.faint)),
                  if (n.unread) ...[
                    const SizedBox(height: 6),
                    Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                            color: AppColors.primary, shape: BoxShape.circle)),
                  ],
                ]),
              ]),
            );
          },
        ),
      );
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _on = {
    'Order updates': true,
    'Offers & promotions': true,
    'Email receipts': false,
    'Location access': true
  };
  String _lang = 'English';

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
            backgroundColor: AppColors.bg,
            leading: const BackBtn(),
            title: const Text('Settings')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          Panel(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(children: [
              for (final k in _on.keys)
                SwitchListTile(
                  value: _on[k]!,
                  onChanged: (v) => setState(() => _on[k] = v),
                  title: Text(k, style: txt(14.5, w: FontWeight.w600)),
                ),
            ]),
          ),
          const SizedBox(height: 14),
          Panel(
            padding: EdgeInsets.zero,
            child: Column(children: [
              ListTile(
                leading: const Icon(PhosphorIconsBold.translate,
                    color: AppColors.primary),
                title: Text('Language', style: txt(14.5, w: FontWeight.w600)),
                trailing: DropdownButton<String>(
                  value: _lang,
                  underline: const SizedBox(),
                  style: txt(14, c: AppColors.body),
                  items: [
                    for (final l in [
                      'English',
                      'Español',
                      'Français',
                      'हिन्दी'
                    ])
                      DropdownMenuItem(value: l, child: Text(l))
                  ],
                  onChanged: (v) => setState(() => _lang = v!),
                ),
              ),
              const Divider(indent: 56),
              ListTile(
                leading: const Icon(PhosphorIconsBold.lockKey,
                    color: AppColors.primary),
                title: Text('Change password',
                    style: txt(14.5, w: FontWeight.w600)),
                trailing: const Icon(PhosphorIconsBold.caretRight,
                    size: 16, color: AppColors.faint),
                onTap: () => push(context, const ForgotPasswordPage()),
              ),
              const Divider(indent: 56),
              ListTile(
                leading:
                    const Icon(PhosphorIconsBold.trash, color: AppColors.red),
                title: Text('Delete account',
                    style: txt(14.5, w: FontWeight.w600, c: AppColors.red)),
                onTap: () =>
                    toast(context, 'Contact support to delete your account'),
              ),
            ]),
          ),
          const SizedBox(height: 24),
          Center(
              child: Text('$kAppName • Version 1.0',
                  style: txt(12.5, c: AppColors.faint))),
        ]),
      );
}

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});
  static const _faq = [
    (
      'How does pickup work?',
      'Choose a date and a 2-hour slot at checkout. A partner collects your bag at the door and you can follow every step in Track Order.'
    ),
    (
      'How are prices calculated?',
      'Wash services are priced per kg and weighed at the shop. Ironing and dry cleaning are priced per item. You only pay for what we clean.'
    ),
    (
      'What if something is damaged?',
      'Every order is covered up to \$200 per item. Report it from the order within 48 hours and we’ll sort it out.'
    ),
    (
      'Can I cancel an order?',
      'Yes, free of charge until your laundry is picked up. Open the order and tap Cancel Order.'
    ),
    (
      'Do you use eco-friendly detergents?',
      'Most partners do, and you can request fragrance-free or hypoallergenic detergent in the order notes.'
    ),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
            backgroundColor: AppColors.bg,
            leading: const BackBtn(),
            title: const Text('Help Center')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          Row(children: [
            for (final (i, t) in [
              (PhosphorIconsDuotone.chatsCircle, 'Live chat'),
              (PhosphorIconsDuotone.phoneCall, 'Call us'),
              (PhosphorIconsDuotone.envelopeSimple, 'Email'),
            ]) ...[
              Expanded(
                child: Panel(
                  onTap: () => toast(context, '$t: we reply within minutes'),
                  child: Column(children: [
                    Icon(i, color: AppColors.primary, size: 30),
                    const SizedBox(height: 8),
                    Text(t, style: txt(13, w: FontWeight.w700)),
                  ]),
                ),
              ),
              if (t != 'Email') const SizedBox(width: 10),
            ],
          ]),
          const SizedBox(height: 22),
          Text('Frequently asked', style: txt(16, w: FontWeight.w700)),
          const SizedBox(height: 10),
          for (final (q, a) in _faq)
            Panel(
              margin: const EdgeInsets.only(bottom: 10),
              padding: EdgeInsets.zero,
              child: Theme(
                data: Theme.of(context)
                    .copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  title: Text(q, style: txt(14.5, w: FontWeight.w600)),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Text(a, style: txt(13.5, c: AppColors.body, h: 1.55))
                  ],
                ),
              ),
            ),
        ]),
      );
}

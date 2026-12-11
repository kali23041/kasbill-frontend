import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme.dart';
import 'models.dart';

// ───────────────────────── sample catalogue ─────────────────────────

const categories = [
  Category('wash', 'Wash', PhosphorIconsFill.washingMachine, AppColors.primary),
  Category('iron', 'Iron', PhosphorIconsFill.tShirt, AppColors.orange),
  Category('dry', 'Dry Clean', PhosphorIconsFill.coatHanger, AppColors.purple),
  Category('shoes', 'Shoes', PhosphorIconsFill.sneaker, AppColors.green),
  Category('home', 'Home Linen', PhosphorIconsFill.bed, Color(0xFF0EA5E9)),
  Category('express', 'Express', PhosphorIconsFill.lightning, AppColors.red),
];

Category categoryById(String id) => categories.firstWhere((c) => c.id == id);

const _std = [
  Service('s1', 'Wash & Fold', 'wash', 6, 'kg',
      desc: 'Washed, dried and neatly folded'),
  Service('s2', 'Wash & Iron', 'wash', 9, 'kg',
      desc: 'Washed, steam ironed, on hangers'),
  Service('s3', 'Shirt Ironing', 'iron', 1.5, 'pc',
      desc: 'Crisp press, collar and cuffs'),
  Service('s4', 'Trousers Ironing', 'iron', 2, 'pc'),
  Service('s5', 'Suit Dry Clean', 'dry', 18, 'pc',
      desc: '2-piece, gentle solvent clean'),
  Service('s6', 'Dress Dry Clean', 'dry', 14, 'pc'),
  Service('s7', 'Sneaker Clean', 'shoes', 12, 'pair',
      desc: 'Deep clean, deodorise, whiten soles'),
  Service('s8', 'Bedsheet Set', 'home', 8, 'set'),
  Service('s9', 'Curtains', 'home', 10, 'panel'),
  Service('s10', 'Express 6h', 'express', 32, 'bag',
      desc: 'Up to 6 kg back in 6 hours'),
];

List<Service> _pick(List<String> ids) =>
    _std.where((s) => ids.contains(s.id)).toList();

final providers = <Provider>[
  Provider(
    id: 'p1',
    name: 'Signature Laundry Co.',
    address: '520 Atlantic Avenue, Brooklyn, NY 11217',
    rating: 4.9,
    reviews: 2500,
    minutes: 25,
    km: 4.0,
    discount: 20,
    about:
        'Signature Laundry Co. is a premium laundry service designed for busy professionals, families, and individuals who value convenience. We use eco-friendly detergents, separate every order, and deliver it back fresh, folded and on time.',
    manager: 'Victoria Hayes',
    services: _pick(['s1', 's2', 's3', 's4', 's5', 's6', 's7', 's10']),
    categories: ['wash', 'iron', 'dry', 'shoes', 'express'],
    tint: AppColors.primary,
    express: true,
  ),
  Provider(
    id: 'p2',
    name: 'Bubble Bros Laundromat',
    address: '88 Bedford Ave, Brooklyn, NY 11211',
    rating: 4.7,
    reviews: 1240,
    minutes: 18,
    km: 2.3,
    discount: 15,
    about:
        'Your friendly neighbourhood laundromat. Same-day wash & fold, careful ironing and a free pickup on orders over \$25.',
    manager: 'Marcus Lee',
    services: _pick(['s1', 's2', 's3', 's4', 's8', 's9']),
    categories: ['wash', 'iron', 'home'],
    tint: Color(0xFF0EA5E9),
  ),
  Provider(
    id: 'p3',
    name: 'Fresh Press Dry Cleaners',
    address: '14 W 23rd St, New York, NY 10010',
    rating: 4.8,
    reviews: 860,
    minutes: 32,
    km: 6.1,
    discount: 10,
    about:
        'Expert dry cleaning for suits, gowns and delicate fabrics since 1998. Tailoring and stain treatment on request.',
    manager: 'Elena Rossi',
    services: _pick(['s3', 's4', 's5', 's6']),
    categories: ['dry', 'iron'],
    tint: AppColors.purple,
  ),
  Provider(
    id: 'p4',
    name: 'Sole Revival Studio',
    address: '301 Smith St, Brooklyn, NY 11231',
    rating: 4.6,
    reviews: 410,
    minutes: 22,
    km: 3.4,
    discount: 25,
    about:
        'Sneaker and leather care specialists. Deep cleaning, sole whitening and suede restoration.',
    manager: 'Jordan Park',
    services: _pick(['s7', 's1']),
    categories: ['shoes', 'wash'],
    tint: AppColors.green,
  ),
  Provider(
    id: 'p5',
    name: 'Rapid Rinse Express',
    address: '75 Court St, Brooklyn, NY 11201',
    rating: 4.5,
    reviews: 690,
    minutes: 15,
    km: 1.8,
    discount: 0,
    about:
        'In a hurry? Drop it, track it, get it back in 6 hours. Express wash, dry and fold around the clock.',
    manager: 'Aisha Khan',
    services: _pick(['s1', 's2', 's10', 's8']),
    categories: ['express', 'wash', 'home'],
    tint: AppColors.red,
    open: 'Open 24 hours',
    express: true,
  ),
];

Provider providerById(String id) => providers.firstWhere((p) => p.id == id);

const offers = [
  Offer('Weekend Deals!', 'Get Special Offer', 20, 'WEEKEND20',
      [Color(0xFF1A5CFF), Color(0xFF3B82F6)]),
  Offer('First Order', 'Welcome to Friends', 30, 'FRIENDS30',
      [Color(0xFF6A2FD6), Color(0xFF8B5CF6)]),
  Offer('Dry Clean Week', 'Suits & Dresses', 15, 'DRY15',
      [Color(0xFF0E9F6E), Color(0xFF22C55E)]),
];

const reviews = [
  Review(
      'Sophia Turner',
      5,
      'Super fast pickup and my shirts came back perfectly pressed. Highly recommend!',
      '2 days ago'),
  Review(
      'Daniel Brooks',
      4.5,
      'Great quality and friendly staff. Delivery was 15 minutes late but they kept me updated.',
      '1 week ago'),
  Review(
      'Priya Sharma',
      5,
      'Best laundry service in Brooklyn. Clothes smell amazing every time.',
      '2 weeks ago'),
  Review('Tom Walker', 4, 'Good value for wash & fold. Will order again.',
      '1 month ago'),
];

const notifications = [
  AppNotification(
      'Your order is out for delivery',
      'Order #FL-2048 will arrive between 6:00 – 7:00 PM.',
      '5m',
      PhosphorIconsFill.moped,
      AppColors.primary,
      unread: true),
  AppNotification(
      'Weekend deal unlocked',
      'Use WEEKEND20 for 20% off any wash & fold.',
      '2h',
      PhosphorIconsFill.tag,
      AppColors.orange,
      unread: true),
  AppNotification(
      'Order delivered',
      'Order #FL-1987 was delivered. Rate your experience!',
      '1d',
      PhosphorIconsFill.checkCircle,
      AppColors.green),
  AppNotification('Payment successful', '\$42.60 paid with Visa •••• 4242.',
      '1d', PhosphorIconsFill.creditCard, AppColors.purple),
  AppNotification(
      'New provider near you',
      'Rapid Rinse Express is now on Friends Laundry.',
      '3d',
      PhosphorIconsFill.storefront,
      Color(0xFF0EA5E9)),
];

const paymentMethods = [
  ('visa', 'Visa', '•••• 4242', PhosphorIconsFill.creditCard),
  ('mc', 'Mastercard', '•••• 8810', PhosphorIconsFill.creditCard),
  ('gpay', 'Google Pay', 'friends@gmail.com', PhosphorIconsFill.googleLogo),
  ('cash', 'Cash on delivery', 'Pay when it arrives', PhosphorIconsFill.money),
];

const timeSlots = [
  '08:00 – 10:00 AM',
  '10:00 – 12:00 PM',
  '12:00 – 02:00 PM',
  '02:00 – 04:00 PM',
  '04:00 – 06:00 PM',
  '06:00 – 08:00 PM',
];

// ───────────────────────── app state ─────────────────────────

class AppState extends ChangeNotifier {
  AppState._() {
    _seedOrders();
  }
  static final instance = AppState._();

  String userName = 'Emma Wilson';
  String email = 'emma.wilson@mail.com';
  String phone = '+1 (555) 214-7788';
  String city = 'New York, USA';

  final favorites = <String>{'p1', 'p3'};
  final cart = <CartLine>[];
  final orders = <Order>[];
  final addresses = <Address>[
    const Address('Home', '221 Park Place, Apt 4B, Brooklyn, NY 11238',
        PhosphorIconsFill.house),
    const Address('Office', '1 World Trade Center, Fl 52, New York, NY 10007',
        PhosphorIconsFill.briefcase),
  ];
  int addressIndex = 0;
  String paymentId = 'visa';
  String? promo;

  Address get address => addresses[addressIndex];

  // favourites
  bool isFav(String id) => favorites.contains(id);
  void toggleFav(String id) {
    favorites.contains(id) ? favorites.remove(id) : favorites.add(id);
    notifyListeners();
  }

  // cart (one provider at a time, like most delivery apps)
  Provider? get cartProvider => cart.isEmpty ? null : cart.first.provider;
  int get cartCount => cart.fold(0, (a, l) => a + l.qty);
  int qtyOf(Service s) =>
      cart.where((l) => l.service.id == s.id).fold(0, (a, l) => a + l.qty);

  bool setQty(Provider p, Service s, int qty) {
    if (cartProvider != null && cartProvider!.id != p.id) return false;
    final i = cart.indexWhere((l) => l.service.id == s.id);
    if (qty <= 0) {
      if (i >= 0) cart.removeAt(i);
    } else if (i >= 0) {
      cart[i].qty = qty;
    } else {
      cart.add(CartLine(p, s, qty));
    }
    notifyListeners();
    return true;
  }

  void clearCart() {
    cart.clear();
    promo = null;
    notifyListeners();
  }

  double get subtotal => cart.fold(0, (a, l) => a + l.total);
  double get delivery => cart.isEmpty || subtotal >= 40 ? 0 : 3.99;
  double get discount {
    final p = cartProvider;
    var d = 0.0;
    if (p != null && p.discount > 0) d += subtotal * p.discount / 100;
    if (promo != null) {
      final o = offers.where((o) => o.code == promo);
      if (o.isNotEmpty) d += subtotal * o.first.percent / 100 * .5;
    }
    return d;
  }

  double get serviceFee => cart.isEmpty ? 0 : 1.5;
  double get total =>
      (subtotal - discount + delivery + serviceFee).clamp(0, 1e9);

  bool applyPromo(String code) {
    final ok = offers.any((o) => o.code == code.trim().toUpperCase());
    promo = ok ? code.trim().toUpperCase() : null;
    notifyListeners();
    return ok;
  }

  Order placeOrder(DateTime day, String slot) {
    final o = Order(
      id: 'FL-${2050 + orders.length}',
      provider: cartProvider!,
      lines: cart.map((l) => CartLine(l.provider, l.service, l.qty)).toList(),
      pickup: day,
      slot: slot,
      address: address,
      payment: paymentMethods.firstWhere((p) => p.$1 == paymentId).$2,
      status: OrderStatus.placed,
      total: total,
    );
    orders.insert(0, o);
    clearCart();
    return o;
  }

  void cancel(Order o) {
    o.status = OrderStatus.cancelled;
    notifyListeners();
  }

  void addAddress(Address a) {
    addresses.add(a);
    addressIndex = addresses.length - 1;
    notifyListeners();
  }

  void selectAddress(int i) {
    addressIndex = i;
    notifyListeners();
  }

  void selectPayment(String id) {
    paymentId = id;
    notifyListeners();
  }

  void updateProfile({String? name, String? mail, String? tel}) {
    userName = name ?? userName;
    email = mail ?? email;
    phone = tel ?? phone;
    notifyListeners();
  }

  void _seedOrders() {
    final p1 = providers[0], p2 = providers[1], p3 = providers[2];
    final now = DateTime.now();
    orders.addAll([
      Order(
        id: 'FL-2048',
        provider: p1,
        lines: [
          CartLine(p1, p1.services[0], 4),
          CartLine(p1, p1.services[2], 6)
        ],
        pickup: now,
        slot: '06:00 – 08:00 PM',
        address: addresses[0],
        payment: 'Visa',
        status: OrderStatus.outForDelivery,
        total: 35.10,
      ),
      Order(
        id: 'FL-2031',
        provider: p3,
        lines: [CartLine(p3, p3.services[2], 1)],
        pickup: now.add(const Duration(days: 1)),
        slot: '10:00 – 12:00 PM',
        address: addresses[1],
        payment: 'Google Pay',
        status: OrderStatus.washing,
        total: 17.70,
      ),
      Order(
        id: 'FL-1987',
        provider: p2,
        lines: [
          CartLine(p2, p2.services[0], 5),
          CartLine(p2, p2.services[4], 1)
        ],
        pickup: now.subtract(const Duration(days: 3)),
        slot: '08:00 – 10:00 AM',
        address: addresses[0],
        payment: 'Visa',
        status: OrderStatus.delivered,
        total: 42.60,
      ),
      Order(
        id: 'FL-1940',
        provider: p1,
        lines: [CartLine(p1, p1.services[4], 1)],
        pickup: now.subtract(const Duration(days: 12)),
        slot: '02:00 – 04:00 PM',
        address: addresses[0],
        payment: 'Cash on delivery',
        status: OrderStatus.cancelled,
        total: 15.90,
      ),
    ]);
  }
}

String money(double v) => '\$${v.toStringAsFixed(2)}';

import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme.dart';
import 'location.dart';

// Everything here lives in the Friends Laundry Firebase project, next to the
// billing app's data:
// - customers/{email}                      the customer's own profile
// - users/{shop}/appSettings/public        a shop's listing for this app
// - users/{shop}/appCustomers/{email}      the shop's note of the customer
//                                          (society and flat, set by shop)
// - users/{shop}/onlineOrders/{id}         an order; the shop's pickups

String _s(Object? v) => v is String ? v.trim() : '';
DateTime? _d(Object? v) => v is Timestamp ? v.toDate() : null;
double _n(Object? v) => v is num && v.isFinite ? v.toDouble() : 0;

/// A service a shop offers in the app: Wash & Fold, Dry clean…
class AppService {
  const AppService(this.name, {this.note = '', this.icon = 'wash'});
  final String name;
  final String note;
  final String icon;

  static AppService? from(Object? raw) {
    if (raw is String && raw.trim().isNotEmpty) return AppService(raw.trim());
    if (raw is! Map) return null;
    final name = _s(raw['name']);
    if (name.isEmpty) return null;
    return AppService(name,
        note: _s(raw['note']),
        icon: _s(raw['icon']).isEmpty ? 'wash' : _s(raw['icon']));
  }

  IconData get iconData => serviceIcon(icon);
  Color get color => serviceColor(icon);
}

IconData serviceIcon(String code) => switch (code) {
      'iron' => PhosphorIconsFill.tShirt,
      'dry' => PhosphorIconsFill.coatHanger,
      'shoes' => PhosphorIconsFill.sneaker,
      'home' => PhosphorIconsFill.bed,
      'express' => PhosphorIconsFill.lightning,
      'steam' => PhosphorIconsFill.drop,
      'other' => PhosphorIconsFill.sparkle,
      _ => PhosphorIconsFill.washingMachine,
    };

Color serviceColor(String code) => switch (code) {
      'iron' => AppColors.orange,
      'dry' => AppColors.purple,
      'shoes' => AppColors.green,
      'home' => const Color(0xFF0EA5E9),
      'express' => AppColors.red,
      'steam' => const Color(0xFF14B8A6),
      'other' => const Color(0xFFDB2777),
      _ => AppColors.primary,
    };

/// A society a shop serves, for customers to say where they live.
class AppSociety {
  const AppSociety(this.id, this.name, {this.area = '', this.wings = const []});
  final String id;
  final String name;
  final String area;
  final List<String> wings;

  static AppSociety? from(Object? raw) {
    if (raw is! Map) return null;
    final id = _s(raw['id']);
    final name = _s(raw['name']);
    if (id.isEmpty || name.isEmpty) return null;
    final wings = raw['wings'];
    return AppSociety(id, name,
        area: _s(raw['area']),
        wings: wings is List
            ? [
                for (final w in wings)
                  if (_s(w).isNotEmpty) _s(w)
              ]
            : const []);
  }
}

/// A shop's listing: users/{shop}/appSettings/public, kept by the shop in
/// the billing app (Customer app → Settings).
class AppShop {
  const AppShop({
    required this.key,
    required this.name,
    this.phone = '',
    this.address = '',
    this.area = '',
    this.accepting = true,
    this.services = const [],
    this.slots = const [],
    this.notice = '',
    this.societies = const [],
    this.hours = '',
    this.days = 7,
    this.everywhere = true,
    this.lat,
    this.lng,
    this.radiusKm = 5,
    this.areas = const [],
    this.otpPickup = true,
    this.otpDelivery = true,
  });

  final String key;
  final String name;
  final String phone;
  final String address;
  final String area;
  final bool accepting;
  final List<AppService> services;
  final List<String> slots;
  final String notice;
  final List<AppSociety> societies;
  final String hours;

  /// How many days ahead a pickup may be booked.
  final int days;

  /// No area limit. Otherwise the shop serves within [radiusKm] of
  /// [lat], [lng], and the [areas] (names or pincodes) it lists.
  final bool everywhere;
  final double? lat;
  final double? lng;
  final double radiusKm;
  final List<String> areas;

  /// The customer reads a code to the delivery boy at pickup and at
  /// delivery; the shop may turn either off.
  final bool otpPickup;
  final bool otpDelivery;

  bool get placed => lat != null && lng != null;

  /// Kilometres from the shop to [la], [ln]; null when either is unknown.
  double? kmTo(double? la, double? ln) =>
      placed && la != null && ln != null ? kmBetween(lat!, lng!, la, ln) : null;

  /// Whether the shop reaches a customer at [la], [ln], with [pincode]
  /// and [text] (an address or area name).
  Coverage reach(
      {double? la, double? ln, String pincode = '', String text = ''}) {
    if (everywhere || (!placed && areas.isEmpty)) return Coverage.yes;
    final km = kmTo(la, ln);
    if (km != null && km <= radiusKm) return Coverage.yes;
    final hay = '$pincode ${pincodeIn(text)} $text'.toLowerCase();
    for (final a in areas) {
      final k = a.trim().toLowerCase();
      if (k.isNotEmpty && hay.contains(k)) return Coverage.yes;
    }
    // Far by the map, or nothing to go by.
    if (km != null) return Coverage.no;
    if (placed) return Coverage.unknown;
    return pincode.isEmpty && text.trim().isEmpty
        ? Coverage.unknown
        : Coverage.no;
  }

  Coverage reachOf(Customer c, {String address = ''}) => reach(
      la: c.lat,
      ln: c.lng,
      pincode: c.pincode,
      text: [address, c.address, c.locality]
          .where((s) => s.isNotEmpty)
          .join(' '));

  static const defaultSlots = [
    '9 AM – 11 AM',
    '11 AM – 1 PM',
    '4 PM – 6 PM',
    '6 PM – 8 PM',
  ];

  static const defaultServices = [
    AppService('Wash & Fold', note: 'Washed, dried and folded', icon: 'wash'),
    AppService('Wash & Iron', note: 'Washed and steam ironed', icon: 'wash'),
    AppService('Ironing', note: 'Crisp press, on hangers', icon: 'iron'),
    AppService('Dry Clean', note: 'Suits, sarees, delicate wear', icon: 'dry'),
  ];

  List<String> get pickupSlots => slots.isEmpty ? defaultSlots : slots;
  List<AppService> get offered => services.isEmpty ? defaultServices : services;

  AppSociety? society(String id) {
    for (final s in societies) {
      if (s.id == id) return s;
    }
    return null;
  }

  factory AppShop.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? const {};
    final services = m['services'];
    final slots = m['slots'];
    final societies = m['societies'];
    final days = m['days'];
    final place = m['location'];
    return AppShop(
      key: d.reference.parent.parent?.id ?? '',
      name: _s(m['shopName']).isEmpty ? kAppName : _s(m['shopName']),
      phone: _s(m['phone']),
      address: _s(m['address']),
      area: _s(m['area']),
      accepting: m['accepting'] != false,
      services: services is List
          ? [
              for (final s in services)
                if (AppService.from(s) case final x?) x
            ]
          : const [],
      slots: slots is List
          ? [
              for (final s in slots)
                if (_s(s).isNotEmpty) _s(s)
            ]
          : const [],
      notice: _s(m['notice']),
      societies: societies is List
          ? [
              for (final s in societies)
                if (AppSociety.from(s) case final x?) x
            ]
          : const [],
      hours: _s(m['hours']),
      days: days is num && days >= 1 ? days.toInt().clamp(1, 30) : 7,
      everywhere: m['everywhere'] != false,
      lat: place is Map && place['lat'] is num
          ? (place['lat'] as num).toDouble()
          : null,
      lng: place is Map && place['lng'] is num
          ? (place['lng'] as num).toDouble()
          : null,
      radiusKm: m['radiusKm'] is num && (m['radiusKm'] as num) > 0
          ? (m['radiusKm'] as num).toDouble()
          : 5,
      areas: m['areas'] is List
          ? [
              for (final a in m['areas'] as List)
                if (_s(a).isNotEmpty) _s(a)
            ]
          : const [],
      otpPickup: m['otpPickup'] != false,
      otpDelivery: m['otpDelivery'] != false,
    );
  }
}

enum Coverage { yes, no, unknown }

/// customers/{email}: who the customer is. The doc id is the email.
class Customer {
  const Customer({
    required this.email,
    this.name = '',
    this.phone = '',
    this.address = '',
    this.landmark = '',
    this.shop = '',
    this.photo = '',
    this.lat,
    this.lng,
    this.pincode = '',
    this.locality = '',
  });

  final String email;
  final String name;
  final String phone;
  final String address;
  final String landmark;

  /// The shop the customer orders from (its users/{shop} key).
  final String shop;
  final String photo;

  /// Where the phone last found the customer.
  final double? lat;
  final double? lng;
  final String pincode;
  final String locality;

  bool get located => lat != null && lng != null;

  bool get complete => name.isNotEmpty && phone.length == 10;

  factory Customer.fromMap(String email, Map<String, dynamic> m) => Customer(
        email: email,
        name: _s(m['name']),
        phone: _s(m['phone']),
        address: _s(m['address']),
        landmark: _s(m['landmark']),
        shop: _s(m['shop']),
        photo: _s(m['photo']),
        lat: m['location'] is Map && (m['location'] as Map)['lat'] is num
            ? ((m['location'] as Map)['lat'] as num).toDouble()
            : null,
        lng: m['location'] is Map && (m['location'] as Map)['lng'] is num
            ? ((m['location'] as Map)['lng'] as num).toDouble()
            : null,
        pincode: _s(m['pincode']),
        locality: _s(m['locality']),
      );
}

/// users/{shop}/appCustomers/{email}: the society flat the shop put the
/// customer in. Only the shop writes it.
class Membership {
  const Membership({
    this.societyId = '',
    this.societyName = '',
    this.wing = '',
    this.flatNo = '',
    this.address = '',
    this.demo = false,
  });

  final String societyId;
  final String societyName;
  final String wing;

  /// `A-101`.
  final String flatNo;
  final String address;

  /// A demo login the shop made: books from anywhere.
  final bool demo;

  bool get inSociety => societyId.isNotEmpty && flatNo.isNotEmpty;

  String get label => [if (flatNo.isNotEmpty) 'Flat $flatNo', societyName]
      .where((s) => s.isNotEmpty)
      .join(', ');

  factory Membership.fromMap(Map<String, dynamic> m) => Membership(
        societyId: _s(m['societyId']),
        societyName: _s(m['societyName']),
        wing: _s(m['wing']),
        flatNo: _s(m['flatNo']),
        address: _s(m['address']),
        demo: m['demo'] == true,
      );
}

/// Where an order stands, as the customer sees it.
enum Stage {
  placed,
  confirmed,
  pickupOnWay,
  pickedUp,
  billed,
  outForDelivery,
  delivered,
  cancelled
}

extension StageX on Stage {
  String get label => const {
        Stage.placed: 'Order placed',
        Stage.confirmed: 'Confirmed',
        Stage.pickupOnWay: 'Pickup on the way',
        Stage.pickedUp: 'Picked up · In cleaning',
        Stage.billed: 'Bill ready',
        Stage.outForDelivery: 'Out for delivery',
        Stage.delivered: 'Delivered',
        Stage.cancelled: 'Cancelled',
      }[this]!;

  Color get color => switch (this) {
        Stage.delivered => AppColors.green,
        Stage.cancelled => AppColors.red,
        Stage.placed => AppColors.orange,
        _ => AppColors.primary,
      };

  IconData get icon => switch (this) {
        Stage.placed => PhosphorIconsBold.receipt,
        Stage.confirmed => PhosphorIconsBold.checks,
        Stage.pickupOnWay => PhosphorIconsBold.moped,
        Stage.pickedUp => PhosphorIconsBold.washingMachine,
        Stage.billed => PhosphorIconsBold.tShirt,
        Stage.outForDelivery => PhosphorIconsBold.truck,
        Stage.delivered => PhosphorIconsBold.checkCircle,
        Stage.cancelled => PhosphorIconsBold.xCircle,
      };
}

class BillLine {
  const BillLine(this.name, this.qty, this.amount,
      {this.rate = 0, this.unit = ''});
  final String name;
  final double qty;
  final double amount;
  final double rate;
  final String unit;
}

/// One order: users/{shop}/onlineOrders/{id}. The customer writes it once;
/// after that the shop and its delivery boys move it along.
class AppOrder {
  const AppOrder({
    required this.id,
    required this.shop,
    this.shopName = '',
    this.status = 'new',
    this.services = const [],
    this.items = '',
    this.note = '',
    this.address = '',
    this.pickupAt,
    this.pickupSlot = '',
    this.bags = 0,
    this.createdAt,
    this.acceptedAt,
    this.pickupOnTheWayAt,
    this.pickedUpAt,
    this.billedAt,
    this.outForDeliveryAt,
    this.deliveredAt,
    this.cancelledAt,
    this.cancelledBy = '',
    this.billNo = '',
    this.billTotal = 0,
    this.billPaid = 0,
    this.billBalance = 0,
    this.billLines = const [],
    this.boyName = '',
    this.boyPhone = '',
    this.societyName = '',
    this.flatNo = '',
    this.pickupOtp = '',
    this.deliveryOtp = '',
    this.source = '',
    this.billDiscount = 0,
    this.billAt,
    this.billBy = '',
  });

  final String id;
  final String shop;
  final String shopName;
  final String status;
  final List<String> services;
  final String items;
  final String note;
  final String address;
  final DateTime? pickupAt;
  final String pickupSlot;
  final int bags;
  final DateTime? createdAt;
  final DateTime? acceptedAt;
  final DateTime? pickupOnTheWayAt;
  final DateTime? pickedUpAt;
  final DateTime? billedAt;
  final DateTime? outForDeliveryAt;
  final DateTime? deliveredAt;
  final DateTime? cancelledAt;
  final String cancelledBy;
  final String billNo;
  final double billTotal;
  final double billPaid;
  final double billBalance;
  final List<BillLine> billLines;
  final String boyName;
  final String boyPhone;
  final String societyName;
  final String flatNo;

  /// Codes to read out to the delivery boy: when he takes the clothes, and
  /// when he brings them back.
  final String pickupOtp;
  final String deliveryOtp;

  /// 'app' when booked here; the shop's own orders carry no code.
  final String source;
  final double billDiscount;

  /// When the shop or the boy last made or changed the bill, and who.
  final DateTime? billAt;
  final String billBy;

  /// The code to show now, with what it is for; null when none is due, or
  /// when [shop] has turned that code off since the booking.
  (String, String)? otpNow([AppShop? shop]) {
    if (source.isNotEmpty && source != 'app') return null;
    final st = stage;
    if (pickupOtp.isNotEmpty &&
        (shop?.otpPickup ?? true) &&
        (st == Stage.placed ||
            st == Stage.confirmed ||
            st == Stage.pickupOnWay)) {
      return ('Pickup OTP', pickupOtp);
    }
    if (deliveryOtp.isNotEmpty &&
        (shop?.otpDelivery ?? true) &&
        (st == Stage.pickedUp ||
            st == Stage.billed ||
            st == Stage.outForDelivery)) {
      return ('Delivery OTP', deliveryOtp);
    }
    return null;
  }

  String get ref =>
      id.substring(0, id.length < 6 ? id.length : 6).toUpperCase();
  bool get hasBill => billNo.isNotEmpty || billTotal > 0;

  Stage get stage {
    if (status == 'cancelled') return Stage.cancelled;
    if (status == 'delivered') return Stage.delivered;
    if (outForDeliveryAt != null) return Stage.outForDelivery;
    if (status == 'picked_up') return hasBill ? Stage.billed : Stage.pickedUp;
    if (status == 'accepted') {
      return pickupOnTheWayAt != null ? Stage.pickupOnWay : Stage.confirmed;
    }
    return Stage.placed;
  }

  bool get active => stage != Stage.delivered && stage != Stage.cancelled;

  /// The customer may call it off until a delivery boy takes the pickup;
  /// after that they call the shop.
  bool get cancellable =>
      (status == 'new' || status == 'accepted') &&
      pickedUpAt == null &&
      pickupOnTheWayAt == null &&
      boyName.isEmpty;

  String get what => services.isNotEmpty ? services.join(', ') : items;

  factory AppOrder.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? const {};
    final services = m['services'];
    final bill = m['bill'] is Map
        ? Map<String, dynamic>.from(m['bill'] as Map)
        : const <String, dynamic>{};
    final lines = bill['lines'];
    final society = m['society'] is Map ? m['society'] as Map : const {};
    final total = _n(bill['total']);
    final paid =
        bill.containsKey('paid') ? _n(bill['paid']) : _n(m['collectedAtDoor']);
    final bags = m['bags'];
    return AppOrder(
      id: d.id,
      shop: d.reference.parent.parent?.id ?? '',
      shopName: _s(m['shopName']),
      status: _s(m['status']).isEmpty ? 'new' : _s(m['status']),
      services: services is List
          ? [
              for (final s in services)
                if (_s(s).isNotEmpty) _s(s)
            ]
          : const [],
      items: _s(m['items']),
      note: _s(m['note']),
      address: _s(m['address']),
      pickupAt: _d(m['pickupAt']),
      pickupSlot: _s(m['pickupSlot']),
      bags: bags is num ? bags.toInt() : 0,
      createdAt: _d(m['createdAt']),
      acceptedAt: _d(m['acceptedAt']),
      pickupOnTheWayAt: _d(m['pickupOnTheWayAt']),
      pickedUpAt: _d(m['pickedUpAt']),
      billedAt: _d(m['billedAt']),
      outForDeliveryAt: _d(m['outForDeliveryAt']),
      deliveredAt: _d(m['deliveredAt']),
      cancelledAt: _d(m['cancelledAt']),
      cancelledBy: _s(m['cancelledBy']),
      billNo: _s(m['billNo']).isNotEmpty ? _s(m['billNo']) : _s(bill['no']),
      billTotal: total,
      billPaid: paid,
      billBalance: bill.containsKey('balance')
          ? _n(bill['balance'])
          : (total - paid).clamp(0, double.infinity).toDouble(),
      billLines: lines is List
          ? [
              for (final l in lines)
                if (l is Map)
                  BillLine(_s(l['name']), _n(l['qty']), _n(l['amount']),
                      rate: _n(l['rate']), unit: _s(l['unit'])),
            ]
          : const [],
      boyName: _s(m['partnerName']),
      boyPhone: _s(m['partnerPhone']),
      societyName: _s(society['name']),
      flatNo: _s(society['flatNo']),
      pickupOtp: _s(m['pickupOtp']),
      deliveryOtp: _s(m['deliveryOtp']),
      source: _s(m['source']),
      billDiscount: _n(bill['discount']),
      billAt: _d(bill['at']),
      billBy: _s(bill['by']),
    );
  }
}

/// Reads and writes this app's data.
class Api {
  Api._();

  static FirebaseFirestore get _db => FirebaseFirestore.instance;

  static DocumentReference<Map<String, dynamic>> customerDoc(String email) =>
      _db.collection('customers').doc(email);

  static Stream<Customer?> customer(String email) => customerDoc(email)
      .snapshots()
      .map((d) => d.exists ? Customer.fromMap(email, d.data()!) : null);

  static Future<void> saveCustomer(String email, Map<String, dynamic> data) =>
      customerDoc(email).set(
          {...data, 'updatedAt': FieldValue.serverTimestamp()},
          SetOptions(merge: true));

  /// Every shop taking orders from this app.
  static Stream<List<AppShop>> shops() => _db
      .collectionGroup('appSettings')
      .where('public', isEqualTo: true)
      .snapshots()
      .map((s) => [
            for (final d in s.docs)
              if (d.id == 'public' && d.reference.parent.parent != null)
                AppShop.fromDoc(d),
          ]..sort(
              (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())));

  static Stream<AppShop?> shop(String key) => _db
      .doc('users/$key/appSettings/public')
      .snapshots()
      .map((d) => d.exists ? AppShop.fromDoc(d) : null);

  static Stream<Membership?> membership(String shop, String email) => _db
      .doc('users/$shop/appCustomers/$email')
      .snapshots()
      .map((d) => d.exists ? Membership.fromMap(d.data()!) : null)
      .transform(StreamTransformer.fromHandlers(
        // Not set up yet, or the rules are not out: no society.
        handleError: (_, __, sink) => sink.add(null),
      ));

  /// The customer's orders at every shop, newest first.
  static Stream<List<AppOrder>> orders(String email) => _db
      .collectionGroup('onlineOrders')
      .where('customerEmail', isEqualTo: email)
      .orderBy('createdAt', descending: true)
      .limit(60)
      .snapshots()
      .map((s) => [for (final d in s.docs) AppOrder.fromDoc(d)]);

  static Stream<AppOrder?> order(String shop, String id) => _db
      .doc('users/$shop/onlineOrders/$id')
      .snapshots()
      .map((d) => d.exists ? AppOrder.fromDoc(d) : null);

  /// Books a pickup at [shop]. Returns the order id. The order lands in the
  /// shop's pickups (onlineOrders) like any other online order.
  static Future<String> book({
    required AppShop shop,
    required Customer customer,
    required List<String> services,
    required DateTime pickupAt,
    required String slot,
    required String address,
    String landmark = '',
    String note = '',
    int bags = 0,
    AppSociety? society,
    String wing = '',
    String flatNo = '',
    bool member = false,
    Spot? at,
  }) async {
    final ref = _db.collection('users/${shop.key}/onlineOrders').doc();
    final flat = flatNo.trim().toUpperCase();
    final fullFlat =
        wing.isNotEmpty && flat.isNotEmpty && !flat.startsWith('$wing-')
            ? '$wing-$flat'
            : flat;
    final where = [
      if (society != null && fullFlat.isNotEmpty)
        'Flat $fullFlat, ${society.name}',
      address.trim(),
      if (landmark.trim().isNotEmpty) 'Near ${landmark.trim()}',
    ].where((s) => s.isNotEmpty).join(', ');
    final data = <String, dynamic>{
      'source': 'app',
      'schema': 1,
      'status': 'new',
      'customerEmail': customer.email,
      'customerName': customer.name,
      'customerPhone': customer.phone,
      'shopName': shop.name,
      'services': services,
      'items': services.join(', '),
      'note': note.trim(),
      'address': where,
      'pickupAt': Timestamp.fromDate(pickupAt),
      'pickupSlot': slot,
      // Read out to the boy: one when he takes the clothes, one when he
      // brings them back.
      if (at != null) 'location': {'lat': at.lat, 'lng': at.lng},
      if (at != null && at.pincode.isNotEmpty) 'pincode': at.pincode,
      if (shop.otpPickup) 'pickupOtp': _otp(),
      if (shop.otpDelivery) 'deliveryOtp': _otp(),
      if (bags > 0) 'bags': bags,
      if (society != null && fullFlat.isNotEmpty)
        'society': {
          'id': society.id,
          'name': society.name,
          'wing': wing,
          'flatNo': fullFlat,
          // Already the shop's member, or asking to be put in that flat.
          'member': member,
        },
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    // Offline, the order waits on the phone and goes when it can.
    await ref.set(data).timeout(const Duration(seconds: 20), onTimeout: () {});
    return ref.id;
  }

  static String _otp() => (1000 + Random.secure().nextInt(9000)).toString();

  static Future<void> cancel(AppOrder o) =>
      _db.doc('users/${o.shop}/onlineOrders/${o.id}').update({
        'status': 'cancelled',
        'cancelledBy': 'customer',
        'cancelledAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
}

// ───────────────────────── small formatting ─────────────────────────

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec'
];
const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String dayLabel(DateTime d, {DateTime? now}) {
  final t = now ?? DateTime.now();
  final a = DateTime(t.year, t.month, t.day);
  final b = DateTime(d.year, d.month, d.day);
  final diff = b.difference(a).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Tomorrow';
  if (diff == -1) return 'Yesterday';
  return '${_days[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}';
}

/// Like 12 Dec.
String shortDate(DateTime d) => '${d.day} ${_months[d.month - 1]}';

String timeLabel(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m ${d.hour < 12 ? 'AM' : 'PM'}';
}

String whenLabel(DateTime d) => '${dayLabel(d)}, ${timeLabel(d)}';

String rupees(double v) =>
    '₹${v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2)}';

/// The hour a slot like "4 PM – 6 PM" or "10:30 AM - 12 PM" starts, as
/// (hour, minute); null when it says no time.
(int, int)? slotStart(String slot) {
  final m = RegExp(r'(\d{1,2})(?::(\d{2}))?\s*([AaPp][Mm])?').firstMatch(slot);
  if (m == null) return null;
  var h = int.parse(m.group(1)!);
  final min = int.tryParse(m.group(2) ?? '') ?? 0;
  final ap = (m.group(3) ?? '').toLowerCase();
  if (ap == 'pm' && h < 12) h += 12;
  if (ap == 'am' && h == 12) h = 0;
  if (h > 23 || min > 59) return null;
  return (h, min);
}

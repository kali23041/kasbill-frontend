import 'package:cloud_firestore/cloud_firestore.dart';

import 'data.dart';

// Help for customers: a bot answers the usual questions from the list
// below; anything else becomes a chat with the shop, kept at
// users/{shop}/appTickets/{id} with its messages under it. The shop answers
// in the billing app (Customer app → Chats).

String _s(Object? v) => v is String ? v.trim() : '';
DateTime? _d(Object? v) => v is Timestamp ? v.toDate() : null;

class Faq {
  const Faq(this.question, this.answer, this.words);
  final String question;
  final String answer;

  /// Words in a typed question that point here.
  final List<String> words;
}

/// The bot's answers. [shop] fills in its hours and phone.
List<Faq> faqsFor(AppShop? shop) {
  final name = shop?.name ?? 'the shop';
  final phone = shop?.phone ?? '';
  final hours = shop?.hours ?? '';
  return [
    const Faq(
        'What are your prices?',
        'There is no fixed price at booking. When the delivery boy or the shop counts your clothes, they make the bill, and you see it in your order straight away, line by line. If anything changes, the bill in the app changes with it.',
        [
          'price',
          'rate',
          'cost',
          'charge',
          'kitna',
          'bill',
          'amount',
          'paisa',
          'rupee',
          'fees'
        ]),
    const Faq(
        'What is the OTP for?',
        'Each order has two codes. Tell the Pickup OTP to the delivery boy when he takes your clothes, and the Delivery OTP when he brings them back. He cannot finish without it, so your clothes go only to you. You find both in the order.',
        ['otp', 'code', 'pin', 'verify', 'verification']),
    const Faq(
        'When will my clothes come back?',
        'Usually in 2 to 3 days; dry cleaning can take a little longer. Open Orders to see where your order is right now. You will see "Out for delivery" when it leaves the shop.',
        [
          'when',
          'time',
          'days',
          'late',
          'delay',
          'return',
          'deliver',
          'kab',
          'ready',
          'status',
          'track'
        ]),
    const Faq(
        'How do I cancel an order?',
        'Open the order and tap Cancel order. You can cancel until a delivery boy is on his way. After that, talk to us here or call the shop.',
        ['cancel', 'stop', 'nahi chahiye']),
    const Faq(
        'How do I pay?',
        'Pay the delivery boy in cash or by UPI when he brings your clothes back, or pay at the shop. Your order shows what is paid and what is left.',
        [
          'pay',
          'upi',
          'cash',
          'gpay',
          'phonepe',
          'paytm',
          'payment',
          'online'
        ]),
    const Faq(
        'Can I change the pickup time or address?',
        'Cancel the order and book again with the new time or address, if no delivery boy is on his way yet. Otherwise, talk to an agent and we will sort it out.',
        ['change', 'reschedule', 'address', 'slot', 'time change', 'edit']),
    const Faq(
        'Do you serve my area?',
        'When you book, the app checks your location. If we do not reach you yet, it says so on the booking page. We are adding new areas all the time.',
        [
          'area',
          'location',
          'serve',
          'service',
          'pincode',
          'available',
          'near'
        ]),
    Faq(
        'What are the shop timings and number?',
        [
          if (hours.isNotEmpty) '$name is open $hours.',
          if (phone.isNotEmpty) 'Call $phone.',
          if (hours.isEmpty && phone.isEmpty)
            'You can call the shop from the Home tab.',
        ].join(' '),
        const [
          'timing',
          'open',
          'close',
          'hours',
          'phone',
          'number',
          'contact',
          'call'
        ]),
  ];
}

/// The best answer for [question], or null when the bot does not know.
Faq? answerFor(String question, List<Faq> faqs) {
  final q = question.toLowerCase();
  Faq? best;
  var score = 0;
  for (final f in faqs) {
    final n = f.words.where(q.contains).length;
    if (n > score) {
      score = n;
      best = f;
    }
  }
  return best;
}

class Ticket {
  const Ticket({
    required this.id,
    required this.shop,
    this.subject = '',
    this.orderRef = '',
    this.status = 'open',
    this.lastText = '',
    this.lastFrom = '',
    this.unread = 0,
    this.updatedAt,
  });

  final String id;
  final String shop;
  final String subject;
  final String orderRef;
  final String status;
  final String lastText;
  final String lastFrom;

  /// The shop's messages the customer has not seen.
  final int unread;
  final DateTime? updatedAt;

  bool get open => status != 'closed';

  factory Ticket.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? const {};
    final unread = m['unreadCustomer'];
    return Ticket(
      id: d.id,
      shop: d.reference.parent.parent?.id ?? '',
      subject: _s(m['subject']),
      orderRef: _s(m['orderRef']),
      status: _s(m['status']).isEmpty ? 'open' : _s(m['status']),
      lastText: _s(m['lastText']),
      lastFrom: _s(m['lastFrom']),
      unread: unread is num ? unread.toInt() : 0,
      updatedAt: _d(m['updatedAt']),
    );
  }
}

class ChatMessage {
  const ChatMessage(this.text, this.from, {this.name = '', this.at});
  final String text;

  /// `customer`, `shop` or `bot`.
  final String from;
  final String name;
  final DateTime? at;

  bool get mine => from == 'customer';
}

class SupportApi {
  SupportApi._();

  static FirebaseFirestore get _db => FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> _tickets(String shop) =>
      _db.collection('users/$shop/appTickets');

  /// The customer's chats with [shop], newest first.
  static Stream<List<Ticket>> tickets(String shop, String email) =>
      _tickets(shop).where('customerEmail', isEqualTo: email).snapshots().map(
          (s) => [for (final d in s.docs) Ticket.fromDoc(d)]..sort((a, b) =>
              (b.updatedAt ?? DateTime(2100))
                  .compareTo(a.updatedAt ?? DateTime(2100))));

  static Stream<Ticket?> ticket(String shop, String id) => _tickets(shop)
      .doc(id)
      .snapshots()
      .map((d) => d.exists ? Ticket.fromDoc(d) : null);

  static Stream<List<ChatMessage>> messages(String shop, String id) =>
      _tickets(shop)
          .doc(id)
          .collection('messages')
          .orderBy('at')
          .snapshots()
          .map((s) => [
                for (final d in s.docs)
                  ChatMessage(_s(d.data()['text']), _s(d.data()['from']),
                      name: _s(d.data()['name']), at: _d(d.data()['at'])),
              ]);

  /// Opens a chat with an agent, carrying what the customer asked the bot.
  /// Returns its id.
  static Future<String> open({
    required String shop,
    required Customer me,
    required String subject,
    List<ChatMessage> history = const [],
    AppOrder? order,
  }) async {
    final ref = _tickets(shop).doc();
    final batch = _db.batch();
    final first = history.isEmpty ? subject : history.last.text;
    batch.set(ref, {
      'customerEmail': me.email,
      'customerName': me.name,
      'customerPhone': me.phone,
      'subject': subject,
      if (order != null) 'orderId': order.id,
      if (order != null) 'orderRef': order.ref,
      'status': 'open',
      'lastText': first,
      'lastFrom': 'customer',
      'unreadShop': history.where((m) => m.mine).length.clamp(1, 99),
      'unreadCustomer': 0,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    var i = 0;
    for (final m in history) {
      batch.set(ref.collection('messages').doc(), {
        'text': m.text,
        'from': m.from == 'customer' ? 'customer' : 'bot',
        'name': m.from == 'customer' ? me.name : 'Assistant',
        // Keeps the order they were said in.
        'at':
            Timestamp.fromDate(DateTime.now().add(Duration(milliseconds: i++))),
      });
    }
    await batch.commit().timeout(const Duration(seconds: 15), onTimeout: () {});
    return ref.id;
  }

  static Future<void> send(String shop, String id, Customer me, String text) {
    final ref = _tickets(shop).doc(id);
    final batch = _db.batch()
      ..set(ref.collection('messages').doc(), {
        'text': text,
        'from': 'customer',
        'name': me.name,
        'at': FieldValue.serverTimestamp(),
      })
      ..update(ref, {
        'status': 'open',
        'lastText': text,
        'lastFrom': 'customer',
        'unreadShop': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    return batch.commit();
  }

  static Future<void> seen(String shop, String id) => _tickets(shop)
      .doc(id)
      .update({'unreadCustomer': 0}).catchError((Object _) {});
}

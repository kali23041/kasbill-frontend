import 'package:flutter_test/flutter_test.dart';
import 'package:kasbill/data/store.dart';

void main() {
  final s = AppState.instance;
  final p1 = providers[0], p2 = providers[1];

  setUp(s.clearCart);

  test('cart totals include provider discount, delivery and fee', () {
    s.setQty(p1, p1.services[0], 2); // 2 × $6
    expect(s.subtotal, 12);
    expect(s.discount, closeTo(2.4, 1e-9)); // 20% off
    expect(s.delivery, 3.99); // under $40
    expect(s.total, closeTo(12 - 2.4 + 3.99 + 1.5, 1e-9));
  });

  test('cart holds one provider at a time', () {
    expect(s.setQty(p1, p1.services[0], 1), isTrue);
    expect(s.setQty(p2, p2.services[0], 1), isFalse);
    expect(s.cartCount, 1);
  });

  test('placing an order empties the cart and adds it first', () {
    s.setQty(p1, p1.services[1], 3);
    final o = s.placeOrder(DateTime(2026, 12, 1), timeSlots[0]);
    expect(s.cart, isEmpty);
    expect(s.orders.first, same(o));
    expect(o.items, 3);
  });
}

import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme.dart';

class Category {
  const Category(this.id, this.name, this.icon, this.color);
  final String id;
  final String name;
  final IconData icon;
  final Color color;
}

class Service {
  const Service(this.id, this.name, this.category, this.price, this.unit,
      {this.desc = ''});
  final String id;
  final String name;
  final String category;
  final double price;
  final String unit;
  final String desc;
}

class Review {
  const Review(this.name, this.rating, this.text, this.ago);
  final String name;
  final double rating;
  final String text;
  final String ago;
}

class Provider {
  const Provider({
    required this.id,
    required this.name,
    required this.address,
    required this.rating,
    required this.reviews,
    required this.minutes,
    required this.km,
    required this.discount,
    required this.about,
    required this.manager,
    required this.services,
    required this.categories,
    required this.tint,
    this.open = '8:00 AM – 10:00 PM',
    this.express = false,
  });
  final String id;
  final String name;
  final String address;
  final double rating;
  final int reviews;
  final int minutes;
  final double km;
  final int discount;
  final String about;
  final String manager;
  final List<Service> services;
  final List<String> categories;
  final Color tint;
  final String open;
  final bool express;

  double get minPrice =>
      services.map((s) => s.price).reduce((a, b) => a < b ? a : b);
  double get maxPrice =>
      services.map((s) => s.price).reduce((a, b) => a > b ? a : b);
}

class Offer {
  const Offer(this.tag, this.title, this.percent, this.code, this.colors);
  final String tag;
  final String title;
  final int percent;
  final String code;
  final List<Color> colors;
}

class CartLine {
  CartLine(this.provider, this.service, this.qty);
  final Provider provider;
  final Service service;
  int qty;
  double get total => service.price * qty;
}

class Address {
  const Address(this.label, this.line, this.icon);
  final String label;
  final String line;
  final IconData icon;
}

enum OrderStatus {
  placed,
  pickedUp,
  washing,
  ready,
  outForDelivery,
  delivered,
  cancelled
}

extension OrderStatusX on OrderStatus {
  String get label => const {
        OrderStatus.placed: 'Order placed',
        OrderStatus.pickedUp: 'Picked up',
        OrderStatus.washing: 'In cleaning',
        OrderStatus.ready: 'Ready',
        OrderStatus.outForDelivery: 'Out for delivery',
        OrderStatus.delivered: 'Delivered',
        OrderStatus.cancelled: 'Cancelled',
      }[this]!;

  Color get color => switch (this) {
        OrderStatus.delivered => AppColors.green,
        OrderStatus.cancelled => AppColors.red,
        _ => AppColors.primary,
      };

  IconData get icon => switch (this) {
        OrderStatus.placed => PhosphorIconsBold.receipt,
        OrderStatus.pickedUp => PhosphorIconsBold.truck,
        OrderStatus.washing => PhosphorIconsBold.washingMachine,
        OrderStatus.ready => PhosphorIconsBold.tShirt,
        OrderStatus.outForDelivery => PhosphorIconsBold.moped,
        OrderStatus.delivered => PhosphorIconsBold.checkCircle,
        OrderStatus.cancelled => PhosphorIconsBold.xCircle,
      };
}

class Order {
  Order({
    required this.id,
    required this.provider,
    required this.lines,
    required this.pickup,
    required this.slot,
    required this.address,
    required this.payment,
    required this.status,
    required this.total,
  });
  final String id;
  final Provider provider;
  final List<CartLine> lines;
  final DateTime pickup;
  final String slot;
  final Address address;
  final String payment;
  OrderStatus status;
  final double total;

  int get items => lines.fold(0, (a, l) => a + l.qty);
  bool get active =>
      status != OrderStatus.delivered && status != OrderStatus.cancelled;
}

class AppNotification {
  const AppNotification(this.title, this.body, this.ago, this.icon, this.color,
      {this.unread = false});
  final String title;
  final String body;
  final String ago;
  final IconData icon;
  final Color color;
  final bool unread;
}

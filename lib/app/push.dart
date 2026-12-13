import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme.dart';
import 'data.dart';
import 'pages/order_page.dart';
import 'pages/support_page.dart';

/// The app's navigator, so a tapped notification can open its page.
final navigatorKey = GlobalKey<NavigatorState>();

/// Notifications about the customer's own orders and chats, also when the
/// app is closed. The shop's Cloud Functions send them (functions/ in the
/// billing app) to the phones at pushDevices/{token}: this phone puts itself
/// there for the login on it, and leaves on sign-out.
///
/// Best effort throughout: the app works the same without them.
class Push {
  Push._();

  static const _channel = AndroidNotificationChannel(
    'friendslaundry',
    'Orders and messages',
    description: 'Where your order is, your bill, and answers from the shop',
    importance: Importance.high,
  );
  static const _icon = 'ic_notification';
  static const _askedPref = 'push_asked';

  static final _local = FlutterLocalNotificationsPlugin();
  static final _subs = <StreamSubscription<Object?>>[];
  static Customer? _me;
  static String? _token;
  static bool _ready = false;
  static bool _launchRead = false;

  /// The chat on screen; its messages need no notification.
  static String? openChat;

  static FirebaseMessaging get _fcm => FirebaseMessaging.instance;

  /// Called once the customer is in the app. Asks for permission the first
  /// time only.
  static Future<void> start(Customer me) async {
    final same = _me?.email == me.email;
    _me = me;
    if (same) return;
    try {
      await _prepare();
      _stop();
      _subs
        ..add(_fcm.onTokenRefresh.listen(_save, onError: (_) {}))
        ..add(FirebaseMessaging.onMessage.listen(_show, onError: (_) {}))
        ..add(FirebaseMessaging.onMessageOpenedApp
            .listen((m) => _open(m.data), onError: (_) {}));
      final token = await _fcm.getToken();
      if (token != null) await _save(token);
      await _ask();
      if (!_launchRead) {
        _launchRead = true;
        final first = await _fcm.getInitialMessage();
        if (first != null) _open(first.data);
      }
    } catch (e) {
      debugPrint('Notifications are off: $e');
    }
  }

  /// Before signing out: the next account on this phone must not get this
  /// one's orders.
  static Future<void> forget() async {
    _me = null;
    _stop();
    const wait = Duration(seconds: 2);
    try {
      final token = _token ?? await _fcm.getToken().timeout(wait);
      _token = null;
      if (token == null) return;
      await _device(token).delete().timeout(wait);
    } catch (_) {}
    try {
      await _fcm.deleteToken().timeout(wait);
    } catch (_) {}
  }

  static void _stop() {
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
  }

  static Future<void> _prepare() async {
    if (_ready) return;
    await _local.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings(_icon),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (r) {
        try {
          final data = jsonDecode(r.payload ?? '');
          if (data is Map) _open(Map<String, dynamic>.from(data));
        } catch (_) {}
      },
    );
    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);
    _ready = true;
  }

  static Future<void> _ask() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_askedPref) ?? false) return;
    await prefs.setBool(_askedPref, true);
    await _fcm.requestPermission();
  }

  static DocumentReference<Map<String, dynamic>> _device(String token) =>
      FirebaseFirestore.instance.collection('pushDevices').doc(token);

  /// The security rules check each field against the login.
  static Future<void> _save(String token) async {
    _token = token;
    try {
      final user = FirebaseAuth.instance.currentUser;
      final email = user?.email?.trim().toLowerCase();
      if (user == null || email == null || email != _me?.email) return;
      final claims = (await user.getIdTokenResult()).claims ?? const {};
      await _device(token).set({
        'token': token,
        'email': email,
        'uid': user.uid,
        'verified': claims['email_verified'] == true,
        'app': 'customer',
        'platform': defaultTargetPlatform.name,
        'lang': 'en',
        'off': const <String>[],
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('This phone was not saved for notifications: $e');
    }
  }

  /// The app is open: Android leaves showing it to the app.
  static void _show(RemoteMessage message) {
    final n = message.notification;
    if (n == null) return;
    if (message.data['type'] == 'chat' && message.data['id'] == openChat) {
      return;
    }
    final body = n.body ?? '';
    // A newer step of the same order takes the older one's place.
    final tag = n.android?.tag;
    _local
        .show(
          tag == null ? message.messageId.hashCode & 0x7fffffff : 0,
          n.title ?? kAppName,
          body,
          NotificationDetails(
            android: AndroidNotificationDetails(
              _channel.id,
              _channel.name,
              channelDescription: _channel.description,
              importance: Importance.high,
              priority: Priority.high,
              color: AppColors.primary,
              tag: tag,
              styleInformation: BigTextStyleInformation(body),
            ),
            iOS: const DarwinNotificationDetails(
                presentAlert: true, presentSound: true),
          ),
          payload: jsonEncode(message.data),
        )
        .catchError((Object _) {});
  }

  static void _open(Map<String, dynamic> data) {
    final shop = data['shop'], id = data['id'], me = _me;
    if (me == null || shop is! String || id is! String) return;
    if (shop.isEmpty || id.isEmpty) return;
    final page = switch (data['type']) {
      'order' => OrderPage(shop: shop, id: id),
      'chat' when id != openChat => ChatPage(shop: shop, id: id, me: me),
      _ => null,
    };
    if (page == null) return;
    navigatorKey.currentState
        ?.push(MaterialPageRoute<void>(builder: (_) => page));
  }
}

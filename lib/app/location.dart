import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

/// A place on the map, with its area and pincode when the phone could
/// name them.
class Spot {
  const Spot(this.lat, this.lng,
      {this.pincode = '', this.locality = '', this.line = ''});
  final double lat;
  final double lng;
  final String pincode;

  /// "Baner, Pune".
  final String locality;

  /// The street address, for the pickup address box.
  final String line;

  /// What goes on customers/{email}.
  Map<String, dynamic> toCustomer() => {
        'location': {'lat': lat, 'lng': lng},
        'pincode': pincode,
        'locality': locality,
        'locatedAt': FieldValue.serverTimestamp(),
      };
}

/// Why there is no location.
enum NoSpot { off, denied, blocked, failed }

class Locator {
  Locator._();

  /// Where the phone is now. With [ask] the phone asks for permission when
  /// it was not given yet; without, it only reads when already allowed.
  static Future<(Spot?, NoSpot?)> find({bool ask = true}) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return (null, NoSpot.off);
      }
      var p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied && ask) {
        p = await Geolocator.requestPermission();
      }
      if (p == LocationPermission.deniedForever) return (null, NoSpot.blocked);
      if (p == LocationPermission.denied ||
          p == LocationPermission.unableToDetermine) {
        return (null, NoSpot.denied);
      }
      Position? at;
      try {
        at = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 15),
        );
      } catch (_) {
        at = await Geolocator.getLastKnownPosition();
      }
      if (at == null) return (null, NoSpot.failed);
      return (await describe(at.latitude, at.longitude), null);
    } catch (_) {
      return (null, NoSpot.failed);
    }
  }

  /// [lat], [lng] with the area and pincode the phone gives for them.
  static Future<Spot> describe(double lat, double lng) async {
    try {
      final list = await placemarkFromCoordinates(lat, lng)
          .timeout(const Duration(seconds: 8));
      if (list.isNotEmpty) {
        final p = list.first;
        String t(String? v) => (v ?? '').trim();
        final area =
            t(p.subLocality).isNotEmpty ? t(p.subLocality) : t(p.locality);
        final parts = <String>[];
        for (final v in [
          t(p.name),
          t(p.street),
          t(p.subLocality),
          t(p.locality),
          t(p.postalCode)
        ]) {
          if (v.isNotEmpty && !parts.any((x) => x.contains(v))) parts.add(v);
        }
        return Spot(lat, lng,
            pincode: t(p.postalCode),
            locality: [area, if (t(p.locality) != area) t(p.locality)]
                .where((s) => s.isNotEmpty)
                .join(', '),
            line: parts.join(', '));
      }
    } catch (_) {}
    return Spot(lat, lng);
  }

  static Future<void> openSettings(NoSpot why) => why == NoSpot.off
      ? Geolocator.openLocationSettings()
      : Geolocator.openAppSettings();

  static String message(NoSpot why) => switch (why) {
        NoSpot.off =>
          'Location is off on this phone. Turn it on to find the shop near you.',
        NoSpot.denied => 'Allow location to find the Friends Laundry near you.',
        NoSpot.blocked =>
          'Location is blocked for this app. Allow it in settings.',
        NoSpot.failed =>
          'Could not find your location. Try again outside or near a window.',
      };
}

/// Straight-line kilometres between two points.
double kmBetween(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  return 2 * r * math.asin(math.sqrt(a));
}

/// A 6-digit Indian pincode in [text], or empty.
String pincodeIn(String text) =>
    RegExp(r'\b\d{6}\b').firstMatch(text)?.group(0) ?? '';

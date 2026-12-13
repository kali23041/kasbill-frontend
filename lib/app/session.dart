import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'data.dart';
import 'push.dart';

/// Sign-in for customers: Google, or an email and password. The customer's
/// profile is customers/{email}.
class Session {
  Session._();

  static FirebaseAuth get _auth => FirebaseAuth.instance;
  static final _google = GoogleSignIn(scopes: const ['email']);

  static User? get user => _auth.currentUser;

  /// The customer's doc id: their email, in small letters.
  static String? get email => user?.email?.trim().toLowerCase();

  static Stream<User?> changes() => _auth.userChanges();

  /// Thrown when the customer closed the Google account picker.
  static const cancelled = 'cancelled';

  static Future<void> google() async {
    final account = await _google.signIn();
    if (account == null) throw cancelled;
    final auth = await account.authentication;
    await _auth.signInWithCredential(GoogleAuthProvider.credential(
      idToken: auth.idToken,
      accessToken: auth.accessToken,
    ));
    await ensureProfile();
  }

  static Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
        email: email.trim(), password: password);
    await ensureProfile();
  }

  /// What the sign-up form took, kept until the profile has it: the app
  /// opens on the new login before sign-up finishes, and must not ask again.
  static String _newName = '';
  static String _newPhone = '';

  static Future<void> signUp({
    required String name,
    required String email,
    required String password,
    String phone = '',
  }) async {
    _newName = name.trim();
    _newPhone = phone.trim();
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email.trim(), password: password);
      await cred.user?.updateDisplayName(name.trim());
      // Not needed to order; it lets the account be recovered later.
      cred.user?.sendEmailVerification().catchError((_) {});
      await ensureProfile(name: name.trim(), phone: phone);
    } finally {
      _newName = '';
      _newPhone = '';
    }
  }

  static Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  /// Makes customers/{email} on the first sign-in, and keeps the login's id
  /// on it (the rules check it).
  static Future<void> ensureProfile(
      {String name = '', String phone = ''}) async {
    final u = user;
    final id = email;
    if (u == null || id == null) return;
    if (name.isEmpty) name = _newName;
    if (phone.isEmpty) phone = _newPhone;
    final ref = Api.customerDoc(id);
    final snap = await ref.get();
    final had = snap.data();
    if (had == null) {
      await ref.set({
        'email': id,
        'uid': u.uid,
        'name': name.isNotEmpty ? name : (u.displayName ?? '').trim(),
        'phone': phone,
        'photo': u.photoURL ?? '',
        'provider': u.providerData.isEmpty
            ? 'password'
            : u.providerData.first.providerId,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      // Made a moment ago without the form's name and mobile: fill them in.
      final fill = <String, dynamic>{
        if (had['uid'] != u.uid) 'uid': u.uid,
        if ('${had['name'] ?? ''}'.trim().isEmpty && name.isNotEmpty)
          'name': name,
        if ('${had['phone'] ?? ''}'.trim().isEmpty && phone.isNotEmpty)
          'phone': phone,
      };
      if (fill.isNotEmpty) {
        await ref.update({...fill, 'updatedAt': FieldValue.serverTimestamp()});
      }
    }
  }

  static Future<void> signOut() async {
    await Push.forget();
    await _google.signOut().catchError((_) => null);
    await _auth.signOut();
  }

  /// Removes the customer's profile and login. Orders stay in the shop's
  /// records, as bills do.
  static Future<void> deleteAccount() async {
    final u = user;
    final id = email;
    if (u == null || id == null) return;
    await Push.forget();
    await Api.customerDoc(id).delete();
    await u.delete();
    await _google.signOut().catchError((_) => null);
  }

  /// Something to show for a sign-in error.
  static String message(Object e) {
    if (e == cancelled) return 'Sign-in cancelled';
    if (e is FirebaseAuthException) {
      return switch (e.code) {
        'invalid-email' => 'That email does not look right',
        'user-disabled' => 'This account is turned off',
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' ||
        'INVALID_LOGIN_CREDENTIALS' =>
          'Wrong email or password',
        'email-already-in-use' =>
          'An account with this email already exists. Sign in instead.',
        'weak-password' => 'Use a password of at least 6 characters',
        'too-many-requests' => 'Too many tries. Wait a minute and try again.',
        'network-request-failed' => 'No internet connection',
        'requires-recent-login' => 'Sign out, sign in again, then try this.',
        'account-exists-with-different-credential' =>
          'This email signs in another way. Try Google or your password.',
        _ => e.message ?? 'Could not sign in (${e.code})',
      };
    }
    if (e is FirebaseException) {
      if (e.code == 'permission-denied') {
        return 'Not allowed. Ask the shop to update the app setup.';
      }
      if (e.code == 'unavailable') return 'No internet connection';
      return e.message ?? e.code;
    }
    final s = e.toString();
    if (s.contains('ApiException: 10') || s.contains('sign_in_failed')) {
      return 'Google sign-in is not set up for this app yet. Use email for now.';
    }
    if (s.contains('network_error')) return 'No internet connection';
    return 'Something went wrong. Please try again.';
  }
}
